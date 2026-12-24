import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/mastery_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_map/body_heatmap_2d_widget.dart';
import 'package:myoforge/features/body_map/body_heatmap_3d_widget.dart';
import 'package:myoforge/features/body_map/body_map_colors.dart';

SubMuscleStats _statsFor({
  required String id,
  required VolumeStatus status,
  double effectiveSets = 0.0,
  double recoveryPercent = 100.0,
}) {
  final groupId = AnatomyIds.subMuscleToGroup[id]!;
  return SubMuscleStats(
    subMuscleId: id,
    muscleGroupId: groupId,
    directSets: effectiveSets,
    synergistSets: 0.0,
    effectiveWeeklySets: effectiveSets,
    targetWeeklySets: 10,
    status: status,
    recoveryPercent: recoveryPercent,
    lastTrainedAt: null,
  );
}

Set<String> _readGlbNodeNames(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  // Header: magic (4) + version (4) + length (4) = 12 bytes
  final jsonChunkLength = data.getUint32(12, Endian.little);
  final jsonBytes = bytes.sublist(20, 20 + jsonChunkLength);
  final gltf = jsonDecode(utf8.decode(jsonBytes)) as Map<String, dynamic>;
  final nodes = gltf['nodes'] as List<dynamic>;
  return nodes
      .map((n) => (n as Map<String, dynamic>)['name'] as String?)
      .whereType<String>()
      .toSet();
}

void main() {
  group('BodyMapColors refined palette & plain labels', () {
    test('volume colors match calm dark-studio athletic palette', () {
      expect(
        BodyMapColors.colorToHex(BodyMapColors.volumeColor(VolumeStatus.zero)),
        '#3E4452',
      );
      expect(
        BodyMapColors.colorToHex(BodyMapColors.volumeColor(VolumeStatus.low)),
        '#E5A93C',
      );
      expect(
        BodyMapColors.colorToHex(
          BodyMapColors.volumeColor(VolumeStatus.optimal),
        ),
        '#34B88A',
      );
      expect(
        BodyMapColors.colorToHex(BodyMapColors.volumeColor(VolumeStatus.high)),
        '#E05A5A',
      );
    });

    test('recovery colors match Fresh / Recovering / Tired thresholds', () {
      expect(BodyMapColors.recoveryColor(100), const Color(0xFF4DA8DA));
      expect(BodyMapColors.recoveryColor(80), const Color(0xFF4DA8DA));
      expect(BodyMapColors.recoveryColor(79), const Color(0xFFE5A93C));
      expect(BodyMapColors.recoveryColor(50), const Color(0xFFE5A93C));
      expect(BodyMapColors.recoveryColor(49), const Color(0xFFE05A5A));
      expect(BodyMapColors.recoveryColor(0), const Color(0xFFE05A5A));
    });

    test('heatColorFor returns correct colors for volume and recovery', () {
      expect(
        BodyMapColors.heatColorFor(
          stats: null,
          mode: HeatmapDisplayMode.volume,
        ),
        const Color(0xFF3E4452),
      );
      expect(
        BodyMapColors.heatColorFor(
          stats: null,
          mode: HeatmapDisplayMode.recovery,
        ),
        const Color(0xFF4DA8DA),
      );
      expect(
        BodyMapColors.heatColorFor(
          stats: _statsFor(
            id: AnatomyIds.upperChest,
            status: VolumeStatus.optimal,
            effectiveSets: 10,
            recoveryPercent: 40,
          ),
          mode: HeatmapDisplayMode.volume,
        ),
        const Color(0xFF34B88A),
      );
      expect(
        BodyMapColors.heatColorFor(
          stats: _statsFor(
            id: AnatomyIds.upperChest,
            status: VolumeStatus.optimal,
            effectiveSets: 10,
            recoveryPercent: 40,
          ),
          mode: HeatmapDisplayMode.recovery,
        ),
        const Color(0xFFE05A5A),
      );
    });

    test('plain-language status labels avoid jargon', () {
      expect(BodyMapColors.volumeStatusLabel(VolumeStatus.zero), 'Not trained');
      expect(BodyMapColors.volumeStatusLabel(VolumeStatus.low), 'Light');
      expect(
        BodyMapColors.volumeStatusLabel(VolumeStatus.optimal),
        'On target',
      );
      expect(BodyMapColors.volumeStatusLabel(VolumeStatus.high), 'High');

      expect(BodyMapColors.recoveryStatusLabel(100), 'Fresh');
      expect(BodyMapColors.recoveryStatusLabel(80), 'Fresh');
      expect(BodyMapColors.recoveryStatusLabel(79), 'Recovering');
      expect(BodyMapColors.recoveryStatusLabel(50), 'Recovering');
      expect(BodyMapColors.recoveryStatusLabel(49), 'Tired');
      expect(BodyMapColors.recoveryStatusLabel(0), 'Tired');
    });
  });

  group('BodyHeatmap3DWidget fallback & asset contract', () {
    test('detects flutter test runtime and falls back safely', () {
      expect(BodyHeatmap3DWidget.isRunningInTest, isTrue);
      expect(BodyHeatmap3DWidget.isPlatform3DSupported, isFalse);
      expect(BodyHeatmap3DWidget.isPlatformWebViewSupported, isFalse);
    });

    test('camera presets retain stable names and labels', () {
      expect(
        BodyCameraPreset.values.map((p) => p.jsName).toList(),
        ['front', 'back', 'left', 'right', 'reset'],
      );
      expect(BodyCameraPreset.front.label, 'Front');
      expect(BodyCameraPreset.back.label, 'Back');
      expect(BodyCameraPreset.left.label, 'L');
      expect(BodyCameraPreset.right.label, 'R');
      expect(BodyCameraPreset.reset.label, 'Reset');
    });

    test('GLB anatomy assets exist with all 28 sub-muscles + base_anatomy', () {
      expect(File('assets/body3d/body_viewer.html').existsSync(), isFalse);
      expect(Directory('body3d_src').existsSync(), isFalse);

      for (final preset in PhysiquePreset.values) {
        final path = BodyHeatmap3DWidget.assetPathForPreset(preset);
        expect(File(path).existsSync(), isTrue, reason: 'Missing $path');
        final names = _readGlbNodeNames(path);
        for (final id in AnatomyIds.allSubMuscles) {
          expect(names.contains(id), isTrue, reason: '$path missing node $id');
        }
        expect(
          names.contains('base_anatomy'),
          isTrue,
          reason: '$path missing node base_anatomy',
        );
      }
    });

    testWidgets('renders BodyHeatmap2DWidget cleanly inside flutter test',
        (tester) async {
      String? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 420,
              child: BodyHeatmap3DWidget(
                subMuscleStats: {
                  AnatomyIds.upperChest: _statsFor(
                    id: AnatomyIds.upperChest,
                    status: VolumeStatus.optimal,
                    effectiveSets: 10,
                    recoveryPercent: 85,
                  ),
                },
                displayMode: HeatmapDisplayMode.volume,
                selectedSubMuscleId: AnatomyIds.upperChest,
                highlightGaps: true,
                physiquePreset: PhysiquePreset.female,
                isolatedGroupId: AnatomyIds.chest,
                cameraPreset: BodyCameraPreset.front,
                cameraPresetVersion: 1,
                onSelectSubMuscle: (id) => selected = id,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final widget = tester.widget<BodyHeatmap3DWidget>(
        find.byType(BodyHeatmap3DWidget),
      );
      expect(widget.allowOrbit, isTrue);
      expect(widget.allowZoom, isFalse);

      final fallbackFinder = find.byType(BodyHeatmap2DWidget);
      expect(fallbackFinder, findsOneWidget);

      final fallback = tester.widget<BodyHeatmap2DWidget>(fallbackFinder);
      expect(fallback.displayMode, HeatmapDisplayMode.volume);
      expect(fallback.selectedSubMuscleId, AnatomyIds.upperChest);
      expect(fallback.highlightGaps, isTrue);
      expect(fallback.physiquePreset, PhysiquePreset.female);
      expect(fallback.isolatedGroupId, AnatomyIds.chest);

      fallback.onSelectSubMuscle(AnatomyIds.lats);
      expect(selected, AnatomyIds.lats);
      expect(tester.takeException(), isNull);
    });

    testWidgets('accepts explicit allowOrbit and allowZoom flags',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: BodyHeatmap3DWidget(
                    key: const Key('locked_heatmap'),
                    subMuscleStats: const {},
                    displayMode: HeatmapDisplayMode.volume,
                    selectedSubMuscleId: null,
                    highlightGaps: false,
                    allowOrbit: false,
                    allowZoom: false,
                    onSelectSubMuscle: (_) {},
                  ),
                ),
                Expanded(
                  child: BodyHeatmap3DWidget(
                    key: const Key('interactive_heatmap'),
                    subMuscleStats: const {},
                    displayMode: HeatmapDisplayMode.recovery,
                    selectedSubMuscleId: null,
                    highlightGaps: true,
                    allowOrbit: true,
                    allowZoom: true,
                    onSelectSubMuscle: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final locked = tester.widget<BodyHeatmap3DWidget>(
        find.byKey(const Key('locked_heatmap')),
      );
      expect(locked.allowOrbit, isFalse);
      expect(locked.allowZoom, isFalse);

      final interactive = tester.widget<BodyHeatmap3DWidget>(
        find.byKey(const Key('interactive_heatmap')),
      );
      expect(interactive.allowOrbit, isTrue);
      expect(interactive.allowZoom, isTrue);

      expect(find.byType(BodyHeatmap2DWidget), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}

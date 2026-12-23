import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/weekly_quest_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/mobility_entities.dart';
import 'package:myoforge/features/quests/quests_providers.dart';
import 'package:myoforge/features/quests/widgets/weekly_quests_card.dart';
import 'package:myoforge/features/sync/cloud_sync_sheet.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('WeeklyQuestsCard & CloudSyncSheet 390x844 widget tests', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    void configurePhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget buildTestApp(Widget home, {ProviderContainer? container}) {
      final app = MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SafeArea(child: home),
        ),
      );
      if (container != null) {
        return UncontrolledProviderScope(container: container, child: app);
      }
      return ProviderScope(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
          nutritionRepositoryProvider
              .overrideWithValue(bundle.nutritionRepository),
          bodyMetricsRepositoryProvider
              .overrideWithValue(bundle.bodyMetricsRepository),
          cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
          healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
          mobilityRepositoryProvider
              .overrideWithValue(bundle.mobilityRepository),
          cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
        ],
        child: app,
      );
    }

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
          nutritionRepositoryProvider
              .overrideWithValue(bundle.nutritionRepository),
          bodyMetricsRepositoryProvider
              .overrideWithValue(bundle.bodyMetricsRepository),
          cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
          healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
          mobilityRepositoryProvider
              .overrideWithValue(bundle.mobilityRepository),
          cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
        ],
      );
    }

    Future<void> pumpSettled(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets(
      'WeeklyQuestsCard renders all 5 quests, claims once, and shows Claimed',
      (tester) async {
        configurePhoneViewport(tester);
        final weekStart = WeeklyQuestEngine.weekStartUtc(DateTime.now());
        for (var i = 0; i < 4; i++) {
          await bundle.mobilityRepository.recordDrillCompletion(
            MobilityDrillCompletion(
              id: 'mob_$i',
              drillId: 'drill_$i',
              completedAt: weekStart.add(Duration(hours: i + 1)),
            ),
          );
        }

        final container = createContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          buildTestApp(
            const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: WeeklyQuestsCard(),
            ),
            container: container,
          ),
        );
        await pumpSettled(tester);

        expect(find.text('Weekly quests'), findsOneWidget);
        expect(find.text('Train all 11 muscle groups'), findsOneWidget);
        expect(find.text('Complete 3 strength workouts'), findsOneWidget);
        expect(find.text('Log 3 cardio sessions'), findsOneWidget);
        expect(find.text('Hit protein target 5 days'), findsOneWidget);
        expect(find.text('Complete 4 mobility drills'), findsOneWidget);
        expect(find.text('4 / 4 drills'), findsOneWidget);
        expect(find.text('1 to claim'), findsOneWidget);
        expect(find.text('Claim +80 XP'), findsOneWidget);

        await tester.ensureVisible(find.text('Claim +80 XP'));
        await tester.tap(find.text('Claim +80 XP'));
        await pumpSettled(tester);

        expect(find.text('Claimed'), findsOneWidget);
        expect(find.text('Claim +80 XP'), findsNothing);

        final xpEvents = await bundle.gamificationRepository.getXpEvents();
        final questEvents =
            xpEvents.where((e) => e.type == XpEventType.weeklyQuest).toList();
        expect(questEvents, hasLength(1));
        expect(questEvents.first.amount, 80);

        // Calling claimQuest again directly must remain deduplicated (returns 0).
        final mobilityQuest = container
            .read(weeklyQuestsProvider)
            .firstWhere((q) => q.id == 'mobility_4_drills');
        final duplicateAward = await container
            .read(questActionsProvider)
            .claimQuest(mobilityQuest);
        expect(duplicateAward, 0);

        final xpEventsAfter = await bundle.gamificationRepository.getXpEvents();
        expect(
          xpEventsAfter.where((e) => e.type == XpEventType.weeklyQuest),
          hasLength(1),
        );

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'CloudSyncSheet rejects HTTP, saves HTTPS, syncs to v4_seq1, and resolves conflict',
      (tester) async {
        configurePhoneViewport(tester);

        await tester.pumpWidget(buildTestApp(const CloudSyncSheet()));
        await pumpSettled(tester);

        expect(find.text('Cloud sync'), findsOneWidget);
        expect(find.text('Offline only'), findsOneWidget);
        expect(find.text('No unresolved sync conflicts.'), findsOneWidget);

        // Toggle sync ON and test invalid HTTP URL rejection.
        await tester.tap(find.byType(Switch).first);
        await tester.pump();

        await tester.enterText(
          find.byType(TextField).first,
          'http://insecure.supabase.co',
        );
        await tester.ensureVisible(find.text('Save configuration'));
        await tester.tap(find.text('Save configuration'));
        await pumpSettled(tester);

        expect(
          find.text(
            'Project URL must use HTTPS (e.g., https://project.supabase.co).',
          ),
          findsOneWidget,
        );
        expect(find.text('Offline only'), findsOneWidget);

        // Enter a valid HTTPS Supabase URL and optional email, then save.
        await tester.enterText(
          find.byType(TextField).first,
          'https://strive-test.supabase.co',
        );
        await tester.enterText(
          find.byType(TextField).at(1),
          'athlete@strive.app',
        );
        await tester.ensureVisible(find.text('Save configuration'));
        await tester.tap(find.text('Save configuration'));
        await pumpSettled(tester);

        expect(find.text('Idle'), findsOneWidget);
        expect(find.text('Disconnect'), findsOneWidget);

        // Trigger Sync now and verify cursor advances to v4_seq1.
        await tester.ensureVisible(find.text('Sync now'));
        await tester.tap(find.text('Sync now'));
        await pumpSettled(tester);

        expect(find.text('Synced'), findsOneWidget);
        expect(find.text('v4_seq1'), findsOneWidget);

        // Inject a remote snapshot conflict against xpEvents and resolve via Merge newest.
        final localJson = await bundle.backupRepository.exportAllToJson();
        final remoteMap = jsonDecode(localJson) as Map<String, dynamic>;
        final remoteXpEvents = List<Map<String, dynamic>>.from(
          (remoteMap['xpEvents'] as List).cast<Map<String, dynamic>>(),
        );
        remoteXpEvents.add({
          'id': 'remote_xp_1',
          'type': XpEventType.manual.name,
          'amount': 50,
          'description': 'Remote device bonus',
          'createdAtMs': DateTime.utc(2026, 12, 23, 18, 0).millisecondsSinceEpoch,
          'sessionId': null,
        });
        remoteMap['xpEvents'] = remoteXpEvents;
        await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(
          jsonEncode(remoteMap),
        );
        await pumpSettled(tester);

        expect(find.text('Conflict'), findsOneWidget);
        expect(find.text('xpEvents'), findsOneWidget);
        expect(find.text('Keep local'), findsOneWidget);
        expect(find.text('Merge newest'), findsOneWidget);
        expect(find.text('Keep remote'), findsOneWidget);

        await tester.ensureVisible(find.text('Merge newest'));
        await tester.tap(find.text('Merge newest'));
        await pumpSettled(tester);

        expect(find.text('No unresolved sync conflicts.'), findsOneWidget);
        final mergedXpEvents = await bundle.gamificationRepository.getXpEvents();
        expect(
          mergedXpEvents.any((e) => e.id == 'remote_xp_1' && e.amount == 50),
          isTrue,
        );
        expect(tester.takeException(), isNull);

        await unmount(tester);
      },
    );
  });
}

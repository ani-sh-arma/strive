import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/theme/app_colors.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/app/theme/app_typography.dart';
import 'package:myoforge/core/widgets/athletic_widgets.dart';

void main() {
  Future<void> configurePhoneViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrapInApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: child,
          ),
        ),
      ),
    );
  }

  group('Design tokens & AppTheme', () {
    test('uses warm matte graphite canvas and PlusJakartaSans typography', () {
      final theme = AppTheme.darkTheme;

      expect(theme.scaffoldBackgroundColor, const Color(0xFF0E0F12));
      expect(AppColors.canvas, const Color(0xFF0E0F12));
      expect(AppColors.surface, const Color(0xFF17191E));
      expect(AppColors.primaryCta, const Color(0xFFF3F2EE));
      expect(AppColors.focusBlue, const Color(0xFF4F8EF7));
      expect(AppColors.sageMint, const Color(0xFF34B88A));
      expect(AppColors.ochre, const Color(0xFFE5A93C));
      expect(AppColors.mutedCoral, const Color(0xFFE05A5A));
      expect(theme.colorScheme.primary, AppColors.ink);
      expect(theme.colorScheme.onPrimary, AppColors.canvas);
      expect(theme.colorScheme.secondary, AppColors.focusBlue);
      expect(theme.colorScheme.error, AppColors.mutedCoral);
      expect(AppTheme.dark.scaffoldBackgroundColor, theme.scaffoldBackgroundColor);

      expect(AppTypography.fontFamily, 'PlusJakartaSans');
      expect(theme.textTheme.displayLarge?.fontFamily, 'PlusJakartaSans');
      expect(theme.textTheme.bodyLarge?.fontFamily, 'PlusJakartaSans');
      expect(theme.textTheme.labelSmall?.letterSpacing, 0.1);
      expect(
        AppTypography.metricLarge().fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(theme.navigationBarTheme.height, 64);
      expect(theme.navigationBarTheme.backgroundColor, AppColors.canvas);
    });
  });

  group('Athletic primitives at 390x844', () {
    testWidgets(
      'GradientAccentButton renders chalk-white CTA, fires tap, and handles loading state',
      (tester) async {
        await configurePhoneViewport(tester);
        var tapped = 0;

        await tester.pumpWidget(
          wrapInApp(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GradientAccentButton(
                  label: 'Start workout',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => tapped++,
                ),
                const SizedBox(height: 12),
                const GradientAccentButton(
                  label: 'Saving',
                  onPressed: null,
                  isLoading: true,
                ),
              ],
            ),
          ),
        );

        final inkWidgets = tester.widgetList<Ink>(find.byType(Ink)).toList();
        final primaryDecoration = inkWidgets.first.decoration! as BoxDecoration;
        expect(primaryDecoration.color, const Color(0xFFF3F2EE));
        expect(primaryDecoration.gradient, isNull);
        expect(primaryDecoration.boxShadow, isNull);

        await tester.tap(find.text('Start workout'));
        await tester.pump();
        expect(tapped, 1);

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'StatStrip renders metrics and hairline dividers without overflow',
      (tester) async {
        await configurePhoneViewport(tester);

        await tester.pumpWidget(
          wrapInApp(
            const StatStrip(
              items: [
                StatStripItem(value: '4', label: 'Sessions'),
                StatStripItem(
                  value: '18.4k',
                  label: 'Volume (kg)',
                  valueColor: AppColors.sageMint,
                ),
                StatStripItem(value: '62 min', label: 'Avg length'),
              ],
            ),
          ),
        );

        expect(find.text('4'), findsOneWidget);
        expect(find.text('Sessions'), findsOneWidget);
        expect(find.text('18.4k'), findsOneWidget);
        expect(find.text('Volume (kg)'), findsOneWidget);
        expect(find.text('62 min'), findsOneWidget);
        expect(find.text('Avg length'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'FlatActionRow renders cleanly and triggers onTap',
      (tester) async {
        await configurePhoneViewport(tester);
        var tapped = 0;

        await tester.pumpWidget(
          wrapInApp(
            FlatActionRow(
              title: 'Measurement units',
              subtitle: 'Weight, distance, and body circumference',
              leadingIcon: Icons.straighten_rounded,
              trailingText: 'kg / cm',
              showDivider: true,
              onTap: () => tapped++,
            ),
          ),
        );

        expect(find.text('Measurement units'), findsOneWidget);
        expect(find.text('kg / cm'), findsOneWidget);
        expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

        await tester.tap(find.text('Measurement units'));
        await tester.pump();
        expect(tapped, 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SegmentPillBar updates selected segment smoothly',
      (tester) async {
        await configurePhoneViewport(tester);
        var selected = 'week';

        await tester.pumpWidget(
          wrapInApp(
            StatefulBuilder(
              builder: (context, setState) {
                return SegmentPillBar<String>(
                  selected: selected,
                  onChanged: (value) => setState(() => selected = value),
                  items: const [
                    SegmentPillItem(value: 'week', label: 'Week'),
                    SegmentPillItem(value: 'month', label: 'Month'),
                    SegmentPillItem(value: 'year', label: 'Year'),
                  ],
                );
              },
            ),
          ),
        );

        expect(selected, 'week');
        await tester.tap(find.text('Month'));
        await tester.pumpAndSettle();
        expect(selected, 'month');

        await tester.tap(find.text('Year'));
        await tester.pumpAndSettle();
        expect(selected, 'year');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PlainSectionHeader renders sentence-case title and fires action callback',
      (tester) async {
        await configurePhoneViewport(tester);
        var actionTapped = 0;

        await tester.pumpWidget(
          wrapInApp(
            PlainSectionHeader(
              title: 'Recent workouts',
              actionLabel: 'See all',
              onAction: () => actionTapped++,
            ),
          ),
        );

        expect(find.text('Recent workouts'), findsOneWidget);
        expect(find.text('See all'), findsOneWidget);

        await tester.tap(find.text('See all'));
        await tester.pump();
        expect(actionTapped, 1);
        expect(
          tester.getSize(find.byType(TextButton)).height,
          greaterThanOrEqualTo(48),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'handles empty lists, long trailingText, and accessible hit targets safely',
      (tester) async {
        await configurePhoneViewport(tester);

        await tester.pumpWidget(
          wrapInApp(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StatStrip(items: []),
                SegmentPillBar<String>(
                  items: const [],
                  selected: '',
                  onChanged: (_) {},
                ),
                SegmentPillBar<String>(
                  items: const [
                    SegmentPillItem(value: 'a', label: 'Strength'),
                    SegmentPillItem(value: 'b', label: 'Muscles'),
                  ],
                  selected: 'a',
                  onChanged: (_) {},
                ),
                const FlatActionRow(
                  title: 'Very long setting row title that truncates cleanly',
                  trailingText:
                      'Extremely long trailing label that must ellipsize without overflow',
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(SegmentPillBar<String>).last).height,
          greaterThanOrEqualTo(48),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}

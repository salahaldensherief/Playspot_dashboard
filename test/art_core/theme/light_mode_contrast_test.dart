import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_empty_state_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/section_container.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/session_fact.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

Widget _wrapWithTheme(ThemeData theme, Widget child) {
  return ScreenUtilInit(
    designSize: const Size(1440, 900),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: theme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('PlaySpotColors Light Mode WCAG contrast', () {
    const light = PlaySpotColors.light;

    test('primary and secondary ink meet WCAG AA on canvas and surface', () {
      expect(_contrastRatio(light.ink, light.surface), greaterThanOrEqualTo(12.0));
      expect(_contrastRatio(light.ink, light.canvas), greaterThanOrEqualTo(12.0));
      expect(
        _contrastRatio(light.inkSecondary, light.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(light.inkMuted, light.surface),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('accent and semantic badges meet WCAG AA contrast', () {
      expect(
        _contrastRatio(light.onAccent, light.accent),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(light.success, light.successSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(light.warning, light.warningSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(light.danger, light.dangerSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(light.accent, light.accentSoft),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  group('Shared widgets render cleanly in Light and Dark themes', () {
    for (final entry in {
      'light': PlaySpotTheme.light,
      'dark': PlaySpotTheme.dark,
    }.entries) {
      testWidgets('core widgets render without errors in ${entry.key} mode', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapWithTheme(
            entry.value,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    StatusBadge.success('Paid'),
                    StatusBadge.warning('Pending'),
                    StatusBadge.danger('Cancelled'),
                    StatusBadge.info('Upcoming'),
                    StatusBadge.neutral('Draft'),
                    StatusBadge.secondary('VIP'),
                  ],
                ),
                const SizedBox(height: 12),
                const SectionContainer(
                  title: 'Overview',
                  children: [
                    SessionFact(label: 'Room', value: 'VIP PS5 #1'),
                  ],
                ),
                const SizedBox(height: 12),
                const DataTableWidget(
                  columns: ['ID', 'Customer', 'Status'],
                  rows: [
                    DataRow(
                      cells: [
                        DataCell(Text('#1001')),
                        DataCell(Text('Ahmed')),
                        DataCell(Text('Active')),
                      ],
                    ),
                  ],
                ),
                const AppEmptyStateWidget(
                  title: 'No records',
                  subtitle: 'Nothing to show here yet.',
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PAID'), findsOneWidget);
        expect(find.text('VIP PS5 #1'), findsOneWidget);
        expect(find.text('#1001'), findsOneWidget);
        expect(find.text('No records'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

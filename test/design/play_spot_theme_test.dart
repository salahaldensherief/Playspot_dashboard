import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/theme/theme_mode_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme mode defaults to system and persists explicit choices', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeModeController.instance;
    await controller.load();
    expect(controller.mode, ThemeMode.system);

    await controller.setMode(ThemeMode.light);
    expect(controller.mode, ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('playspot.dashboard.theme_mode'), 'light');

    await controller.setMode(ThemeMode.dark);
    expect(controller.mode, ThemeMode.dark);
    expect(prefs.getString('playspot.dashboard.theme_mode'), 'dark');
  });

  testWidgets('light and dark themes expose semantic tokens and AA ink',
      (tester) async {
    for (final entry in {
      Brightness.light: PlaySpotTheme.light,
      Brightness.dark: PlaySpotTheme.dark,
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(entry.key),
          theme: entry.value,
          home: Builder(
            builder: (context) {
              final colors = PlaySpotColors.of(context);
              expect(Theme.of(context).brightness, entry.key);
              expect(
                _contrast(colors.ink, colors.surface),
                greaterThanOrEqualTo(4.5),
              );
              expect(
                _contrast(colors.inkSecondary, colors.surface),
                greaterThanOrEqualTo(4.5),
              );
              expect(
                _contrast(colors.onAccent, colors.accent),
                greaterThanOrEqualTo(4.5),
              );
              return Scaffold(
                backgroundColor: colors.canvas,
                body: Text('PlaySpot', style: TextStyle(color: colors.ink)),
              );
            },
          ),
        ),
      );
      expect(find.text('PlaySpot'), findsOneWidget);
    }
  });
}

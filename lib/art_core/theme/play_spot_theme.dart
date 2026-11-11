import 'package:flutter/material.dart';

/// Semantic PlaySpot Dashboard surfaces and ink. Components read these tokens
/// instead of hard-coded dark colors so Light and Dark remain coherent.
@immutable
class PlaySpotColors extends ThemeExtension<PlaySpotColors> {
  const PlaySpotColors({
    required this.canvas,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onAccent,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onAccent;

  static PlaySpotColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PlaySpotColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  static const dark = PlaySpotColors(
    canvas: Color(0xFF0A0A0F),
    surface: Color(0xFF14141D),
    surfaceRaised: Color(0xFF1A1A24),
    surfaceSunken: Color(0xFF101018),
    border: Color(0x1AFFFFFF),
    borderStrong: Color(0xFF2E3A4A),
    ink: Color(0xFFF5F7FA),
    inkSecondary: Color(0xFFB4BCC8),
    inkMuted: Color(0xFF858C9B),
    accent: Color(0xFF9CBCE0),
    accentSoft: Color(0x1A9CBCE0),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFEF4444),
    onAccent: Color(0xFF101722),
  );

  static const light = PlaySpotColors(
    canvas: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFE9EEF5),
    border: Color(0xFFD7DFE9),
    borderStrong: Color(0xFFB6C2D2),
    ink: Color(0xFF101722),
    inkSecondary: Color(0xFF4B5A6D),
    inkMuted: Color(0xFF66758A),
    accent: Color(0xFF38658F),
    accentSoft: Color(0xFFE3EDF7),
    success: Color(0xFF15803D),
    warning: Color(0xFF9A6700),
    danger: Color(0xFFB42318),
    onAccent: Color(0xFFFFFFFF),
  );

  @override
  PlaySpotColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? border,
    Color? borderStrong,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onAccent,
  }) {
    return PlaySpotColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  PlaySpotColors lerp(PlaySpotColors? other, double t) {
    if (other == null) return this;
    return PlaySpotColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

class PlaySpotTheme {
  static ThemeData get light => _build(Brightness.light, PlaySpotColors.light);
  static ThemeData get dark => _build(Brightness.dark, PlaySpotColors.dark);

  static ThemeData _build(Brightness brightness, PlaySpotColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.accent,
      brightness: brightness,
    ).copyWith(
      primary: colors.accent,
      onPrimary: colors.onAccent,
      surface: colors.surface,
      onSurface: colors.ink,
      error: colors.danger,
      outline: colors.borderStrong,
      surfaceContainerHighest: colors.surfaceRaised,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      fontFamily: 'Tajawal',
    );
    return base.copyWith(
      extensions: [colors],
      textTheme: base.textTheme.apply(
        fontFamily: 'Tajawal',
        bodyColor: colors.ink,
        displayColor: colors.ink,
      ),
      dividerColor: colors.border,
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceSunken,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: colors.surfaceSunken,
        selectedColor: colors.accentSoft,
        side: BorderSide(color: colors.border),
        labelStyle: TextStyle(color: colors.ink, fontFamily: 'Tajawal'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
      iconTheme: IconThemeData(color: colors.inkSecondary),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

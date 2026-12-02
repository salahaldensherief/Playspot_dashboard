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
    canvas: Color(0xFF0D0E14),
    surface: Color(0xFF151722),
    surfaceRaised: Color(0xFF1E2130),
    surfaceSunken: Color(0xFF11131C),
    border: Color(0xFF262A3C),
    borderStrong: Color(0xFF363B54),
    ink: Color(0xFFF5F6FA),
    inkSecondary: Color(0xFFA3A8BD),
    inkMuted: Color(0xFF6E748C),
    accent: Color(0xFF6366F1),
    accentSoft: Color(0x266366F1),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    onAccent: Color(0xFFFFFFFF),
  );

  static const light = PlaySpotColors(
    canvas: Color(0xFFF4F5F9),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFECEEF5),
    border: Color(0xFFE2E5F0),
    borderStrong: Color(0xFFCBD0E2),
    ink: Color(0xFF11121A),
    inkSecondary: Color(0xFF4D5166),
    inkMuted: Color(0xFF71768E),
    accent: Color(0xFF4F46E5),
    accentSoft: Color(0xFFEEF2FF),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFDC2626),
    onAccent: Color(0xFFFFFFFF),
  );

  bool get isDark => canvas.computeLuminance() < 0.2;
  Color get info => accent;
  Color get purple => isDark ? const Color(0xFFA855F7) : const Color(0xFF7C3AED);
  Color get cyan => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2);
  Color get successSoft =>
      isDark ? success.withValues(alpha: 0.14) : const Color(0xFFECFDF5);
  Color get warningSoft =>
      isDark ? warning.withValues(alpha: 0.14) : const Color(0xFFFFFBEB);
  Color get dangerSoft =>
      isDark ? danger.withValues(alpha: 0.14) : const Color(0xFFFFF1F2);
  Color get infoSoft =>
      isDark ? accent.withValues(alpha: 0.14) : accentSoft;
  Color get purpleSoft =>
      isDark ? purple.withValues(alpha: 0.14) : const Color(0xFFF5F3FF);
  LinearGradient get primaryGradient => LinearGradient(
    colors: isDark
        ? [accent, const Color(0xFF7C3AED)]
        : [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
  );
  List<BoxShadow> get cardShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF4F46E5).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ];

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
      onSurfaceVariant: colors.inkSecondary,
      error: colors.danger,
      outline: colors.borderStrong,
      outlineVariant: colors.border,
      surfaceContainerLow: colors.surfaceSunken,
      surfaceContainerHighest: colors.surfaceRaised,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      fontFamily: 'Tajawal',
    );
    TextStyle? centerStyle(TextStyle? style) => style?.copyWith(
      fontFamily: 'Tajawal',
      leadingDistribution: TextLeadingDistribution.even,
      height: style.height ?? 1.35,
    );

    final appliedText = base.textTheme.apply(
      fontFamily: 'Tajawal',
      bodyColor: colors.ink,
      displayColor: colors.ink,
    );
    final centeredTextTheme = appliedText.copyWith(
      displayLarge: centerStyle(appliedText.displayLarge),
      displayMedium: centerStyle(appliedText.displayMedium),
      displaySmall: centerStyle(appliedText.displaySmall),
      headlineLarge: centerStyle(appliedText.headlineLarge),
      headlineMedium: centerStyle(appliedText.headlineMedium),
      headlineSmall: centerStyle(appliedText.headlineSmall),
      titleLarge: centerStyle(appliedText.titleLarge),
      titleMedium: centerStyle(appliedText.titleMedium),
      titleSmall: centerStyle(appliedText.titleSmall),
      bodyLarge: centerStyle(appliedText.bodyLarge),
      bodyMedium: centerStyle(appliedText.bodyMedium),
      bodySmall: centerStyle(appliedText.bodySmall),
      labelLarge: centerStyle(appliedText.labelLarge),
      labelMedium: centerStyle(appliedText.labelMedium),
      labelSmall: centerStyle(appliedText.labelSmall),
    );

    return base.copyWith(
      extensions: [colors],
      textTheme: centeredTextTheme,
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
        labelStyle: TextStyle(
          color: colors.ink,
          fontFamily: 'Tajawal',
          height: 1.35,
          leadingDistribution: TextLeadingDistribution.even,
        ),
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

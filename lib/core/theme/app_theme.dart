import 'package:flutter/material.dart';

import '../../data/models/appointment.dart';

/// Custom Neo-Swiss / Mineral Petrol design tokens shared across all screens.
@immutable
class KineticTokens extends ThemeExtension<KineticTokens> {
  const KineticTokens({
    required this.bg,
    required this.panel,
    required this.ink,
    required this.muted,
    required this.line,
    required this.softLine,
    required this.signal,
    required this.onSignal,
    required this.danger,
    required this.success,
    required this.warning,
  });

  final Color bg;
  final Color panel;
  final Color ink;
  final Color muted;
  final Color line;
  final Color softLine;
  final Color signal;
  final Color onSignal;
  final Color danger;
  final Color success;
  final Color warning;

  static const light = KineticTokens(
    bg: Color(0xFFF1F4F4), // Mineral mist
    panel: Color(0xFFFAFCFC), // Crisp mineral paper
    ink: Color(0xFF141D1E), // Deep slate ink
    muted: Color(0xFF5D6C6E), // Muted slate
    line: Color(0xFF141D1E), // Structural 1.5px ink rule
    softLine: Color(0xFFD3DCDD), // Soft hairline grid
    signal: Color(0xFF1B6B72), // Signature Mineral Petrol
    onSignal: Color(0xFFFFFFFF),
    danger: Color(0xFFC23B3B),
    success: Color(0xFF1B7A54),
    warning: Color(0xFFC47A14),
  );

  static const dark = KineticTokens(
    bg: Color(0xFF0E1415), // Abyssal mineral
    panel: Color(0xFF161F21), // Dark slate panel
    ink: Color(0xFFEFF4F4), // Light mineral ink
    muted: Color(0xFF8EA2A4), // Cool slate muted
    line: Color(0xFF2B3A3D), // Structural dark rule
    softLine: Color(0xFF233133), // Soft hairline dark
    signal: Color(0xFF4CC2CB), // Luminous Petrol Cyan
    onSignal: Color(0xFF081C1E),
    danger: Color(0xFFF07878),
    success: Color(0xFF4CD49A),
    warning: Color(0xFFF0B44C),
  );

  @override
  KineticTokens copyWith({
    Color? bg,
    Color? panel,
    Color? ink,
    Color? muted,
    Color? line,
    Color? softLine,
    Color? signal,
    Color? onSignal,
    Color? danger,
    Color? success,
    Color? warning,
  }) {
    return KineticTokens(
      bg: bg ?? this.bg,
      panel: panel ?? this.panel,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      softLine: softLine ?? this.softLine,
      signal: signal ?? this.signal,
      onSignal: onSignal ?? this.onSignal,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  KineticTokens lerp(ThemeExtension<KineticTokens>? other, double t) {
    if (other is! KineticTokens) return this;
    return KineticTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      softLine: Color.lerp(softLine, other.softLine, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      onSignal: Color.lerp(onSignal, other.onSignal, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension KineticThemeAccess on BuildContext {
  KineticTokens get k =>
      Theme.of(this).extension<KineticTokens>() ?? KineticTokens.light;
}

class KineticText {
  static TextStyle mono({
    double size = 13,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double letterSpacing = 0.2,
    double? height,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['SF Mono', 'Menlo', 'Consolas', 'Roboto Mono'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: decoration,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

class AppTheme {
  /// Harmonious restrained stylist badge colors tuned for Mineral Petrol
  static const List<Color> stylistPalette = [
    Color(0xFF1B6B72), // Mineral Petrol
    Color(0xFF2F4858), // Deep Slate
    Color(0xFF3A7D65), // Sea Pine
    Color(0xFF8C5A44), // Muted Clay
    Color(0xFF4F5D75), // Steel Blue
    Color(0xFF7A637D), // Smoked Plum
    Color(0xFF9E7B2F), // Brass Ochre
    Color(0xFF3E6990), // Harbor Blue
  ];

  static Color statusColor(AppointmentStatus status, Brightness brightness) {
    final k = brightness == Brightness.dark
        ? KineticTokens.dark
        : KineticTokens.light;
    return switch (status) {
      AppointmentStatus.scheduled => k.muted,
      AppointmentStatus.confirmed => k.signal,
      AppointmentStatus.inProgress => k.warning,
      AppointmentStatus.completed => k.success,
      AppointmentStatus.cancelled => k.danger,
      AppointmentStatus.noShow => k.muted,
    };
  }

  static ThemeData light() => _build(KineticTokens.light, Brightness.light);
  static ThemeData dark() => _build(KineticTokens.dark, Brightness.dark);

  static ThemeData _build(KineticTokens t, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.signal,
      onPrimary: t.onSignal,
      primaryContainer: t.signal.withValues(alpha: isDark ? 0.22 : 0.14),
      onPrimaryContainer: isDark ? t.signal : t.ink,
      secondary: t.ink,
      onSecondary: t.bg,
      secondaryContainer: t.softLine,
      onSecondaryContainer: t.ink,
      tertiary: t.signal,
      onTertiary: t.onSignal,
      error: t.danger,
      onError: Colors.white,
      errorContainer: t.danger.withValues(alpha: 0.16),
      onErrorContainer: t.danger,
      surface: t.panel,
      onSurface: t.ink,
      surfaceContainerLowest: t.panel,
      surfaceContainerLow: t.panel,
      surfaceContainer: t.bg,
      surfaceContainerHigh: isDark ? const Color(0xFF1D282A) : const Color(0xFFE6ECEC),
      surfaceContainerHighest: isDark ? const Color(0xFF243235) : const Color(0xFFDCE4E5),
      onSurfaceVariant: t.muted,
      outline: t.line,
      outlineVariant: t.softLine,
      shadow: Colors.transparent,
      scrim: Colors.black54,
      inverseSurface: t.ink,
      onInverseSurface: t.bg,
      inversePrimary: t.signal,
    );

    const sharpRadius = BorderRadius.all(Radius.circular(4));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      extensions: [t],
      appBarTheme: AppBarTheme(
        backgroundColor: t.panel,
        foregroundColor: t.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: t.line, width: 1.5)),
        titleTextStyle: KineticText.mono(
          size: 16,
          weight: FontWeight.w800,
          color: t.ink,
          letterSpacing: 0.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: t.panel,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: sharpRadius,
          side: BorderSide(color: t.softLine, width: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.bg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: sharpRadius,
          borderSide: BorderSide(color: t.softLine, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: sharpRadius,
          borderSide: BorderSide(color: t.softLine, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: sharpRadius,
          borderSide: BorderSide(color: t.signal, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: sharpRadius),
        side: BorderSide(color: t.softLine, width: 1.2),
        backgroundColor: t.panel,
        selectedColor: t.signal,
        labelStyle: KineticText.mono(size: 12, weight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.signal,
          foregroundColor: t.onSignal,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: sharpRadius),
          textStyle: KineticText.mono(
            size: 13,
            weight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.ink,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: const RoundedRectangleBorder(borderRadius: sharpRadius),
          side: BorderSide(color: t.softLine, width: 1.5),
          textStyle: KineticText.mono(
            size: 12.5,
            weight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: sharpRadius),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: t.softLine, width: 1.5)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return t.signal;
            return t.panel;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return t.onSignal;
            return t.ink;
          }),
          textStyle: WidgetStatePropertyAll(
            KineticText.mono(size: 12, weight: FontWeight.w800),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: t.softLine,
        thickness: 1.2,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: sharpRadius,
          side: BorderSide(color: t.line, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.ink,
        contentTextStyle: KineticText.mono(
          size: 12.5,
          weight: FontWeight.w700,
          color: t.bg,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: sharpRadius),
      ),
    );
  }
}

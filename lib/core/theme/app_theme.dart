import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/appointment.dart';

class AppTheme {
  // Signature "Atelier Sage" botanical hair salon palette
  static const Color sagePrimary = Color(0xFF3D5A4C);
  static const Color sageLight = Color(0xFF8EC5AA);
  static const Color terracotta = Color(0xFFB87D63);
  static const Color terracottaLight = Color(0xFFD9A188);
  static const Color slateAccent = Color(0xFF4F6D8A);

  static const Color lightBackground = Color(0xFFF6F7F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEBEFE9);
  static const Color lightOutline = Color(0xFFDDE3DA);

  static const Color darkBackground = Color(0xFF111614);
  static const Color darkSurface = Color(0xFF1A211E);
  static const Color darkSurfaceVariant = Color(0xFF232C28);
  static const Color darkOutline = Color(0xFF2F3B36);

  /// Harmonious stylist badge/calendar colors
  static const List<Color> stylistPalette = [
    Color(0xFF3D5A4C), // Deep Sage
    Color(0xFFB87D63), // Terracotta Clay
    Color(0xFF4F6D8A), // Calm Slate
    Color(0xFF7B638C), // Dusty Plum
    Color(0xFF4D8076), // Eucalyptus Teal
    Color(0xFFC28B4E), // Warm Honey Ochre
    Color(0xFF9E5A63), // Rose Clay
    Color(0xFF5D7350), // Olive Moss
    Color(0xFF3D7080), // Coastal Pine
    Color(0xFF8C6B53), // Espresso Wood
  ];

  static Color statusColor(AppointmentStatus status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (status) {
      AppointmentStatus.scheduled =>
        isDark ? const Color(0xFF8CB0D4) : const Color(0xFF456B8F),
      AppointmentStatus.confirmed =>
        isDark ? const Color(0xFF8EC5AA) : const Color(0xFF2F6B4F),
      AppointmentStatus.inProgress =>
        isDark ? const Color(0xFFE3B178) : const Color(0xFFB86B22),
      AppointmentStatus.completed =>
        isDark ? const Color(0xFF7AC29A) : const Color(0xFF26734D),
      AppointmentStatus.cancelled =>
        isDark ? const Color(0xFFE28B8B) : const Color(0xFFB54747),
      AppointmentStatus.noShow =>
        isDark ? const Color(0xFFBCA59B) : const Color(0xFF7D675E),
    };
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: sagePrimary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCEAE2),
      onPrimaryContainer: Color(0xFF193226),
      secondary: terracotta,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF6E4DC),
      onSecondaryContainer: Color(0xFF4A281A),
      tertiary: slateAccent,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFDCE7F2),
      onTertiaryContainer: Color(0xFF1B3147),
      error: Color(0xFFB54747),
      onError: Colors.white,
      errorContainer: Color(0xFFFCE4E4),
      onErrorContainer: Color(0xFF5C1919),
      surface: lightSurface,
      onSurface: Color(0xFF1B2420),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF9FAF7),
      surfaceContainer: lightBackground,
      surfaceContainerHigh: Color(0xFFEDF1EB),
      surfaceContainerHighest: lightSurfaceVariant,
      onSurfaceVariant: Color(0xFF54635B),
      outline: Color(0xFFC5CFC1),
      outlineVariant: lightOutline,
      shadow: Color(0x14000000),
      scrim: Color(0x66000000),
      inverseSurface: Color(0xFF26302B),
      onInverseSurface: Color(0xFFF2F5F0),
      inversePrimary: sageLight,
    );

    return _buildTheme(scheme, lightBackground);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: sageLight,
      onPrimary: Color(0xFF11291E),
      primaryContainer: Color(0xFF264034),
      onPrimaryContainer: Color(0xFFD7EFE2),
      secondary: terracottaLight,
      onSecondary: Color(0xFF3A1F14),
      secondaryContainer: Color(0xFF4F3227),
      onSecondaryContainer: Color(0xFFF9E5DC),
      tertiary: Color(0xFF9BC0E0),
      onTertiary: Color(0xFF132A3E),
      tertiaryContainer: Color(0xFF294054),
      onTertiaryContainer: Color(0xFFDCEBF8),
      error: Color(0xFFF29B9B),
      onError: Color(0xFF4A1313),
      errorContainer: Color(0xFF5D2323),
      onErrorContainer: Color(0xFFFCE2E2),
      surface: darkSurface,
      onSurface: Color(0xFFEDF2EE),
      surfaceContainerLowest: Color(0xFF0D1210),
      surfaceContainerLow: Color(0xFF161D1A),
      surfaceContainer: darkSurface,
      surfaceContainerHigh: darkSurfaceVariant,
      surfaceContainerHighest: Color(0xFF2C3732),
      onSurfaceVariant: Color(0xFFA6B5AD),
      outline: Color(0xFF44544C),
      outlineVariant: darkOutline,
      shadow: Color(0x55000000),
      scrim: Color(0x99000000),
      inverseSurface: Color(0xFFE6ECE7),
      onInverseSurface: Color(0xFF1A211E),
      inversePrimary: sagePrimary,
    );

    return _buildTheme(scheme, darkBackground);
  }

  static ThemeData _buildTheme(ColorScheme scheme, Color scaffoldBg) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Subtle botanical leaf vector accent inspired by the original salon concept.
class BotanicalAccentPainter extends CustomPainter {
  BotanicalAccentPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final leafFill = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final stem = Path()
      ..moveTo(size.width * 0.85, size.height)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.55,
        size.width * 0.92,
        size.height * 0.12,
      );
    canvas.drawPath(stem, stemPaint);

    void drawLeaf(Offset base, double angle, double len, double width) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(width, -len * 0.5, 0, -len)
        ..quadraticBezierTo(-width, -len * 0.5, 0, 0);
      canvas.drawPath(leaf, leafFill);
      canvas.drawPath(leaf, stemPaint);
      canvas.restore();
    }

    drawLeaf(Offset(size.width * 0.79, size.height * 0.72), -0.65, 34, 12);
    drawLeaf(Offset(size.width * 0.82, size.height * 0.54), 0.55, 28, 10);
    drawLeaf(Offset(size.width * 0.84, size.height * 0.36), -0.5, 26, 9);
    drawLeaf(
        Offset(size.width * 0.90, size.height * 0.20), -math.pi * 0.1, 20, 7);
  }

  @override
  bool shouldRepaint(covariant BotanicalAccentPainter oldDelegate) =>
      oldDelegate.color != color;
}

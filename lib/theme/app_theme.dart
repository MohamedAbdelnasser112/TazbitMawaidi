import 'package:flutter/material.dart';

/// لون بصيغة RGB يسهل اشتقاق درجاته بدون استخدام أي APIs مهجورة.
class Tint {
  const Tint(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;

  Color get solid => Color.fromARGB(255, r, g, b);

  /// نفس اللون بشفافية محددة.
  Color a(double opacity) {
    int v = (opacity * 255).round();
    if (v < 0) v = 0;
    if (v > 255) v = 255;
    return Color.fromARGB(v, r, g, b);
  }

  /// يمزج اللون مع الأبيض. amount = 0 اللون الأصلي، amount = 1 أبيض.
  Color mix(double amount) {
    final int nr = (r + (255 - r) * amount).round();
    final int ng = (g + (255 - g) * amount).round();
    final int nb = (b + (255 - b) * amount).round();
    return Color.fromARGB(255, nr, ng, nb);
  }
}

class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'Tajawal';

  static const Tint accent = Tint(56, 122, 245);
  static const Tint accentSoft = Tint(112, 158, 250);

  static const double cardRadius = 22;
  static const double smallRadius = 14;

  // ألوان الوضع الداكن
  static const Color darkBgTop = Color(0xFF0B0E16);
  static const Color darkBgMid = Color(0xFF141824);
  static const Color darkBgBottom = Color(0xFF0A0C13);
  static const Color darkCardFill = Color(0x0EFFFFFF);
  static const Color darkCardStroke = Color(0x17FFFFFF);
  static const Color darkShadow = Color(0x47000000);
  static const Color darkTextPrimary = Color(0xFFF2F4FA);
  static const Color darkTextSecondary = Color(0x9EFFFFFF);
  static const Color darkTextTertiary = Color(0x6BFFFFFF);

  // ألوان الوضع الفاتح
  static const Color lightBgTop = Color(0xFFF5F7FF);
  static const Color lightBgMid = Color(0xFFEDF1FB);
  static const Color lightBgBottom = Color(0xFFF8F8FC);
  static const Color lightCardFill = Color(0xCCFFFFFF);
  static const Color lightCardStroke = Color(0x0D000000);
  static const Color lightShadow = Color(0x0F000000);
  static const Color lightTextPrimary = Color(0xFF0E1220);
  static const Color lightTextSecondary = Color(0x8C000000);
  static const Color lightTextTertiary = Color(0x61000000);

  static LinearGradient backgroundGradient(bool isDark) {
    if (isDark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [darkBgTop, darkBgMid, darkBgBottom],
        stops: [0.0, 0.55, 1.0],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [lightBgTop, lightBgMid, lightBgBottom],
      stops: [0.0, 0.55, 1.0],
    );
  }

  static Color cardFill(bool isDark) => isDark ? darkCardFill : lightCardFill;

  static Color cardStroke(bool isDark) => isDark ? darkCardStroke : lightCardStroke;

  static Color textPrimary(bool isDark) => isDark ? darkTextPrimary : lightTextPrimary;

  static Color textSecondary(bool isDark) => isDark ? darkTextSecondary : lightTextSecondary;

  static Color textTertiary(bool isDark) => isDark ? darkTextTertiary : lightTextTertiary;

  static TextStyle style({
    required bool isDark,
    double size = 13,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? textPrimary(isDark),
      height: height,
    );
  }

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: accent.solid,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      splashColor: accent.a(0.10),
      highlightColor: accent.a(0.06),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary(isDark), size: 20),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary(isDark),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: cardStroke(isDark),
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? const Color(0xFF171B26) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF232838) : const Color(0xFF1B1F2A),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent.solid,
        selectionColor: accent.a(0.25),
        selectionHandleColor: accent.solid,
      ),
    );
  }
}

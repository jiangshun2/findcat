import 'package:flutter/material.dart';

/// FindIt 设计系统 — 对齐高保真原型
/// 暖色调 · 简洁现代 · 照片优先
class AppTheme {
  AppTheme._();

  // ===== 品牌色 =====
  static const Color primary = Color(0xFFE07856);
  static const Color primaryLight = Color(0xFFF4A582);
  static const Color primaryDark = Color(0xFFC25E3D);
  static const Color primarySoft = Color(0xFFFDF0EA);
  static const Color primarySofter = Color(0xFFFEF7F3);

  // ===== 背景色 =====
  static const Color background = Color(0xFFFDF6F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFFF9F4);

  // ===== 文字色 =====
  static const Color textPrimary = Color(0xFF2D1F17);
  static const Color textSecondary = Color(0xFF8A7568);
  static const Color textTertiary = Color(0xFFB8A89A);

  // ===== 辅助色 =====
  static const Color accent = Color(0xFFF2B870);
  static const Color accentSoft = Color(0xFFFEF3E0);
  static const Color success = Color(0xFF7CB342);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF4A90D9);

  // ===== 边框色 =====
  static const Color border = Color(0xFFF0E6DC);
  static const Color borderLight = Color(0xFFF7F0E9);

  // ===== 圆角系统 =====
  static const double radiusSm = 10.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
  static const double radiusXl = 32.0;
  static const double radiusFull = 999.0;

  // ===== 间距系统 =====
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2xl = 48.0;

  // ===== 阴影 =====
  static List<BoxShadow> shadowCard = [
    BoxShadow(
      color: primary.withAlpha(26), // 0.10
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowSoft = [
    BoxShadow(
      color: textPrimary.withAlpha(13), // 0.05
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: primary.withAlpha(46), // 0.18
      blurRadius: 30,
      offset: const Offset(0, 8),
    ),
  ];

  /// 亮色主题
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primarySoft,
      onPrimaryContainer: primaryDark,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: accentSoft,
      onSecondaryContainer: Color(0xFFE69A00),
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceWarm,
      error: error,
      onError: Colors.white,
      outline: border,
      outlineVariant: borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: null, // 使用系统默认字体
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: textPrimary,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
        hintStyle: const TextStyle(color: textTertiary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primarySoft,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusFull)),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
      ),
      dividerTheme: const DividerThemeData(
        color: borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// 暗色主题
  static ThemeData get darkTheme {
    final darkBg = const Color(0xFF1A1410);
    final darkSurface = const Color(0xFF2A2018);
    final colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primaryDark,
      onPrimaryContainer: primarySoft,
      secondary: accent,
      onSecondary: Colors.white,
      surface: darkSurface,
      onSurface: Colors.white,
      surfaceContainerHighest: const Color(0xFF332821),
      error: error,
      onError: Colors.white,
      outline: const Color(0xFF4A3B30),
      outlineVariant: const Color(0xFF3A2D25),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: const Color(0xFF4A3B30), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: const Color(0xFF4A3B30), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // 兼容旧代码的别名
  static const Color primaryColor = primary;
  static const Color secondaryColor = accent;
  static const Color warmBackground = background;
  static const Color cardColor = surface;
}

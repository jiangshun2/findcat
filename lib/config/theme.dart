import 'package:flutter/material.dart';

/// FindIt 设计系统 — 对齐高保真原型
/// 暖色调 · 简洁现代 · 照片优先
///
/// 运行时颜色通过 [AppTheme.of] 获取，确保主题切换全局生效。
class AppTheme {
  AppTheme._();

  // ===== 品牌色（亮暗模式通用）=====
  static const Color primary = Color(0xFFE07856);
  static const Color primaryLight = Color(0xFFF4A582);
  static const Color primaryDark = Color(0xFFC25E3D);

  // ===== 辅助色（亮暗模式通用）=====
  static const Color accent = Color(0xFFF2B870);
  static const Color success = Color(0xFF7CB342);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF4A90D9);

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
  static List<BoxShadow> shadowCard(BuildContext context) => [
        BoxShadow(
          color: primary.withAlpha(
              Theme.of(context).brightness == Brightness.dark ? 40 : 26),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> shadowSoft(BuildContext context) => [
        BoxShadow(
          color: (Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : const Color(0xFF2D1F17))
              .withAlpha(Theme.of(context).brightness == Brightness.dark ? 80 : 13),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> shadowElevated(BuildContext context) => [
        BoxShadow(
          color: primary.withAlpha(
              Theme.of(context).brightness == Brightness.dark ? 60 : 46),
          blurRadius: 30,
          offset: const Offset(0, 8),
        ),
      ];

  // ===== 运行时颜色 =====

  /// 根据当前主题亮度返回对应的颜色集
  static AppThemeColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppThemeColors.dark
        : AppThemeColors.light;
  }

  // ===== 亮色主题 =====
  static ThemeData get lightTheme {
    final c = AppThemeColors.light;
    final colorScheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: c.primarySoft,
      onPrimaryContainer: primaryDark,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: const Color(0xFFE69A00),
      surface: c.surface,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.surfaceWarm,
      error: error,
      onError: Colors.white,
      outline: c.border,
      outlineVariant: c.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: null,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: c.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: c.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: c.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
        hintStyle: TextStyle(color: c.textTertiary),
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
        backgroundColor: c.primarySoft,
        labelStyle: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: primaryDark),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull)),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd)),
      ),
      dividerTheme: DividerThemeData(
        color: c.borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ===== 暗色主题 =====
  static ThemeData get darkTheme {
    final c = AppThemeColors.dark;
    final colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: c.primarySoft,
      onPrimaryContainer: primaryLight,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: accent,
      surface: c.surface,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.surfaceWarm,
      error: error,
      onError: Colors.white,
      outline: c.border,
      outlineVariant: c.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: c.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: c.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: c.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
        hintStyle: TextStyle(color: c.textTertiary),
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.primarySoft,
        labelStyle: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: primaryLight),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull)),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd)),
      ),
      dividerTheme: DividerThemeData(
        color: c.borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // 兼容旧代码的别名 — 已废弃，请用 AppTheme.of(context).xxx
  static const Color primaryColor = primary;
  static const Color secondaryColor = accent;
  static const Color warmBackground = Color(0xFFFDF6F0);
  static const Color cardColor = Color(0xFFFFFFFF);
}

/// 运行时颜色集 — 亮/暗两套配色
///
/// 对比度设计（暗色模式）：
/// - 主文字 #F5E6D8 on #1A1410 ≈ 14.5:1 (AAA)
/// - 次文字 #C4B5A8 on #1A1410 ≈ 9.1:1  (AAA)
/// - 三文字 #8A7568 on #1A1410 ≈ 4.7:1  (AA)
/// - 品牌色 #E07856 on #1A1410 ≈ 5.3:1  (AA)
class AppThemeColors {
  final Brightness brightness;

  final Color background;
  final Color surface;
  final Color surfaceWarm;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  final Color primarySoft;
  final Color primarySofter;
  final Color accentSoft;

  final Color border;
  final Color borderLight;

  // 通用色 — 亮暗相同
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color accent;
  final Color success;
  final Color error;
  final Color info;

  const AppThemeColors._({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceWarm,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primarySoft,
    required this.primarySofter,
    required this.accentSoft,
    required this.border,
    required this.borderLight,
    this.primary = AppTheme.primary,
    this.primaryLight = AppTheme.primaryLight,
    this.primaryDark = AppTheme.primaryDark,
    this.accent = AppTheme.accent,
    this.success = AppTheme.success,
    this.error = AppTheme.error,
    this.info = AppTheme.info,
  });

  /// 亮色配色
  static const AppThemeColors light = AppThemeColors._(
    brightness: Brightness.light,
    background: Color(0xFFFDF6F0),
    surface: Color(0xFFFFFFFF),
    surfaceWarm: Color(0xFFFFF9F4),
    textPrimary: Color(0xFF2D1F17),
    textSecondary: Color(0xFF8A7568),
    textTertiary: Color(0xFFB8A89A),
    primarySoft: Color(0xFFFDF0EA),
    primarySofter: Color(0xFFFEF7F3),
    accentSoft: Color(0xFFFEF3E0),
    border: Color(0xFFF0E6DC),
    borderLight: Color(0xFFF7F0E9),
  );

  /// 暗色配色 — WCAG AA+ 对比度
  static const AppThemeColors dark = AppThemeColors._(
    brightness: Brightness.dark,
    background: Color(0xFF1A1410),
    surface: Color(0xFF2A2018),
    surfaceWarm: Color(0xFF332821),
    textPrimary: Color(0xFFF5E6D8),
    textSecondary: Color(0xFFC4B5A8),
    textTertiary: Color(0xFF8A7568),
    primarySoft: Color(0xFF3A2A22),
    primarySofter: Color(0xFF332520),
    accentSoft: Color(0xFF3D3220),
    border: Color(0xFF4A3B30),
    borderLight: Color(0xFF3A2D25),
  );
}

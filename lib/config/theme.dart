import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';

/// FindIt 暖色调主题配置
/// PRD 要求：暖色调极简设计，给人温暖、安心的感觉
class AppTheme {
  AppTheme._();

  // 品牌色 - 温暖橙色
  static const Color primaryColor = Color(0xFFFF8C42);
  static const Color secondaryColor = Color(0xFFFFB74D);
  static const Color warmBackground = Color(0xFFFFF8F0);
  static const Color cardColor = Color(0xFFFFFDF9);

  /// 亮色主题 - 暖色调极简风格
  static final ThemeData lightTheme = FlexColorScheme.light(
    scheme: FlexScheme.mango,
    surfaceMode: FlexSurfaceMode.highBackgroundLowScaffold,
    blendLevel: 2,
    subThemesData: const FlexSubThemesData(
      blendOnLevel: 10,
      blendOnColors: false,
      useM2StyleDividerInM3: true,
      
      // 卡片样式
      cardRadius: 16,
      cardElevation: 0,
      
      // 按钮样式
      elevatedButtonSchemeColor: SchemeColor.primary,
      elevatedButtonRadius: 12,
      elevatedButtonElevation: 0,
      
      // 输入框样式
      inputDecoratorRadius: 12,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorUnfocusedHasBorder: true,
      
      // AppBar
      appBarScrolledUnderElevation: 0,
      
      // 底部导航
      bottomNavigationBarSelectedLabelSchemeColor: SchemeColor.primary,
      bottomNavigationBarUnselectedLabelSchemeColor: SchemeColor.onSurface,
      
      // FAB
      fabRadius: 16,
      fabUseShape: true,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    useMaterial3: true,
  ).toTheme.copyWith(
    scaffoldBackgroundColor: warmBackground,
  );

  /// 暗色主题 - 温暖暗色调
  static final ThemeData darkTheme = FlexColorScheme.dark(
    scheme: FlexScheme.mango,
    surfaceMode: FlexSurfaceMode.highBackgroundLowScaffold,
    blendLevel: 15,
    darkIsTrueBlack: false,
    subThemesData: const FlexSubThemesData(
      blendOnLevel: 10,
      blendOnColors: false,
      useM2StyleDividerInM3: true,
      
      cardRadius: 16,
      cardElevation: 0,
      
      elevatedButtonSchemeColor: SchemeColor.primary,
      elevatedButtonRadius: 12,
      elevatedButtonElevation: 0,
      
      inputDecoratorRadius: 12,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorUnfocusedHasBorder: true,
      
      appBarScrolledUnderElevation: 0,
      
      bottomNavigationBarSelectedLabelSchemeColor: SchemeColor.primary,
      bottomNavigationBarUnselectedLabelSchemeColor: SchemeColor.onSurface,
      
      fabRadius: 16,
      fabUseShape: true,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    useMaterial3: true,
  ).toTheme;

  /// 间距系统 - 慷慨的留白营造高级感
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2xl = 48.0;

  /// 圆角系统
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusFull = 999.0;
}

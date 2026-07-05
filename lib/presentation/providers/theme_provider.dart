import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 主题模式 Provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);

  void setTheme(ThemeMode mode) {
    state = mode;
  }

  void toggleTheme() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

/// 字体大小档位
enum FontSizeOption { small, normal, large, xlarge }

extension FontSizeOptionX on FontSizeOption {
  String get label => switch (this) {
        FontSizeOption.small => '小',
        FontSizeOption.normal => '标准',
        FontSizeOption.large => '大',
        FontSizeOption.xlarge => '超大',
      };

  double get scale => switch (this) {
        FontSizeOption.small => 0.88,
        FontSizeOption.normal => 1.0,
        FontSizeOption.large => 1.15,
        FontSizeOption.xlarge => 1.3,
      };
}

/// 字体大小 Provider
final fontSizeProvider = StateProvider<FontSizeOption>((ref) {
  return FontSizeOption.normal;
});

/// 记录提醒开关 Provider
final notificationEnabledProvider = StateProvider<bool>((ref) {
  return true;
});

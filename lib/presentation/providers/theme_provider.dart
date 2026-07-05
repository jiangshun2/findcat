import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 主题模式 Provider — 持久化到 SharedPreferences
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  static const _key = 'theme_mode';

  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final index = prefs.getInt(_key);
      if (index != null && index >= 0 && index < ThemeMode.values.length) {
        state = ThemeMode.values[index];
      }
    } catch (_) {
      // 读取失败，使用默认值
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, mode.index);
    } catch (_) {
      // 持久化失败，仅内存生效
    }
  }

  void toggleTheme() {
    setTheme(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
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

/// 字体大小 Provider — 持久化
final fontSizeProvider =
    StateNotifierProvider<FontSizeNotifier, FontSizeOption>((ref) {
  return FontSizeNotifier();
});

class FontSizeNotifier extends StateNotifier<FontSizeOption> {
  static const _key = 'font_size';

  FontSizeNotifier() : super(FontSizeOption.normal) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final index = prefs.getInt(_key);
      if (index != null && index >= 0 && index < FontSizeOption.values.length) {
        state = FontSizeOption.values[index];
      }
    } catch (_) {}
  }

  Future<void> set(FontSizeOption option) async {
    state = option;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, option.index);
    } catch (_) {}
  }
}

/// 记录提醒开关 Provider — 持久化
final notificationEnabledProvider =
    StateNotifierProvider<NotificationEnabledNotifier, bool>((ref) {
  return NotificationEnabledNotifier();
});

class NotificationEnabledNotifier extends StateNotifier<bool> {
  static const _key = 'notification_enabled';

  NotificationEnabledNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool(_key) ?? true;
    } catch (_) {}
  }

  Future<void> set(bool value) async {
    state = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, value);
    } catch (_) {}
  }
}

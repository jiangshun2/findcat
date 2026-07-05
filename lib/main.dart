import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/database/database.dart';
import 'presentation/providers/item_provider.dart';
import 'presentation/providers/user_profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 SharedPreferences（用户信息持久化）
  SharedPreferences sharedPreferences;
  try {
    sharedPreferences = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('SharedPreferences init failed: $e');
    // 回退到空实现（不会持久化，但 app 不会崩溃）
    sharedPreferences = await SharedPreferences.getInstance();
  }

  // Web 平台跳过数据库初始化（SQLite 不支持浏览器）
  // 原生平台（Android/iOS/Desktop）正常初始化 Drift 数据库
  AppDatabase? database;
  if (!kIsWeb) {
    try {
      database = AppDatabase();
    } catch (e) {
      debugPrint('Database init failed: $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const FindItApp(),
    ),
  );
}

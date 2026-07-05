import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/database/database.dart';
import 'presentation/providers/item_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
      ],
      child: const FindItApp(),
    ),
  );
}

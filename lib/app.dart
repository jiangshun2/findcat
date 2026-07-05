import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/theme.dart';
import 'config/routes.dart';
import 'presentation/providers/theme_provider.dart';

class FindItApp extends ConsumerWidget {
  const FindItApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final fontSize = ref.watch(fontSizeProvider);
    final router = ref.watch(routerProvider);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(fontSize.scale),
      ),
      child: MaterialApp.router(
        title: 'FindIt',
        debugShowCheckedModeBanner: false,

        // 主题
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,

        // 路由
        routerConfig: router,
      ),
    );
  }
}

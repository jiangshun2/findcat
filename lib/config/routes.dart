import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/pages/home_page.dart';
import '../presentation/pages/add_item_page.dart';
import '../presentation/pages/item_detail_page.dart';
import '../presentation/pages/settings_page.dart';
import '../presentation/widgets/app_shell.dart';

/// 路由路径常量
class AppRoutes {
  static const String home = '/';
  static const String addItem = '/add';
  static const String itemDetail = '/item/:id';
  static const String settings = '/settings';

  static String itemDetailPath(String id) => '/item/$id';
}

/// GoRouter 配置
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // ShellRoute: 首页和设置页共享底部导航
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      // 全屏路由：拍照记录页（无底部导航）
      GoRoute(
        path: AppRoutes.addItem,
        name: 'addItem',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AddItemPage(editData: extra);
        },
      ),
      // 全屏路由：物品详情页（无底部导航）
      GoRoute(
        path: AppRoutes.itemDetail,
        name: 'itemDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ItemDetailPage(itemId: id);
        },
      ),
    ],
  );
});

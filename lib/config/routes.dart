import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/pages/home_page.dart';
import '../presentation/pages/add_item_page.dart';
import '../presentation/pages/item_detail_page.dart';
import '../presentation/pages/settings_page.dart';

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
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.addItem,
        name: 'addItem',
        builder: (context, state) {
          // 支持接收预填参数（编辑模式）
          final extra = state.extra as Map<String, dynamic>?;
          return AddItemPage(editData: extra);
        },
      ),
      GoRoute(
        path: AppRoutes.itemDetail,
        name: 'itemDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ItemDetailPage(itemId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});

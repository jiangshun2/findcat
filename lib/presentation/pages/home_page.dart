import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/item_provider.dart';
import '../widgets/item_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/cross_platform_image.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../domain/entities/item.dart';

/// 首页 - 物品列表
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemListProvider);

    return Scaffold(
      // 自定义 AppBar - 暖色调简约
      appBar: AppBar(
        title: const Text(
          'FindIt',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        actions: [
          // 搜索按钮
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              showSearch(
                context: context,
                delegate: _ItemSearchDelegate(),
              );
            },
          ),
          // 设置按钮
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          const SizedBox(width: 4),
        ],
      ),

      // 列表
      body: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState();
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(itemListProvider);
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingSm,
                AppTheme.spacingMd,
                100, // 底部留白给 FAB
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return ItemCard(item: items[index]);
              },
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text('加载失败，下拉重试', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ),
        ),
      ),

      // 添加物品按钮
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addItem),
        icon: const Icon(Icons.add_rounded),
        label: const Text('记录物品'),
        elevation: 2,
      ),
    );
  }
}

/// 搜索代理
class _ItemSearchDelegate extends SearchDelegate<String> {
  _ItemSearchDelegate();

  @override
  String get searchFieldLabel => '搜索物品名称、位置...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        elevation: 0,
        titleTextStyle: Theme.of(context).textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: onSurfaceVariant),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchContent(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const SizedBox.shrink();
    }
    return _buildSearchContent(context);
  }

  Widget _buildSearchContent(BuildContext context) {
    if (query.isEmpty) {
      return const SizedBox.shrink();
    }

    // 通过 context 读取 provider，不持有外部 ref
    final service = ProviderScope.containerOf(context).read(itemServiceProvider);

    return FutureBuilder<List<Item>>(
      key: ValueKey(query),
      future: service.searchItems(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final results = snapshot.data ?? [];

        if (results.isEmpty) {
          final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off_rounded, size: 64, color: onSurfaceVariant.withAlpha(100)),
                const SizedBox(height: 16),
                Text('没有找到 "$query" 相关物品', style: TextStyle(color: onSurfaceVariant)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final item = results[index];
            final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingSm,
              ),
              leading: SizedBox(
                width: 48,
                height: 48,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CrossPlatformImage(
                    imagePath: item.imagePath,
                    width: 48,
                    height: 48,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item.location, style: TextStyle(color: onSurfaceVariant)),
              trailing: Text(item.formattedDate, style: TextStyle(fontSize: 12, color: onSurfaceVariant)),
              onTap: () {
                close(context, '');
                context.push(AppRoutes.itemDetailPath(item.id));
              },
            );
          },
        );
      },
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/item_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/item_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/app_svg_icons.dart';
import '../../config/theme.dart';
import '../../domain/entities/item.dart';

/// 首页 — 物品列表（对齐高保真原型）
/// 问候头部 + 搜索栏 + 统计条 + 筛选标签 + 2列网格
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _searchQuery = '';
  String _activeFilter = '全部';
  final _filters = ['全部', '最近', '常用', '分类'];

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final itemsAsync = ref.watch(itemListProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ===== 头部 =====
            _buildHeader(),

            // ===== 搜索栏 =====
            _buildSearchBar(),

            // ===== 统计条 =====
            itemsAsync.when(
              data: (items) => _buildStatsRow(items),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // ===== 筛选标签 =====
            _buildFilterTabs(),

            // ===== 物品网格 =====
            Expanded(
              child: itemsAsync.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const EmptyState();
                  }
                  final filtered = _applyFilter(items);
                  if (filtered.isEmpty) {
                    return _buildNoResults();
                  }
                  return _buildGrid(filtered);
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                ),
                error: (error, _) => Center(
                  child: Text('加载失败: $error',
                      style: TextStyle(color: colors.textSecondary)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 头部：问候 + 标题 + 头像
  Widget _buildHeader() {
    final colors = AppTheme.of(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? '早上好' : (hour < 18 ? '下午好' : '晚上好');
    final profile = ref.watch(userProfileProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '$greeting，${profile.name}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppSvgIcon(AppSvgIconData.wave, size: 14, color: colors.textSecondary),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '我的物品',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryLight, AppTheme.accent],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withAlpha(64),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: profile.hasAvatar
                  ? ClipOval(
                      child: Image.file(
                        File(profile.avatarPath!),
                        fit: BoxFit.cover,
                        width: 44,
                        height: 44,
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(
                            profile.initial,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        profile.initial,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// 搜索栏
  Widget _buildSearchBar() {
    final colors = AppTheme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: colors.borderLight),
        boxShadow: AppTheme.shadowSoft(context),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: colors.textTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                hintText: '搜索物品名称...',
                hintStyle: TextStyle(color: colors.textTertiary, fontSize: 14),
              ),
              style: TextStyle(fontSize: 14, color: colors.textPrimary),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _searchQuery = ''),
              child: Icon(Icons.clear, size: 18, color: colors.textTertiary),
            ),
        ],
      ),
    );
  }

  /// 统计条
  Widget _buildStatsRow(List<Item> items) {
    final today = DateTime.now();
    final todayCount = items.where((item) {
      return item.createdAt.year == today.year &&
          item.createdAt.month == today.month &&
          item.createdAt.day == today.day;
    }).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          _statChip('共 ${items.length} 件物品', icon: AppSvgIconData.box),
          const SizedBox(width: 8),
          if (todayCount > 0) _statChip('今日新增 $todayCount 件', icon: AppSvgIconData.clock),
        ],
      ),
    );
  }

  Widget _statChip(String text, {AppSvgIconData? icon}) {
    final colors = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppSvgIcon(icon, size: 14, color: AppTheme.primaryDark),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  /// 筛选标签
  Widget _buildFilterTabs() {
    final colors = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: _filters.map((filter) {
          final isActive = _activeFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _activeFilter = filter),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? colors.textPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : colors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 应用搜索和筛选
  List<Item> _applyFilter(List<Item> items) {
    var result = items;

    // 搜索过滤
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((item) {
        return item.name.toLowerCase().contains(q) ||
            item.location.toLowerCase().contains(q) ||
            (item.note?.toLowerCase().contains(q) ?? false) ||
            (item.tags?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    // 筛选标签
    switch (_activeFilter) {
      case '最近':
        result = List.from(result)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        result = result.take(10).toList();
        break;
      case '常用':
        result = result.where((i) => i.tagList.contains('常用')).toList();
        break;
      case '分类':
        // 按标签分组 — 简化版：直接返回有标签的
        result = result.where((i) => i.tagList.isNotEmpty).toList();
        break;
    }

    return result;
  }

  /// 2 列网格
  Widget _buildGrid(List<Item> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.68, // 照片 + 信息区，Expanded 自适应
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => ItemCard(item: items[index]),
    );
  }

  Widget _buildNoResults() {
    final colors = AppTheme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: colors.textTertiary),
          const SizedBox(height: 16),
          Text(
            '没有找到 "$_searchQuery" 相关物品',
            style: TextStyle(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

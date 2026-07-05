import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/item_provider.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../domain/entities/item.dart';
import '../widgets/cross_platform_image.dart';

/// 物品详情页 — 对齐原型：大图沉浸式 + 信息卡片
class ItemDetailPage extends ConsumerStatefulWidget {
  final String itemId;

  const ItemDetailPage({super.key, required this.itemId});

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  Item? _item;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    final repo = ref.read(itemRepositoryProvider);
    final item = await repo.getItemById(widget.itemId);
    if (mounted) setState(() => _item = item);
  }

  Future<void> _deleteItem() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('确认删除'),
        content: Text('确定要删除"${_item?.name}"吗？此操作不可撤销。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final service = ref.read(itemServiceProvider);
      await service.deleteItem(widget.itemId);
      if (mounted) context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_item == null) {
      final colors = AppTheme.of(context);
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }

    final item = _item!;
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: CustomScrollView(
        slivers: [
          // 大图沉浸式头部
          SliverToBoxAdapter(child: _buildHero(item)),

          // 详情内容
          SliverToBoxAdapter(child: _buildContent(item)),
        ],
      ),
    );
  }

  /// 大图区域 (380px) + 浮动按钮 + 渐变遮罩
  Widget _buildHero(Item item) {
    final colors = AppTheme.of(context);
    return SizedBox(
      height: 380,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 图片
          if (item.imagePath != null && !kIsWeb)
            Hero(
              tag: 'item_image_${item.id}',
              child: CrossPlatformImage(
                imagePath: item.imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 380,
              ),
            )
          else
            _buildImagePlaceholder(item),

          // 顶部渐变遮罩
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withAlpha(89), Colors.transparent],
                ),
              ),
            ),
          ),

          // 底部渐变（过渡到背景色）
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 80,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [colors.background, Colors.transparent],
                ),
              ),
            ),
          ),

          // 浮动按钮
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _floatBtn(Icons.arrow_back_ios_new, () => context.pop()),
                Row(
                  children: [
                    _floatBtn(Icons.edit_outlined, () {
                      context.push(AppRoutes.addItem, extra: {
                        'id': item.id,
                        'name': item.name,
                        'location': item.location,
                        'imagePath': item.imagePath,
                        'note': item.note,
                        'tags': item.tagList,
                      }).then((_) => _loadItem());
                    }),
                    const SizedBox(width: 10),
                    _floatBtn(Icons.delete_outline, _deleteItem, color: AppTheme.error),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(Item item) {
    final colors = AppTheme.of(context);
    return Container(
      color: colors.primarySoft,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_rounded, size: 64, color: AppTheme.primary.withAlpha(100)),
            const SizedBox(height: 8),
            Text(item.name[0], style: TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: AppTheme.primary.withAlpha(60))),
          ],
        ),
      ),
    );
  }

  Widget _floatBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(51),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color ?? Colors.white),
      ),
    );
  }

  /// 详情内容
  Widget _buildContent(Item item) {
    final colors = AppTheme.of(context);
    return Transform.translate(
      offset: const Offset(0, -30),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 名称
            Text(
              item.name,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            // 副标题
            Text(
              '已记录 ${item.formattedDate}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colors.textSecondary),
            ),
            const SizedBox(height: 20),

            // 信息卡片
            _infoCard(
              icon: Icons.access_time_rounded,
              iconBg: colors.primarySoft,
              iconColor: AppTheme.primary,
              label: '存放时间',
              value: _formatDateTime(item.createdAt),
            ),
            const SizedBox(height: 10),
            _infoCard(
              icon: Icons.location_on_rounded,
              iconBg: colors.accentSoft,
              iconColor: const Color(0xFFE69A00),
              label: '存放位置',
              value: item.location,
            ),
            const SizedBox(height: 10),
            if (item.note != null && item.note!.isNotEmpty) ...[
              _infoCard(
                icon: Icons.description_outlined,
                iconBg: colors.primarySoft,
                iconColor: AppTheme.success,
                label: '备注',
                value: item.note!,
              ),
              const SizedBox(height: 10),
            ],

            // 标签
            if (item.tagList.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: item.tagList.map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryDark),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // 编辑 + 删除按钮
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _actionBtn(
                    icon: Icons.edit_outlined,
                    label: '编辑',
                    bgColor: colors.surface,
                    textColor: colors.textPrimary,
                    borderColor: colors.border,
                    onTap: () {
                      context.push(AppRoutes.addItem, extra: {
                        'id': item.id,
                        'name': item.name,
                        'location': item.location,
                        'imagePath': item.imagePath,
                        'note': item.note,
                        'tags': item.tagList,
                      }).then((_) => _loadItem());
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionBtn(
                    icon: Icons.delete_outline,
                    label: '删除',
                    bgColor: colors.error.withAlpha(20),
                    textColor: AppTheme.error,
                    borderColor: Colors.transparent,
                    onTap: _deleteItem,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 信息卡片
  Widget _infoCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    final colors = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: colors.borderLight),
        boxShadow: AppTheme.shadowSoft(context),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: colors.textTertiary),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 操作按钮
  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: textColor),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}年${dt.month}月${dt.day}日 '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

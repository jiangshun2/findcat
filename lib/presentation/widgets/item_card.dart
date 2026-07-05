import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/item.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../widgets/cross_platform_image.dart';

/// 物品网格卡片 — 对齐原型设计
/// 上方照片(自适应) + 下方名称/位置/时间
class ItemCard extends StatelessWidget {
  final Item item;

  const ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return GestureDetector(
      onTap: () => context.push(AppRoutes.itemDetailPath(item.id)),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: colors.borderLight),
          boxShadow: AppTheme.shadowSoft(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 照片 — 用 Expanded 自适应剩余空间，避免溢出
            Expanded(
              child: Hero(
                tag: 'item_image_${item.id}',
                child: CrossPlatformImage(
                  imagePath: item.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            // 信息区 — 固定高度，不参与溢出计算
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 名称
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  // 位置
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 11,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          item.location,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // 时间
                  Text(
                    item.formattedDate,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

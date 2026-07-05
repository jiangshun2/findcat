import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/theme.dart';
import '../../config/routes.dart';

/// 空状态页面 - 当没有物品时显示
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 插图图标
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 56,
                color: AppTheme.primaryColor.withAlpha(150),
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            Text(
              '还没有记录任何物品',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.spacingSm),

            Text(
              '点击下方按钮，开始记录你的第一个物品吧',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingXl),

            // 快速开始按钮
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.addItem),
              icon: const Icon(Icons.add_rounded),
              label: const Text('开始记录'),
            ),
          ],
        ),
      ),
    );
  }
}

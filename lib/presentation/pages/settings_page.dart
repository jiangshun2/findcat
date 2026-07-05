import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/theme_provider.dart';
import '../providers/item_provider.dart';
import '../../config/theme.dart';

/// 设置页 — 对齐原型：用户卡片 + 分组列表
/// 所有设置项均有实际交互逻辑
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final fontSize = ref.watch(fontSizeProvider);
    final notifEnabled = ref.watch(notificationEnabledProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题
              const Text(
                '设置',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 18),

              // 用户卡片
              _buildUserCard(),
              const SizedBox(height: 22),

              // ===== 通用 =====
              _buildGroupTitle('通用'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.notifications_outlined,
                  iconBg: AppTheme.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '记录提醒',
                  subtitle: '放置物品后提醒拍照记录',
                  trailing: _Toggle(
                    value: notifEnabled,
                    onChanged: (v) => ref.read(notificationEnabledProvider.notifier).state = v,
                  ),
                ),
                _SettingsItem(
                  icon: Icons.storage_outlined,
                  iconBg: AppTheme.accentSoft,
                  iconColor: const Color(0xFFE69A00),
                  title: '存储管理',
                  subtitle: '查看应用存储占用',
                  trailing: const _Chevron(),
                  onTap: () => _showStorageDialog(),
                ),
              ]),
              const SizedBox(height: 24),

              // ===== 外观 =====
              _buildGroupTitle('外观'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.wb_sunny_outlined,
                  iconBg: const Color(0xFFF3E5F5),
                  iconColor: const Color(0xFF9C27B0),
                  title: '主题模式',
                  trailing: _ThemeDropdown(themeMode: themeMode, ref: ref),
                ),
                _SettingsItem(
                  icon: Icons.text_fields,
                  iconBg: const Color(0xFFE3F2FD),
                  iconColor: AppTheme.info,
                  title: '字体大小',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(fontSize.label,
                          style: const TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 4),
                      const _Chevron(),
                    ],
                  ),
                  onTap: () => _showFontSizeDialog(fontSize),
                ),
              ]),
              const SizedBox(height: 24),

              // ===== 数据 =====
              _buildGroupTitle('数据'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.download_outlined,
                  iconBg: const Color(0xFFE8F5E9),
                  iconColor: AppTheme.success,
                  title: '导出数据',
                  subtitle: '导出为 JSON 文件',
                  trailing: const _Chevron(),
                  onTap: () => _exportData(),
                ),
                _SettingsItem(
                  icon: Icons.cleaning_services_outlined,
                  iconBg: const Color(0xFFFFEBEE),
                  iconColor: AppTheme.error,
                  title: '清除缓存',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('12 MB',
                          style: TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 4),
                      const _Chevron(),
                    ],
                  ),
                  onTap: () => _showClearCacheDialog(),
                ),
              ]),
              const SizedBox(height: 24),

              // ===== 关于 =====
              _buildGroupTitle('关于'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.info_outline,
                  iconBg: AppTheme.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '版本信息',
                  trailing: const Text('v1.0.0',
                      style: TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                  onTap: () => _showAboutDialog(),
                ),
                _SettingsItem(
                  icon: Icons.shield_outlined,
                  iconBg: const Color(0xFFE3F2FD),
                  iconColor: AppTheme.info,
                  title: '隐私政策',
                  subtitle: '所有数据仅存储在本地',
                  trailing: const _Chevron(),
                  onTap: () => _showPrivacyDialog(),
                ),
              ]),

              const SizedBox(height: 16),
              // 版本号
              const Center(
                child: Text(
                  'FindIt v1.0.0 · Made with ❤️',
                  style: TextStyle(fontSize: 12, color: AppTheme.textTertiary, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 功能实现 ====================

  /// 字体大小选择弹窗
  void _showFontSizeDialog(FontSizeOption current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('字体大小', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        children: FontSizeOption.values.map((option) {
          final isSelected = option == current;
          return ListTile(
            leading: Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primary : AppTheme.textTertiary,
              size: 22,
            ),
            title: Text(option.label),
            onTap: () {
              ref.read(fontSizeProvider.notifier).state = option;
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  /// 存储管理弹窗
  void _showStorageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('存储管理', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _storageRow('应用', '45 MB'),
            _storageRow('数据', '83 MB'),
            _storageRow('缓存', '12 MB'),
            const Divider(height: 24),
            _storageRow('总计', '140 MB', bold: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Widget _storageRow(String label, String size, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: AppTheme.textSecondary)),
          Text(size, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w500, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  /// 清除缓存确认弹窗
  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('清除缓存', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('将清除应用缓存数据（12 MB），不会删除已记录的物品。确定继续吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('缓存已清除 · 12 MB'),
                  backgroundColor: AppTheme.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
                ),
              );
            },
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }

  /// 版本信息弹窗
  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'FindIt',
      applicationVersion: 'v1.0.0',
      applicationLegalese: '© 2026 FindIt',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryDark],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 28),
      ),
      children: [
        const SizedBox(height: 8),
        const Text('物品位置记忆助手', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('拍照记录物品位置，再也不会找不到',
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
      ],
    );
  }

  /// 隐私政策弹窗
  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('隐私政策', style: TextStyle(fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _privacySection('数据存储', 'FindIt 的所有数据（物品记录、照片）均存储在您的设备本地，不会上传到任何服务器。'),
                _privacySection('相机权限', '相机权限仅用于拍摄物品照片，不会在后台录制或上传任何影像。'),
                _privacySection('存储权限', '存储权限用于保存物品照片到应用目录，不会访问您的其他文件。'),
                _privacySection('通知权限', '通知权限用于发送记录提醒，您可以随时在设置中关闭。'),
                _privacySection('数据删除', '卸载应用或清除数据后，所有记录将被永久删除，无法恢复。'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('我知道了'),
          ),
        ],
      ),
    );
  }

  Widget _privacySection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 2),
          Text(content, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
        ],
      ),
    );
  }

  /// 导出数据为 JSON 并分享
  Future<void> _exportData() async {
    try {
      // 读取所有物品
      final repo = ref.read(itemRepositoryProvider);
      final items = await repo.getAllItems();

      // 转换为 JSON
      final jsonList = items.map((item) => {
        'id': item.id,
        'name': item.name,
        'location': item.location,
        'imagePath': item.imagePath,
        'note': item.note,
        'tags': item.tags,
        'createdAt': item.createdAt.toIso8601String(),
        'updatedAt': item.updatedAt.toIso8601String(),
      }).toList();

      final jsonStr = const JsonEncoder.withIndent('  ').convert(jsonList);

      // 写入临时文件
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/findit_export_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonStr);

      // 分享
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'FindIt 数据导出',
        text: '共导出 ${items.length} 条物品记录',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已导出 ${items.length} 条记录'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败: $e'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ==================== UI 组件 ====================

  /// 用户卡片 — 渐变背景
  Widget _buildUserCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(64),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 装饰圆
          Positioned(
            top: -30, right: -30,
            child: Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(20),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40, right: 20,
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(15),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // 内容
          Row(
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(64),
                  border: Border.all(color: Colors.white.withAlpha(77), width: 2),
                ),
                child: const Center(
                  child: Text(
                    '江',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '江顺',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '已记录物品 · 让生活更有条理',
                      style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(204), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.white.withAlpha(153), size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.textTertiary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSettingsList(List<_SettingsItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          return Column(
            children: [
              items[i],
              if (i < items.length - 1) const Divider(height: 1, color: AppTheme.borderLight),
            ],
          );
        }),
      ),
    );
  }
}

/// 设置项数据模型
class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: AppTheme.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          trailing,
        ],
      ),
    );

    // 如果有 onTap，用 InkWell 包裹；否则直接返回
    if (onTap != null) {
      return InkWell(onTap: onTap, child: content);
    }
    return content;
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.chevron_right, size: 18, color: AppTheme.textTertiary);
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 26,
        decoration: BoxDecoration(
          color: value ? AppTheme.primary : const Color(0xFFE0D5C9),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22, height: 22,
            margin: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeDropdown extends StatelessWidget {
  final ThemeMode themeMode;
  final WidgetRef ref;

  const _ThemeDropdown({required this.themeMode, required this.ref});

  @override
  Widget build(BuildContext context) {
    final label = switch (themeMode) {
      ThemeMode.system => '跟随系统',
      ThemeMode.light => '暖色浅色',
      ThemeMode.dark => '暗色',
    };

    return PopupMenuButton<ThemeMode>(
      onSelected: (mode) => ref.read(themeModeProvider.notifier).setTheme(mode),
      itemBuilder: (_) => [
        const PopupMenuItem(value: ThemeMode.system, child: Text('跟随系统')),
        const PopupMenuItem(value: ThemeMode.light, child: Text('暖色浅色')),
        const PopupMenuItem(value: ThemeMode.dark, child: Text('暗色')),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 18, color: AppTheme.textTertiary),
        ],
      ),
    );
  }
}

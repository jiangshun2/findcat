import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/theme_provider.dart';
import '../providers/item_provider.dart';
import '../providers/user_profile_provider.dart';
import '../../config/theme.dart';
import '../widgets/app_svg_icons.dart';

/// 设置页 — 对齐原型：用户卡片 + 分组列表
/// 所有设置项均有实际交互逻辑
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _cacheSizeText = '计算中...';
  String _dataSizeText = '计算中...';
  String _totalSizeText = '计算中...';

  @override
  void initState() {
    super.initState();
    _calculateStorage();
  }

  /// 递归计算目录大小（字节）
  Future<int> _dirSize(Directory dir) async {
    if (!await dir.exists()) return 0;
    int total = 0;
    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
    } catch (_) {
      // 忽略无权限的文件
    }
    return total;
  }

  /// 格式化文件大小
  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// 计算应用存储占用
  Future<void> _calculateStorage() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = await getTemporaryDirectory();
      final supportDir = await getApplicationSupportDirectory();

      // 应用程序文件（代码、资源 — 估算 APK 内的资源）
      // Flutter 应用的应用文件主要是数据库和图片
      final dataBytes = await _dirSize(appDir) + await _dirSize(supportDir);
      final cacheBytes = await _dirSize(cacheDir);

      if (mounted) {
        setState(() {
          _dataSizeText = _formatSize(dataBytes);
          _cacheSizeText = _formatSize(cacheBytes);
          _totalSizeText = _formatSize(dataBytes + cacheBytes);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cacheSizeText = '未知';
          _dataSizeText = '未知';
          _totalSizeText = '未知';
        });
      }
    }
  }

  /// 清除缓存 — 真实删除临时目录内容
  Future<void> _clearCache() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        await for (final entity in cacheDir.list()) {
          try {
            if (entity is File) {
              await entity.delete();
            } else if (entity is Directory) {
              await entity.delete(recursive: true);
            }
          } catch (_) {
            // 忽略删除失败的文件
          }
        }
      }

      // 重新计算
      await _calculateStorage();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('缓存已清除'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('清除失败: $e'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final fontSize = ref.watch(fontSizeProvider);
    final notifEnabled = ref.watch(notificationEnabledProvider);
    final profile = ref.watch(userProfileProvider);
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题
              Text(
                '设置',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),

              // 用户卡片 — 点击跳转编辑
              GestureDetector(
                onTap: () => context.push('/profile'),
                child: _buildUserCard(profile),
              ),
              const SizedBox(height: 22),

              // ===== 通用 =====
              _buildGroupTitle('通用'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.notifications_outlined,
                  iconBg: colors.primarySoft,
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
                  iconBg: colors.accentSoft,
                  iconColor: colors.textSecondary,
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
                  iconBg: colors.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '主题模式',
                  trailing: _ThemeDropdown(themeMode: themeMode, ref: ref),
                ),
                _SettingsItem(
                  icon: Icons.text_fields,
                  iconBg: colors.primarySoft,
                  iconColor: AppTheme.info,
                  title: '字体大小',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(fontSize.label,
                          style: TextStyle(fontSize: 13, color: colors.textTertiary, fontWeight: FontWeight.w500)),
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
                  iconBg: colors.primarySoft,
                  iconColor: AppTheme.success,
                  title: '导出数据',
                  subtitle: '导出为 JSON 文件',
                  trailing: const _Chevron(),
                  onTap: () => _exportData(),
                ),
                _SettingsItem(
                  icon: Icons.cleaning_services_outlined,
                  iconBg: colors.error.withAlpha(26),
                  iconColor: AppTheme.error,
                  title: '清除缓存',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_cacheSizeText,
                          style: TextStyle(fontSize: 13, color: colors.textTertiary, fontWeight: FontWeight.w500)),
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
                  iconBg: colors.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '版本信息',
                  trailing: Text('v1.0.0',
                      style: TextStyle(fontSize: 13, color: colors.textTertiary, fontWeight: FontWeight.w500)),
                  onTap: () => _showAboutDialog(),
                ),
                _SettingsItem(
                  icon: Icons.shield_outlined,
                  iconBg: colors.primarySoft,
                  iconColor: AppTheme.info,
                  title: '隐私政策',
                  subtitle: '所有数据仅存储在本地',
                  trailing: const _Chevron(),
                  onTap: () => _showPrivacyDialog(),
                ),
              ]),

              const SizedBox(height: 16),
              // 版本号
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('FindIt v1.0.0 · Made with ', style: TextStyle(fontSize: 12, color: colors.textTertiary, fontWeight: FontWeight.w500)),
                    AppSvgIcon(AppSvgIconData.heart, size: 12, color: const Color(0xFFE53935)),
                  ],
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
    final colors = AppTheme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('字体大小', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        children: FontSizeOption.values.map((option) {
          final isSelected = option == current;
          return ListTile(
            leading: Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primary : colors.textTertiary,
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

  /// 存储管理弹窗 — 真实数据
  void _showStorageDialog() {
    final colors = AppTheme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('存储管理', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _storageRow('应用数据', _dataSizeText),
            _storageRow('缓存', _cacheSizeText),
            const Divider(height: 24),
            _storageRow('总计', _totalSizeText, bold: true),
            const SizedBox(height: 8),
            Text(
              '缓存可通过「清除缓存」功能释放。应用数据包含物品记录和照片。',
              style: TextStyle(fontSize: 11, color: colors.textTertiary, height: 1.5),
            ),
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
    final colors = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: colors.textSecondary)),
          Text(size, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w500, color: colors.textPrimary)),
        ],
      ),
    );
  }

  /// 清除缓存确认弹窗
  void _showClearCacheDialog() {
    final colors = AppTheme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('清除缓存', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('将清除应用缓存数据（$_cacheSizeText），不会删除已记录的物品。确定继续吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _clearCache();
            },
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }

  /// 版本信息弹窗
  void _showAboutDialog() {
    final colors = AppTheme.of(context);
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
            style: TextStyle(fontSize: 13, color: colors.textSecondary)),
      ],
    );
  }

  /// 隐私政策弹窗
  void _showPrivacyDialog() {
    final colors = AppTheme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('隐私政策', style: TextStyle(fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _privacySection('数据存储', 'FindIt 的所有数据（物品记录、照片、用户信息）均存储在您的设备本地，不会上传到任何服务器。'),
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
    final colors = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary)),
          const SizedBox(height: 2),
          Text(content, style: TextStyle(fontSize: 13, color: colors.textSecondary, height: 1.5)),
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

  /// 用户卡片 — 渐变背景，从 provider 读取
  Widget _buildUserCard(UserProfile profile) {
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
              // 头像：有图显示图，无图显示首字
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(64),
                  border: Border.all(color: Colors.white.withAlpha(77), width: 2),
                ),
                child: profile.hasAvatar
                    ? ClipOval(
                        child: Image.file(
                          File(profile.avatarPath!),
                          fit: BoxFit.cover,
                          width: 56,
                          height: 56,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              profile.initial,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          profile.initial,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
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
    final colors = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: colors.textTertiary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSettingsList(List<_SettingsItem> items) {
    final colors = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: colors.borderLight),
        boxShadow: AppTheme.shadowSoft(context),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          return Column(
            children: [
              items[i],
              if (i < items.length - 1) Divider(height: 1, color: colors.borderLight),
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
    final colors = AppTheme.of(context);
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
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.textPrimary),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: colors.textTertiary),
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
    final colors = AppTheme.of(context);
    return Icon(Icons.chevron_right, size: 18, color: colors.textTertiary);
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 26,
        decoration: BoxDecoration(
          color: value ? AppTheme.primary : colors.borderLight,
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
    final colors = AppTheme.of(context);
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
          Text(label, style: TextStyle(fontSize: 13, color: colors.textTertiary, fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
        ],
      ),
    );
  }
}

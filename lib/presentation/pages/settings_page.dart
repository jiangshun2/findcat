import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_provider.dart';
import '../../config/theme.dart';

/// 设置页 — 对齐原型：用户卡片 + 分组列表
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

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

              // 通用
              _buildGroupTitle('通用'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.notifications_outlined,
                  iconBg: AppTheme.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '记录提醒',
                  subtitle: '放置物品后提醒拍照记录',
                  trailing: _Toggle(value: true, onChanged: (_) {}),
                ),
                _SettingsItem(
                  icon: Icons.storage_outlined,
                  iconBg: AppTheme.accentSoft,
                  iconColor: const Color(0xFFE69A00),
                  title: '存储管理',
                  subtitle: '已使用 128 MB',
                  trailing: const _Chevron(),
                ),
              ]),
              const SizedBox(height: 24),

              // 外观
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
                      const Text('标准', style: TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 4),
                      const _Chevron(),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // 数据
              _buildGroupTitle('数据'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.download_outlined,
                  iconBg: const Color(0xFFE8F5E9),
                  iconColor: AppTheme.success,
                  title: '导出数据',
                  trailing: const _Chevron(),
                ),
                _SettingsItem(
                  icon: Icons.cleaning_services_outlined,
                  iconBg: const Color(0xFFFFEBEE),
                  iconColor: AppTheme.error,
                  title: '清除缓存',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('12 MB', style: TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 4),
                      const _Chevron(),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // 关于
              _buildGroupTitle('关于'),
              _buildSettingsList([
                _SettingsItem(
                  icon: Icons.info_outline,
                  iconBg: AppTheme.primarySoft,
                  iconColor: AppTheme.primary,
                  title: '版本信息',
                  trailing: const Text('v1.0.0', style: TextStyle(fontSize: 13, color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                ),
                _SettingsItem(
                  icon: Icons.shield_outlined,
                  iconBg: const Color(0xFFE3F2FD),
                  iconColor: AppTheme.info,
                  title: '隐私政策',
                  subtitle: '所有数据仅存储在本地',
                  trailing: const _Chevron(),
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

  const _SettingsItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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

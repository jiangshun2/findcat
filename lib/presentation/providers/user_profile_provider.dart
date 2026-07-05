import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 用户信息模型
class UserProfile {
  final String name;
  final String? avatarPath;

  const UserProfile({
    required this.name,
    this.avatarPath,
  });

  /// 获取姓名首字（用于头像占位）
  String get initial =>
      name.isNotEmpty ? name[0] : '?';

  /// 是否已设置头像
  bool get hasAvatar => avatarPath != null && avatarPath!.isNotEmpty;

  UserProfile copyWith({
    String? name,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }
}

/// SharedPreferences 实例 Provider（在 main.dart 中 override 注入）
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// 用户信息 StateNotifier
class UserProfileNotifier extends StateNotifier<UserProfile> {
  final SharedPreferences _prefs;

  static const _keyName = 'user_name';
  static const _keyAvatar = 'user_avatar';

  UserProfileNotifier(this._prefs)
      : super(UserProfile(
          name: _prefs.getString(_keyName) ?? '',
          avatarPath: _prefs.getString(_keyAvatar),
        ));

  /// 是否已完成初始设置（名字非空）
  bool get isOnboarded => state.name.isNotEmpty;

  /// 更新用户名
  Future<void> setName(String name) async {
    final trimmed = name.trim();
    await _prefs.setString(_keyName, trimmed);
    state = state.copyWith(name: trimmed);
  }

  /// 更新头像路径
  Future<void> setAvatar(String path) async {
    await _prefs.setString(_keyAvatar, path);
    state = state.copyWith(avatarPath: path);
  }

  /// 清除头像
  Future<void> clearAvatar() async {
    await _prefs.remove(_keyAvatar);
    state = state.copyWith(clearAvatar: true);
  }

  /// 完成初始设置
  Future<void> completeOnboarding(String name, {String? avatarPath}) async {
    await setName(name);
    if (avatarPath != null) {
      await setAvatar(avatarPath);
    }
  }
}

/// 用户信息 Provider
final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserProfileNotifier(prefs);
});

/// 是否已完成初始设置
final isOnboardedProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider).name.isNotEmpty;
});

/// FindIt 应用常量
class AppConstants {
  AppConstants._();

  /// 应用信息
  static const String appName = 'FindIt';
  static const String appVersion = '1.0.0';
  static const String appDescription = '物品位置记忆助手';

  /// 数据库
  static const String databaseName = 'findit.db';
  static const int databaseVersion = 1;

  /// 图片
  static const int imageQuality = 85;
  static const int thumbnailSize = 300;
  static const String imageDirectory = 'findit_images';

  /// 搜索
  static const int searchDebounceMs = 300;
  static const int searchMinChars = 1;

  /// 相机
  static const double cameraAspectRatio = 4 / 3;

  /// 列表
  static const int pageSize = 20;
}

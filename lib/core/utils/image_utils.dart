import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';

/// 图片处理工具
class ImageUtils {
  /// 生成缩略图
  static Future<File> createThumbnail(String sourcePath) async {
    final sourceFile = File(sourcePath);
    final bytes = await sourceFile.readAsBytes();
    final original = img.decodeImage(bytes);

    if (original == null) {
      throw Exception('无法解码图片: $sourcePath');
    }

    // 缩放
    final thumbnail = img.copyResize(
      original,
      width: AppConstants.thumbnailSize,
      height: AppConstants.thumbnailSize,
    );

    // 保存缩略图
    final dir = p.dirname(sourcePath);
    final name = p.basenameWithoutExtension(sourcePath);
    final thumbPath = p.join(dir, '${name}_thumb.jpg');
    final thumbFile = File(thumbPath);
    await thumbFile.writeAsBytes(img.encodeJpg(thumbnail, quality: AppConstants.imageQuality));

    return thumbFile;
  }

  /// 压缩图片
  static Future<File> compressImage(String sourcePath, {int quality = 85}) async {
    final sourceFile = File(sourcePath);
    final bytes = await sourceFile.readAsBytes();
    final original = img.decodeImage(bytes);

    if (original == null) {
      throw Exception('无法解码图片: $sourcePath');
    }

    // 如果图片过大，缩放
    img.Image compressed = original;
    if (original.width > 1920 || original.height > 1920) {
      compressed = img.copyResize(original, width: 1920, height: 1920);
    }

    final compressedPath = sourcePath.replaceAll('.jpg', '_compressed.jpg');
    final compressedFile = File(compressedPath);
    await compressedFile.writeAsBytes(img.encodeJpg(compressed, quality: quality));

    // 替换原文件
    await compressedFile.copy(sourcePath);
    await compressedFile.delete();

    return File(sourcePath);
  }

  /// 获取图片宽高比
  static Future<double> getAspectRatio(String path) async {
    final file = File(path);
    if (!await file.exists()) return AppConstants.cameraAspectRatio;

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return AppConstants.cameraAspectRatio;

    return decoded.width / decoded.height;
  }
}

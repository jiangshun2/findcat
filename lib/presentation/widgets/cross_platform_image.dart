import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// 跨平台图片组件
/// - 原生平台：使用 Image.file 加载本地文件
/// - Web 平台：显示占位图标（浏览器无法访问本地文件系统）
class CrossPlatformImage extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData placeholderIcon;
  final Color? placeholderColor;
  final Color? placeholderBg;
  final BorderRadius? borderRadius;

  const CrossPlatformImage({
    super.key,
    this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
    this.placeholderColor,
    this.placeholderBg,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Web 平台或无图片路径 → 显示占位符
    if (imagePath == null || imagePath!.isEmpty || kIsWeb) {
      return _buildPlaceholder(theme);
    }

    // 原生平台 → Image.file
    Widget image = Image.file(
      File(imagePath!),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _buildPlaceholder(theme),
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _buildPlaceholder(ThemeData theme) {
    final color = placeholderColor ?? theme.colorScheme.primary;
    final bg = placeholderBg ?? color.withAlpha(20);

    if (width != null && height != null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: borderRadius,
        ),
        child: Icon(
          placeholderIcon,
          color: color,
          size: (width! < height! ? width! : height!) * 0.5,
        ),
      );
    }

    return Icon(placeholderIcon, color: color);
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// 纯相机预览组件
/// 只负责 CameraPreview 渲染 + 拍照/闪光灯控制
/// 所有 UI 控制按钮由父组件提供，避免重叠
class CameraView extends StatefulWidget {
  final CameraDescription camera;
  final ValueChanged<String> onImageCaptured;
  final VoidCallback? onInitialized;
  final VoidCallback? onError;

  const CameraView({
    super.key,
    required this.camera,
    required this.onImageCaptured,
    this.onInitialized,
    this.onError,
  });

  @override
  CameraViewState createState() => CameraViewState();
}

class CameraViewState extends State<CameraView> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;

  /// 外部通过 GlobalKey 调用拍照
  Future<void> takePicture() async {
    if (_controller == null || !_isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);

    try {
      final image = await _controller!.takePicture();

      // 保存到应用目录
      final directory = await getApplicationDocumentsDirectory();
      final imageDir = Directory(p.join(directory.path, 'findit_images'));
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      final fileName = 'item_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(imageDir.path, fileName);
      await File(image.path).copy(savedPath);

      widget.onImageCaptured(savedPath);
    } catch (e) {
      debugPrint('拍照失败: $e');
      widget.onError?.call();
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  /// 外部通过 GlobalKey 调用闪光灯切换
  Future<void> toggleFlash() async {
    if (_controller == null || !_isInitialized) return;

    try {
      if (_isFlashOn) {
        await _controller!.setFlashMode(FlashMode.off);
      } else {
        await _controller!.setFlashMode(FlashMode.torch);
      }
      if (mounted) setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      debugPrint('闪光灯切换失败: $e');
    }
  }

  bool get isFlashOn => _isFlashOn;
  bool get isCapturing => _isCapturing;
  bool get isInitialized => _isInitialized;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
        widget.onInitialized?.call();
      }
    } catch (e) {
      debugPrint('相机初始化失败: $e');
      widget.onError?.call();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // 纯预览，无控制栏 — 所有 UI 由父组件管理
    return Container(
      color: Colors.black,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.previewSize?.height ?? 1,
              height: _controller!.value.previewSize?.width ?? 1,
              child: CameraPreview(_controller!),
            ),
          ),
        ),
      ),
    );
  }
}

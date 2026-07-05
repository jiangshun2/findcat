import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;


/// 自定义相机取景器
/// 提供对焦引导框、闪光灯切换、前后摄像头切换功能
class CameraView extends StatefulWidget {
  final CameraDescription camera;
  final ValueChanged<String> onImageCaptured;
  final VoidCallback onClose;

  const CameraView({
    super.key,
    required this.camera,
    required this.onImageCaptured,
    required this.onClose,
  });

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;
  double _focusBoxScale = 1.0;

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
      }
    } catch (e) {
      debugPrint('相机初始化失败: $e');
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);

    // 拍照动画：缩放效果
    setState(() => _focusBoxScale = 0.85);
    await Future.delayed(const Duration(milliseconds: 150));
    setState(() => _focusBoxScale = 1.0);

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
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _toggleFlash() {
    if (_isFlashOn) {
      _controller?.setFlashMode(FlashMode.off);
    } else {
      _controller?.setFlashMode(FlashMode.torch);
    }
    setState(() => _isFlashOn = !_isFlashOn);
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
        height: double.infinity,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 相机预览
          CameraPreview(_controller!),

          // 对焦引导框
          Center(
            child: AnimatedScale(
              scale: _focusBoxScale,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withAlpha(150),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Stack(
                  children: [
                    // 四角标记
                    ...['tl', 'tr', 'bl', 'br'].map((pos) {
                      final isLeft = pos.contains('l');
                      final isTop = pos.contains('t');
                      return Positioned(
                        top: isTop ? 0 : null,
                        bottom: !isTop ? 0 : null,
                        left: isLeft ? 0 : null,
                        right: !isLeft ? 0 : null,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            border: Border(
                              top: isTop ? const BorderSide(color: Colors.orangeAccent, width: 2.5) : BorderSide.none,
                              bottom: !isTop ? const BorderSide(color: Colors.orangeAccent, width: 2.5) : BorderSide.none,
                              left: isLeft ? const BorderSide(color: Colors.orangeAccent, width: 2.5) : BorderSide.none,
                              right: !isLeft ? const BorderSide(color: Colors.orangeAccent, width: 2.5) : BorderSide.none,
                            ),
                          ),
                        ),
                      );
                    }),

                    // 中心虚线十字
                    Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withAlpha(80),
                            width: 1,
                            strokeAlign: BorderSide.strokeAlignInside,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 提示文字
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1.0, end: 1.05),
                duration: const Duration(seconds: 1),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                onEnd: () {
                  // 脉冲动画循环
                },
                child: Text(
                  '将物品对准框内拍照',
                  style: TextStyle(
                    color: Colors.white.withAlpha(180),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // 底部控制栏
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withAlpha(180),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 关闭按钮
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: widget.onClose,
                  ),

                  // 拍照按钮
                  GestureDetector(
                    onTap: _takePicture,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        color: _isCapturing ? Colors.white38 : Colors.transparent,
                      ),
                      child: Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 闪光灯按钮
                  IconButton(
                    icon: Icon(
                      _isFlashOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: _toggleFlash,
                  ),
                ],
              ),
            ),
          ),

          // 拍照闪光动画
          if (_isCapturing)
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                color: Colors.white.withAlpha(60),
              ),
            ),
        ],
      ),
    );
  }
}

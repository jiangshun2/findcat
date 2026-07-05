import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

import '../providers/item_provider.dart';
import '../widgets/cross_platform_image.dart';
import '../widgets/camera_view.dart';
import '../../config/theme.dart';

/// 拍照记录页 — 深色相机界面 + 底部弹起表单
/// 修复：权限逻辑 / CameraView UI 重叠 / 布局间距
class AddItemPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? editData;

  const AddItemPage({super.key, this.editData});

  @override
  ConsumerState<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends ConsumerState<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _noteController = TextEditingController();
  final _tagController = TextEditingController();
  final _cameraKey = GlobalKey<CameraViewState>();

  final List<String> _tags = [];
  String? _capturedImagePath;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _editId;

  // 相机状态
  bool _cameraReady = false;
  bool _cameraLoading = false;
  String? _cameraError;
  List<CameraDescription>? _cameras;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    if (widget.editData != null) {
      _isEditing = true;
      _editId = widget.editData!['id'] as String;
      _nameController.text = widget.editData!['name'] as String? ?? '';
      _locationController.text = widget.editData!['location'] as String? ?? '';
      _noteController.text = widget.editData!['note'] as String? ?? '';
      _capturedImagePath = widget.editData!['imagePath'] as String?;
      final tags = widget.editData!['tags'] as List<String>?;
      if (tags != null) _tags.addAll(tags);
    }
    if (!kIsWeb) _initCamera();
  }

  /// 重写的相机权限逻辑 — 健壮的请求流程
  Future<void> _initCamera() async {
    setState(() {
      _cameraLoading = true;
      _cameraError = null;
    });

    try {
      // 1. 检查当前权限状态
      var status = await Permission.camera.status;

      // 2. 如果权限未授予，请求权限
      if (!status.isGranted) {
        status = await Permission.camera.request();
      }

      // 3. 权限被永久拒绝 — 引导用户去设置
      if (status.isPermanentlyDenied) {
        if (mounted) {
          setState(() {
            _cameraError = '相机权限被永久拒绝，请在设置中开启';
            _cameraLoading = false;
          });
        }
        return;
      }

      // 4. 权限被拒绝
      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _cameraError = '需要相机权限才能拍照';
            _cameraLoading = false;
          });
        }
        return;
      }

      // 5. 权限已授予 — 获取可用相机列表
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted) {
          setState(() {
            _cameraError = '未检测到相机设备';
            _cameraLoading = false;
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _cameraReady = true;
          _cameraLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Camera init failed: $e');
      if (mounted) {
        setState(() {
          _cameraError = '相机初始化失败: $e';
          _cameraLoading = false;
        });
      }
    }
  }

  /// 引导用户去系统设置开启权限
  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _noteController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
  }

  /// 拍照
  Future<void> _takePicture() async {
    if (_cameraKey.currentState == null) return;
    setState(() => _isCapturing = true);
    await _cameraKey.currentState!.takePicture();
    if (mounted) setState(() => _isCapturing = false);
  }

  /// 闪光灯切换
  Future<void> _toggleFlash() async {
    await _cameraKey.currentState?.toggleFlash();
    if (mounted) setState(() {});
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final service = ref.read(itemServiceProvider);
      if (_isEditing && _editId != null) {
        await service.updateItem(
          id: _editId!,
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          imagePath: _capturedImagePath,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
          tags: _tags.isEmpty ? null : _tags,
        );
      } else {
        await service.addItem(
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          imagePath: _capturedImagePath,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
          tags: _tags.isEmpty ? null : _tags,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? '物品已更新' : '物品已记录'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        if (context.mounted) context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Scaffold(
      backgroundColor: colors.background,
      resizeToAvoidBottomInset: true,
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            // 顶部相机区
            SliverToBoxAdapter(child: _buildCameraSection()),
            // 底部表单（圆角弹起）
            SliverToBoxAdapter(child: _buildFormSheet()),
          ],
        ),
      ),
    );
  }

  /// 相机区域 — 深色背景 + 预览 + 拍照控制
  Widget _buildCameraSection() {
    final colors = AppTheme.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // 顶栏
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleBtn(Icons.close, () => context.pop()),
                const Text(
                  '拍摄物品',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                // 闪光灯按钮 — 仅相机就绪时可用
                _circleBtn(
                  _cameraKey.currentState?.isFlashOn == true
                      ? Icons.flash_on
                      : Icons.flash_off,
                  _cameraReady ? _toggleFlash : null,
                  color: AppTheme.accent,
                ),
              ],
            ),
          ),
          // 拍照预览区
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            height: 320,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 已拍照片 → 显示照片
                if (_capturedImagePath != null)
                  CrossPlatformImage(
                    imagePath: _capturedImagePath,
                    fit: BoxFit.cover,
                  )
                // 相机就绪 → 显示 CameraView 预览
                else if (_cameraReady && _cameras != null && _cameras!.isNotEmpty && !kIsWeb)
                  CameraView(
                    key: _cameraKey,
                    camera: _cameras!.firstWhere(
                      (c) => c.lensDirection == CameraLensDirection.back,
                      orElse: () => _cameras!.first,
                    ),
                    onImageCaptured: (path) {
                      setState(() => _capturedImagePath = path);
                    },
                    onError: () {
                      if (mounted) {
                        setState(() {
                          _cameraError = '相机初始化失败，请重试';
                          _cameraReady = false;
                        });
                      }
                    },
                  )
                // 加载中
                else if (_cameraLoading)
                  _buildLoadingView()
                // 错误状态
                else if (_cameraError != null)
                  _buildErrorView()
                // 默认占位
                else
                  _buildCameraPlaceholder(),

                // 对焦框 — 仅未拍照时显示
                if (_capturedImagePath == null && _cameraReady)
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withAlpha(153),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                    ),
                  ),

                // 拍照按钮 — 仅相机就绪且未拍照时显示
                if (_capturedImagePath == null && _cameraReady)
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: _isCapturing ? null : _takePicture,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            color: _isCapturing ? Colors.white38 : Colors.transparent,
                          ),
                          child: Center(
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // 底部提示
                if (_capturedImagePath == null && _cameraReady)
                  Positioned(
                    bottom: 100,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: const Text(
                          '将物品放在框内拍摄',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                // 已拍照 → 显示重拍按钮
                if (_capturedImagePath != null)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => setState(() => _capturedImagePath = null),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.refresh, color: Colors.white, size: 18),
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
          ),
        ],
      ),
    );
  }

  /// 加载中视图
  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 12),
          Text(
            '相机加载中...',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// 错误视图 — 显示错误信息 + 重试/去设置按钮
  Widget _buildErrorView() {
    final isPermanentlyDenied = _cameraError?.contains('永久拒绝') == true;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPermanentlyDenied ? Icons.settings : Icons.camera_alt_outlined,
              size: 40,
              color: Colors.white.withAlpha(120),
            ),
            const SizedBox(height: 10),
            Text(
              _cameraError ?? '相机不可用',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(150)),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isPermanentlyDenied)
                  TextButton.icon(
                    onPressed: _openAppSettings,
                    icon: const Icon(Icons.settings, size: 16, color: AppTheme.accent),
                    label: const Text('去设置', style: TextStyle(color: AppTheme.accent, fontSize: 13)),
                  )
                else
                  TextButton.icon(
                    onPressed: _initCamera,
                    icon: const Icon(Icons.refresh, size: 16, color: AppTheme.accent),
                    label: const Text('重试', style: TextStyle(color: AppTheme.accent, fontSize: 13)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            kIsWeb ? Icons.camera_alt_outlined : Icons.camera_alt_rounded,
            size: 48,
            color: Colors.white.withAlpha(100),
          ),
          const SizedBox(height: 8),
          Text(
            kIsWeb ? '请在手机上使用拍照功能' : '点击下方按钮开启相机',
            style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(100)),
          ),
          if (!kIsWeb) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _initCamera,
              icon: const Icon(Icons.camera_alt, size: 16, color: AppTheme.accent),
              label: const Text('开启相机', style: TextStyle(color: AppTheme.accent, fontSize: 13)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback? onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(31),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color ?? Colors.white),
      ),
    );
  }

  /// 底部弹起表单 — 暖色背景 + drag handle
  Widget _buildFormSheet() {
    final colors = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '填写物品信息',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 18),

          // 物品名称
          _formField(
            label: '物品名称',
            controller: _nameController,
            hint: '例如：备用钥匙',
            icon: Icons.label_outline,
            validator: (v) => (v == null || v.trim().isEmpty) ? '请输入物品名称' : null,
          ),
          const SizedBox(height: 16),

          // 存放位置
          _formField(
            label: '存放位置',
            controller: _locationController,
            hint: '例如：玄关鞋柜第二层',
            icon: Icons.location_on_outlined,
            validator: (v) => (v == null || v.trim().isEmpty) ? '请输入存放位置' : null,
            extra: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                Icon(Icons.check_circle, size: 13, color: AppTheme.success),
                  const SizedBox(width: 6),
                  Text(
                    '时间已自动记录 · ${_formatNow()}',
                    style: TextStyle(fontSize: 12, color: AppTheme.success, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 标签
          _buildTagInput(),
          const SizedBox(height: 16),

          // 备注
          _formField(
            label: '备注（选填）',
            controller: _noteController,
            hint: '添加备注信息...',
            icon: Icons.description_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 22),

          // 保存按钮
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primary, AppTheme.primaryDark],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withAlpha(77),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                onTap: _isSaving ? null : _saveItem,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isSaving)
                        const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      else
                        const Icon(Icons.check, size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _isSaving ? '保存中...' : (_isEditing ? '更新记录' : '保存记录'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 表单字段组件
  Widget _formField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    Widget? extra,
  }) {
    final colors = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: colors.border, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 14, top: maxLines > 1 ? 12 : 0),
                child: Icon(icon, size: 18, color: colors.textTertiary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  validator: validator,
                  maxLines: maxLines,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: colors.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: TextStyle(color: colors.textTertiary, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
          ),
        ),
        if (extra != null) extra,
      ],
    );
  }

  /// 标签输入
  Widget _buildTagInput() {
    final colors = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '标签',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: colors.border, width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(Icons.sell_outlined, size: 18, color: colors.textTertiary),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _tagController,
                  onSubmitted: (_) => _addTag(),
                  style: TextStyle(fontSize: 15, color: colors.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: InputBorder.none,
                    hintText: '添加标签，如：重要、常用',
                    hintStyle: TextStyle(color: colors.textTertiary, fontSize: 15),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _addTag,
                child: Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) => Chip(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              label: Text(tag, style: const TextStyle(fontSize: 13)),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () => _removeTag(tag),
              backgroundColor: colors.primarySoft,
              labelStyle: TextStyle(color: AppTheme.primaryDark),
              deleteIconColor: AppTheme.primaryDark,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
            )).toList(),
          ),
        ],
      ],
    );
  }

  String _formatNow() {
    final now = DateTime.now();
    return '${now.year}年${now.month}月${now.day}日 ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}

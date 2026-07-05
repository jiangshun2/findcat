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

/// 拍照记录页 — 对齐原型：深色相机界面 + 底部弹起表单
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

  final List<String> _tags = [];
  String? _capturedImagePath;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _editId;
  bool _cameraReady = false;
  List<CameraDescription>? _cameras;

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

  Future<void> _initCamera() async {
    try {
      final status = await Permission.camera.status;
      if (status.isDenied || status.isRestricted) {
        final result = await Permission.camera.request();
        if (!result.isGranted) return;
      }
      if (status.isPermanentlyDenied) return;
      _cameras = await availableCameras();
      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      debugPrint('Camera init failed: $e');
    }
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
            content: Text(_isEditing ? '物品已更新' : '物品已记录 ✅'),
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
    return Scaffold(
      backgroundColor: const Color(0xFF1A1410),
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

  /// 相机区域 — 深色背景 + 对焦框
  Widget _buildCameraSection() {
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
                _circleBtn(Icons.flash_on, () {}, color: AppTheme.accent),
              ],
            ),
          ),
          // 拍照预览区
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2018),
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 相机预览或已拍照片
                if (_capturedImagePath != null)
                  CrossPlatformImage(
                    imagePath: _capturedImagePath,
                    fit: BoxFit.cover,
                  )
                else if (_cameraReady && _cameras != null && _cameras!.isNotEmpty && !kIsWeb)
                  CameraView(
                    camera: _cameras!.firstWhere(
                      (c) => c.lensDirection == CameraLensDirection.back,
                      orElse: () => _cameras!.first,
                    ),
                    onImageCaptured: (path) {
                      setState(() => _capturedImagePath = path);
                    },
                    onClose: () => context.pop(),
                  )
                else
                  _buildCameraPlaceholder(),

                // 对焦框
                if (_capturedImagePath == null)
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

                // 底部提示
                if (_capturedImagePath == null)
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: const Text(
                          '📷 将物品放在框内拍摄',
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
              ],
            ),
          ),
        ],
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
            kIsWeb ? '请在手机上使用拍照功能' : '相机加载中...',
            style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(100)),
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap, {Color? color}) {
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
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.only(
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
                color: AppTheme.border,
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
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // 物品名称
          _formField(
            label: '物品名称',
            controller: _nameController,
            hint: '例如：备用钥匙',
            icon: Icons.label_outline,
            validator: (v) => (v == null || v.trim().isEmpty) ? '请输入物品名称' : null,
          ),
          const SizedBox(height: 14),

          // 存放位置
          _formField(
            label: '存放位置',
            controller: _locationController,
            hint: '例如：玄关鞋柜第二层',
            icon: Icons.location_on_outlined,
            validator: (v) => (v == null || v.trim().isEmpty) ? '请输入存放位置' : null,
            extra: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 13, color: AppTheme.success),
                  const SizedBox(width: 6),
                  Text(
                    '时间已自动记录 · ${_formatNow()}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.success, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 标签
          _buildTagInput(),
          const SizedBox(height: 14),

          // 备注
          _formField(
            label: '备注（选填）',
            controller: _noteController,
            hint: '添加备注信息...',
            icon: Icons.description_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 20),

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.border, width: 1.5),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Icon(icon, size: 16, color: AppTheme.textTertiary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  validator: validator,
                  maxLines: maxLines,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: const TextStyle(color: AppTheme.textTertiary, fontSize: 14),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '标签',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.border, width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(Icons.sell_outlined, size: 16, color: AppTheme.textTertiary),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _tagController,
                  onSubmitted: (_) => _addTag(),
                  style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    border: InputBorder.none,
                    hintText: '添加标签，如：重要、常用',
                    hintStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 14),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _addTag,
                child: Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _tags.map((tag) => Chip(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              label: Text(tag, style: const TextStyle(fontSize: 13)),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () => _removeTag(tag),
              backgroundColor: AppTheme.primarySoft,
              labelStyle: const TextStyle(color: AppTheme.primaryDark),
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

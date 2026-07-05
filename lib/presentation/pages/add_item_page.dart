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
import '../../config/routes.dart';

/// 新增/编辑物品页面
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
      if (tags != null) {
        _tags.addAll(tags);
      }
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
    setState(() {
      _tags.remove(tag);
    });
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
            duration: const Duration(seconds: 2),
          ),
        );
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑物品' : '记录物品'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CameraSection(
                imagePath: _capturedImagePath,
                onImageCaptured: (path) {
                  setState(() => _capturedImagePath = path);
                },
              ),
              const SizedBox(height: AppTheme.spacingLg),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '物品名称 *',
                  hintText: '例如：备用钥匙',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入物品名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingMd),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: '存放位置 *',
                  hintText: '例如：书房抽屉第二层',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入存放位置';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // 标签输入
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _tagController,
                          decoration: const InputDecoration(
                            labelText: '添加标签',
                            hintText: '例如：重要、常用',
                            prefixIcon: Icon(Icons.local_offer_outlined),
                          ),
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _addTag(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _addTag,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  if (_tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _tags.map((tag) => Chip(
                        label: Text(tag),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () => _removeTag(tag),
                      )).toList(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: '备注',
                  hintText: '补充说明...',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 3,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: AppTheme.spacingXl),

              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveItem,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? '保存中...' : (_isEditing ? '更新物品' : '保存记录')),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
            ],
          ),
        ),
      ),
    );
  }
}

/// 拍照区域组件
/// Web 平台显示占位提示，原生平台支持拍照
class _CameraSection extends StatefulWidget {
  final String? imagePath;
  final ValueChanged<String> onImageCaptured;

  const _CameraSection({
    required this.imagePath,
    required this.onImageCaptured,
  });

  @override
  State<_CameraSection> createState() => _CameraSectionState();
}

class _CameraSectionState extends State<_CameraSection> {
  List<CameraDescription>? _cameras;
  bool _showCamera = false;

  @override
  void initState() {
    super.initState();
    // Web 平台跳过相机初始化
    if (!kIsWeb) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      final status = await Permission.camera.request();
      if (status.isGranted) {
        _cameras = await availableCameras();
        if (mounted) setState(() {});
      }
    } catch (e) {
      // 相机不可用，忽略
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Web 平台：相机不可用，显示提示
    if (kIsWeb) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('拍照功能', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('在手机上使用此功能', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }

    // 原生平台：显示相机预览或占位
    if (_showCamera && _cameras != null && _cameras!.isNotEmpty) {
      return CameraView(
        camera: _cameras!.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => _cameras!.first,
        ),
        onImageCaptured: (path) {
          setState(() => _showCamera = false);
          widget.onImageCaptured(path);
        },
        onClose: () => setState(() => _showCamera = false),
      );
    }

    return GestureDetector(
      onTap: () {
        if (_cameras != null && _cameras!.isNotEmpty) {
          setState(() => _showCamera = true);
        } else {
          _initCamera().then((_) {
            if (_cameras != null && _cameras!.isNotEmpty) {
              setState(() => _showCamera = true);
            }
          });
        }
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: widget.imagePath != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  CrossPlatformImage(
                    imagePath: widget.imagePath,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg - 1),
                  ),
                  Positioned(
                    top: 8, right: 8,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.black45,
                      child: IconButton(
                        icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                        onPressed: () => setState(() => _showCamera = true),
                      ),
                    ),
                  ),
                ],
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.camera_alt_outlined, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text('点击拍照', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text('为物品拍张照片，方便查找', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

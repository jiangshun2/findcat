import 'package:intl/intl.dart';

/// 物品领域实体 - 纯业务逻辑，不依赖任何框架
class Item {
  final String id;
  final String name;
  final String location;
  final String? imagePath;
  final String? note;
  final String? tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Item({
    required this.id,
    required this.name,
    required this.location,
    this.imagePath,
    this.note,
    this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 解析标签字符串为列表
  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
  }

  /// 格式化创建时间
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    
    return DateFormat('yyyy-MM-dd').format(createdAt);
  }

  Item copyWith({
    String? name,
    String? location,
    String? imagePath,
    String? note,
    String? tags,
    DateTime? updatedAt,
  }) {
    return Item(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      imagePath: imagePath ?? this.imagePath,
      note: note ?? this.note,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/item.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/database/database.dart';
import '../../data/database/dao/item_dao.dart';
import '../../data/demo_data.dart';

const _uuid = Uuid();

/// 数据库 Provider（单例，Web 上为 null）
final databaseProvider = Provider<AppDatabase?>((ref) {
  throw UnimplementedError('Database should be initialized in main()');
});

/// 仓库 Provider - 自动选择原生数据库或 Web 内存实现
final itemRepositoryProvider = Provider<IItemRepository>((ref) {
  final db = ref.watch(databaseProvider);
  if (db != null) {
    return ItemRepository(ItemDao(db));
  }
  // Web 平台：使用内存仓库
  return _InMemoryRepository();
});

/// 物品列表 Provider（实时流）
final itemListProvider = StreamProvider<List<Item>>((ref) {
  final repo = ref.watch(itemRepositoryProvider);
  return repo.watchAllItems();
});

/// 物品 CRUD 操作 Provider
final itemServiceProvider = Provider<ItemService>((ref) {
  return ItemService(ref.read(itemRepositoryProvider));
});

class ItemService {
  final IItemRepository _repository;

  ItemService(this._repository);

  /// 新增物品
  Future<void> addItem({
    required String name,
    required String location,
    String? imagePath,
    String? note,
    List<String>? tags,
  }) async {
    final item = Item(
      id: _uuid.v4(),
      name: name,
      location: location,
      imagePath: imagePath,
      note: note,
      tags: tags?.join(','),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repository.addItem(item);
  }

  /// 更新物品
  Future<void> updateItem({
    required String id,
    String? name,
    String? location,
    String? imagePath,
    String? note,
    List<String>? tags,
  }) async {
    final existing = await _repository.getItemById(id);
    if (existing == null) return;

    final updated = existing.copyWith(
      name: name,
      location: location,
      imagePath: imagePath,
      note: note,
      tags: tags?.join(','),
    );
    await _repository.updateItem(updated);
  }

  /// 删除物品
  Future<void> deleteItem(String id) async {
    await _repository.deleteItem(id);
  }

  /// 搜索物品
  Future<List<Item>> searchItems(String query) {
    return _repository.searchItems(query);
  }

  /// 获取所有标签
  Future<List<String>> getAllTags() {
    return _repository.getAllTags();
  }
}

/// Web 平台内存仓库实现
/// 使用 StreamController 实现 reactive 数据流
class _InMemoryRepository implements IItemRepository {
  final List<Item> _items = List.from(demoItems);
  final StreamController<List<Item>> _controller = StreamController<List<Item>>.broadcast();

  _InMemoryRepository() {
    // 初始发射 demo 数据
    _emit();
  }

  void _emit() {
    _controller.add(List.from(_items));
  }

  @override
  Stream<List<Item>> watchAllItems() {
    return _controller.stream;
  }

  @override
  Future<List<Item>> getAllItems() async => List.from(_items);

  @override
  Future<Item?> getItemById(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> addItem(Item item) async {
    _items.insert(0, item);
    _emit();
  }

  @override
  Future<void> updateItem(Item item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx >= 0) _items[idx] = item;
    _emit();
  }

  @override
  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    _emit();
  }

  @override
  Future<List<Item>> searchItems(String query) async {
    final q = query.toLowerCase();
    return _items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          (item.note?.toLowerCase().contains(q) ?? false) ||
          (item.tags?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Future<List<String>> getAllTags() async {
    final tags = <String>{};
    for (final item in _items) {
      tags.addAll(item.tagList);
    }
    return tags.toList();
  }

  @override
  Future<List<Item>> getItemsByTag(String tag) async {
    return _items.where((item) => item.tagList.contains(tag)).toList();
  }
}

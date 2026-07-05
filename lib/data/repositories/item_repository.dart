import 'package:drift/drift.dart';

import '../../domain/entities/item.dart';
import '../database/dao/item_dao.dart';
import '../database/database.dart';

/// 仓库抽象接口 - 让原生数据库和 Web 内存实现都实现同一套接口
abstract class IItemRepository {
  Stream<List<Item>> watchAllItems();
  Future<List<Item>> getAllItems();
  Future<Item?> getItemById(String id);
  Future<void> addItem(Item item);
  Future<void> updateItem(Item item);
  Future<void> deleteItem(String id);
  Future<List<Item>> searchItems(String query);
  Future<List<String>> getAllTags();
  Future<List<Item>> getItemsByTag(String tag);
}

/// 物品仓库 - 领域层与数据层的桥梁
/// 负责 Data ↔ Domain 的转换
class ItemRepository implements IItemRepository {
  final ItemDao _dao;

  ItemRepository(this._dao);

  /// Data → Domain 映射
  Item _toDomain(ItemData data) {
    return Item(
      id: data.id,
      name: data.name,
      location: data.location,
      imagePath: data.imagePath,
      note: data.note,
      tags: data.tags,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  /// Domain → Data 映射
  ItemsCompanion _toData(Item item) {
    return ItemsCompanion(
      id: Value(item.id),
      name: Value(item.name),
      location: Value(item.location),
      imagePath: Value(item.imagePath),
      note: Value(item.note),
      tags: Value(item.tags),
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt),
    );
  }

  @override
  Future<List<Item>> getAllItems() async {
    final dataList = await _dao.getAllItems();
    return dataList.map(_toDomain).toList();
  }

  @override
  Stream<List<Item>> watchAllItems() {
    return _dao.watchAllItems().map(
      (dataList) => dataList.map(_toDomain).toList(),
    );
  }

  @override
  Future<Item?> getItemById(String id) async {
    final data = await _dao.getItemById(id);
    return data != null ? _toDomain(data) : null;
  }

  @override
  Future<List<Item>> searchItems(String query) async {
    try {
      final dataList = await _dao.searchItems(query);
      return dataList.map(_toDomain).toList();
    } catch (e) {
      // FTS5 搜索失败时降级为 LIKE 模糊搜索
      final dataList = await _dao.searchItemsLike(query);
      return dataList.map(_toDomain).toList();
    }
  }

  /// 按标签筛选
  @override
  Future<List<Item>> getItemsByTag(String tag) async {
    final dataList = await _dao.getItemsByTag(tag);
    return dataList.map(_toDomain).toList();
  }

  @override
  Future<List<String>> getAllTags() => _dao.getAllTags();

  @override
  Future<void> addItem(Item item) async {
    await _dao.insertItem(_toData(item));
  }

  @override
  Future<void> updateItem(Item item) async {
    await _dao.updateItem(_toData(item));
  }

  @override
  Future<void> deleteItem(String id) async {
    await _dao.deleteItem(id);
  }
}

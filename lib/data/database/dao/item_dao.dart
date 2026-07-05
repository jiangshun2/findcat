import 'package:drift/drift.dart';

import '../tables.dart';
import '../database.dart';

part 'item_dao.g.dart';

/// 物品数据访问对象
/// 提供所有 CRUD 操作和搜索功能
@DriftAccessor(tables: [Items])
class ItemDao extends DatabaseAccessor<AppDatabase> with _$ItemDaoMixin {
  ItemDao(super.db);

  /// 获取所有物品，按更新时间倒序
  Future<List<ItemData>> getAllItems() {
    return (select(items)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .get();
  }

  /// 按 ID 获取单个物品
  Future<ItemData?> getItemById(String id) {
    return (select(items)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// 全文搜索（使用 FTS5）
  /// 搜索范围：名称、位置、备注、标签
  Future<List<ItemData>> searchItems(String query) {
    final searchQuery = '"$query"';
    return customSelect(
      '''
      SELECT items.* FROM items
      INNER JOIN items_fts ON items.rowid = items_fts.rowid
      WHERE items_fts MATCH ?
      ORDER BY rank
      ''',
      variables: [Variable.withString(searchQuery)],
      readsFrom: {items},
    ).map((row) => ItemData(
      id: row.read<String>('id'),
      name: row.read<String>('name'),
      location: row.read<String>('location'),
      imagePath: row.readNullable<String>('imagePath'),
      note: row.readNullable<String>('note'),
      tags: row.readNullable<String>('tags'),
      createdAt: row.read<DateTime>('createdAt'),
      updatedAt: row.read<DateTime>('updatedAt'),
    )).get();
  }

  /// 模糊搜索（作为 FTS5 降级方案）
  Future<List<ItemData>> searchItemsLike(String query) {
    final pattern = '%$query%';
    return (select(items)
      ..where((t) =>
          t.name.like(pattern) |
          t.location.like(pattern) |
          t.note.like(pattern) |
          t.tags.like(pattern))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .get();
  }

  /// 按标签筛选
  Future<List<ItemData>> getItemsByTag(String tag) {
    final pattern = '%$tag%';
    return (select(items)
      ..where((t) => t.tags.like(pattern))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .get();
  }

  /// 获取所有不重复的标签
  Future<List<String>> getAllTags() async {
    final allItems = await getAllItems();
    final tagSet = <String>{};
    for (final item in allItems) {
      if (item.tags != null && item.tags!.isNotEmpty) {
        tagSet.addAll(item.tags!.split(',').map((t) => t.trim()));
      }
    }
    return tagSet.toList()..sort();
  }

  /// 插入物品
  Future<int> insertItem(Insertable<ItemData> item) {
    return into(items).insert(item);
  }

  /// 更新物品
  Future<bool> updateItem(Insertable<ItemData> item) {
    return update(items).replace(item);
  }

  /// 删除物品
  Future<int> deleteItem(String id) {
    return (delete(items)..where((t) => t.id.equals(id))).go();
  }

  /// 监听物品列表变化（实时流）
  Stream<List<ItemData>> watchAllItems() {
    return (select(items)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();
  }
}

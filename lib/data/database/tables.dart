import 'package:drift/drift.dart';

/// 物品数据表定义 - Drift ORM
@DataClassName('ItemData')
class Items extends Table {
  // 主键 UUID
  TextColumn get id => text()();
  
  // 物品名称
  TextColumn get name => text()();
  
  // 存放位置
  TextColumn get location => text()();
  
  // 照片路径（本地文件路径）
  TextColumn get imagePath => text().nullable()();
  
  // 备注
  TextColumn get note => text().nullable()();
  
  // 标签（逗号分隔）
  TextColumn get tags => text().nullable()();
  
  // 创建时间
  DateTimeColumn get createdAt => dateTime()();
  
  // 更新时间
  DateTimeColumn get updatedAt => dateTime()();
  
  @override
  Set<Column> get primaryKey => {id};
  
  @override
  String? get tableName => 'items';
}

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';
import 'dao/item_dao.dart';

part 'database.g.dart';

/// 应用数据库 - 使用 Drift (SQLite ORM)
/// 支持 FTS5 全文搜索
@DriftDatabase(tables: [Items], daos: [ItemDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openDatabase());

  @override
  int get schemaVersion => 1;

  /// 创建数据库文件在应用文档目录
  static QueryExecutor _openDatabase() {
    return driftDatabase(name: 'findit');
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();

        // 创建 FTS5 全文索引（加速名称和位置搜索）
        await customStatement('''
          CREATE VIRTUAL TABLE IF NOT EXISTS items_fts USING fts5(
            name, location, note, tags,
            content='items',
            content_rowid='rowid'
          )
        ''');

        // 触发器：插入时同步 FTS 索引
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS items_ai AFTER INSERT ON items BEGIN
            INSERT INTO items_fts(rowid, name, location, note, tags)
            VALUES (new.rowid, new.name, new.location, new.note, new.tags);
          END
        ''');

        // 触发器：更新时同步 FTS 索引
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS items_ad AFTER DELETE ON items BEGIN
            INSERT INTO items_fts(items_fts, rowid, name, location, note, tags)
            VALUES ('delete', old.rowid, old.name, old.location, old.note, old.tags);
          END
        ''');

        // 触发器：删除时同步 FTS 索引
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS items_au AFTER UPDATE ON items BEGIN
            INSERT INTO items_fts(items_fts, rowid, name, location, note, tags)
            VALUES ('delete', old.rowid, old.name, old.location, old.note, old.tags);
            INSERT INTO items_fts(rowid, name, location, note, tags)
            VALUES (new.rowid, new.name, new.location, new.note, new.tags);
          END
        ''');
      },
    );
  }
}

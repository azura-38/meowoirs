import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/cats_table.dart';
import 'tables/collages_table.dart';
import 'tables/memories_table.dart';
import 'daos/cat_dao.dart';
import 'daos/collage_dao.dart';
import 'daos/memory_dao.dart';

part 'meowoirs_database.g.dart';

@DriftDatabase(
  tables: [CatsTable, MemoriesTable, CollagesTable],
  daos: [CatDao, MemoryDao, CollageDao],
)
class MeowoirsDatabase extends _$MeowoirsDatabase {
  MeowoirsDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  static const int currentSchemaVersion = 4;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          final hasCollages = await _tableExists('collages');
          if (!hasCollages) {
            await m.createTable(collagesTable);
          }
        }
        if (from < 3) {
          final hasEditorState = await _columnExists(
            'collages',
            'editor_state_json',
          );
          if (!hasEditorState) {
            await m.addColumn(collagesTable, collagesTable.editorStateJson);
          }
        }
        if (from < 4) {
          if (!await _columnExists('collages', 'title')) {
            await m.addColumn(collagesTable, collagesTable.title);
          }
          if (!await _columnExists('collages', 'thumbnail_file_path')) {
            await m.addColumn(collagesTable, collagesTable.thumbnailFilePath);
          }
          if (!await _columnExists('collages', 'watermark_corner')) {
            await m.addColumn(collagesTable, collagesTable.watermarkCorner);
          }
          if (!await _columnExists('collages', 'export_metadata_json')) {
            await m.addColumn(collagesTable, collagesTable.exportMetadataJson);
          }
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA busy_timeout = 5000');
        try {
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
        } catch (_) {
          // Some in-memory or virtual SQLite handles ignore WAL mode safely.
        }
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_memories_cat_id ON memories (cat_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_memories_created_at ON memories (created_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_memories_cat_created_at ON memories (cat_id, created_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_cats_created_at ON cats (created_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_collages_updated_at ON collages (updated_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_collages_cat_id ON collages (cat_id)',
        );
      },
    );
  }

  Future<bool> _tableExists(String tableName) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(tableName)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<bool> _columnExists(String tableName, String columnName) async {
    final rows = await customSelect('PRAGMA table_info($tableName)').get();
    for (final row in rows) {
      if (row.data['name'] == columnName) {
        return true;
      }
    }
    return false;
  }

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'meowoirs_database.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}

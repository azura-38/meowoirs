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

  static const int currentSchemaVersion = 2;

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
          await m.createTable(collagesTable);
        }
      },
      beforeOpen: (details) async {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_memories_cat_id ON memories (cat_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_memories_created_at ON memories (created_at DESC)',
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

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'meowoirs_database.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}

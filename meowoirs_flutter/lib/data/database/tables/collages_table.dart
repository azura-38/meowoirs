import 'package:drift/drift.dart';

/// Saved Memory Collage projects table in local SQLite.
@DataClassName('CollageEntry')
class CollagesTable extends Table {
  @override
  String get tableName => 'collages';

  TextColumn get id => text()();
  TextColumn get templateId => text()();
  TextColumn get sourcePhotoUrisJson => text()();
  BoolColumn get includeTextOverlay =>
      boolean().withDefault(const Constant(false))();
  TextColumn get presetQuote => text().withDefault(const Constant('none'))();
  TextColumn get customCaption => text().withDefault(const Constant(''))();
  TextColumn get catId => text().nullable()();
  TextColumn get catName => text().nullable()();
  TextColumn get memoryDateIso => text().nullable()();
  BoolColumn get includeAppBranding =>
      boolean().withDefault(const Constant(false))();
  TextColumn get exportedFilePath => text().nullable()();
  TextColumn get editorStateJson => text().nullable()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get thumbnailFilePath => text().nullable()();
  TextColumn get watermarkCorner => text().nullable()();
  TextColumn get exportMetadataJson => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

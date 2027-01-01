import 'package:drift/drift.dart';

import '../../models/collage_project.dart';
import '../../models/collage_template.dart';
import '../meowoirs_database.dart';
import '../tables/collages_table.dart';

part 'collage_dao.g.dart';

@DriftAccessor(tables: [CollagesTable])
class CollageDao extends DatabaseAccessor<MeowoirsDatabase>
    with _$CollageDaoMixin {
  CollageDao(super.db);

  CollageProject _toDomain(CollageEntry entry) {
    final sourceData = CollageProject.decodeSourcePhotoData(
      entry.sourcePhotoUrisJson,
    );
    return CollageProject(
      id: entry.id,
      templateId: CollageTemplateId.fromStorageKey(entry.templateId),
      sourcePhotoUris: sourceData.photoUris,
      sourceMemoryIds: sourceData.sourceMemoryIds,
      includeTextOverlay: entry.includeTextOverlay,
      presetQuote: CollagePresetQuote.fromStorageKey(entry.presetQuote),
      customCaption: entry.customCaption,
      catId: entry.catId,
      catName: entry.catName,
      memoryDateIso: entry.memoryDateIso,
      includeAppBranding: entry.includeAppBranding,
      exportedFilePath: entry.exportedFilePath,
      editorStateJson: entry.editorStateJson,
      title: entry.title,
      thumbnailFilePath: entry.thumbnailFilePath,
      watermarkCorner: entry.watermarkCorner,
      exportMetadataJson: entry.exportMetadataJson,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    );
  }

  CollagesTableCompanion _toCompanion(CollageProject project) {
    return CollagesTableCompanion(
      id: Value(project.id),
      templateId: Value(project.templateId.storageKey),
      sourcePhotoUrisJson: Value(
        CollageProject.encodeSourcePhotoUris(
          project.sourcePhotoUris,
          sourceMemoryIds: project.sourceMemoryIds,
        ),
      ),
      includeTextOverlay: Value(project.includeTextOverlay),
      presetQuote: Value(project.presetQuote.storageKey),
      customCaption: Value(project.customCaption),
      catId: Value(project.catId),
      catName: Value(project.catName),
      memoryDateIso: Value(project.memoryDateIso),
      includeAppBranding: Value(project.includeAppBranding),
      exportedFilePath: Value(project.exportedFilePath),
      editorStateJson: Value(project.editorStateJson),
      title: Value(project.title),
      thumbnailFilePath: Value(project.thumbnailFilePath),
      watermarkCorner: Value(project.watermarkCorner),
      exportMetadataJson: Value(project.exportMetadataJson),
      createdAt: Value(project.createdAt),
      updatedAt: Value(project.updatedAt),
    );
  }

  /// Reactive stream of all saved collages ordered by updatedAt DESC, createdAt DESC.
  Stream<List<CollageProject>> watchAllCollages() {
    final query = select(collagesTable)
      ..orderBy([
        (t) => OrderingTerm.desc(t.updatedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  /// One-shot list of all saved collages ordered by updatedAt DESC, createdAt DESC.
  Future<List<CollageProject>> getAllCollages() async {
    final query = select(collagesTable)
      ..orderBy([
        (t) => OrderingTerm.desc(t.updatedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  /// Reactive stream of a single collage by [collageId].
  Stream<CollageProject?> watchCollageById(String collageId) {
    final query = select(collagesTable)
      ..where((t) => t.id.equals(collageId))
      ..limit(1);
    return query.watchSingleOrNull().map(
      (entry) => entry != null ? _toDomain(entry) : null,
    );
  }

  /// One-shot lookup of a single collage by [collageId].
  Future<CollageProject?> getCollageById(String collageId) async {
    final query = select(collagesTable)
      ..where((t) => t.id.equals(collageId))
      ..limit(1);
    final entry = await query.getSingleOrNull();
    return entry != null ? _toDomain(entry) : null;
  }

  /// Total count of saved collages.
  Stream<int> watchCollageCount() {
    final countExp = collagesTable.id.count();
    final query = selectOnly(collagesTable)..addColumns([countExp]);
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  /// Inserts a new collage row.
  Future<void> insertCollage(CollageProject project) {
    return into(collagesTable).insert(_toCompanion(project));
  }

  /// Inserts or replaces an existing collage row.
  Future<void> upsertCollage(CollageProject project) {
    return into(collagesTable).insertOnConflictUpdate(_toCompanion(project));
  }

  /// Updates an existing collage row by primary key.
  Future<bool> updateCollage(CollageProject project) {
    return update(collagesTable).replace(_toCompanion(project));
  }

  /// Deletes a single collage row by [collageId].
  Future<int> deleteCollageById(String collageId) {
    return (delete(collagesTable)..where((t) => t.id.equals(collageId))).go();
  }

  /// Deletes all saved collage rows.
  Future<int> deleteAllCollages() {
    return delete(collagesTable).go();
  }

  /// Keeps denormalized cat names synchronized when a linked cat is renamed.
  Future<int> updateCatNameForCollages(String catId, String newCatName) {
    return (update(collagesTable)..where((t) => t.catId.equals(catId))).write(
      CollagesTableCompanion(catName: Value(newCatName)),
    );
  }

  /// Clears dangling cat references when a cat profile is deleted without
  /// removing the user's saved collage.
  Future<int> clearCatReference(String catId) {
    return (update(collagesTable)..where((t) => t.catId.equals(catId))).write(
      const CollagesTableCompanion(catId: Value(null), catName: Value(null)),
    );
  }

  /// Returns all non-empty source photo URIs referenced across all saved
  /// collages, including both `source_photo_uris_json` AND `editor_state_json`
  /// (photo layers + background image layers).
  Future<List<String>> getAllSourcePhotoUris() async {
    final query = selectOnly(collagesTable)
      ..addColumns([
        collagesTable.sourcePhotoUrisJson,
        collagesTable.editorStateJson,
      ]);
    final rows = await query.get();
    final uris = <String>[];
    for (final row in rows) {
      final rawSources = row.read(collagesTable.sourcePhotoUrisJson);
      if (rawSources != null && rawSources.trim().isNotEmpty) {
        uris.addAll(CollageProject.decodeSourcePhotoUris(rawSources));
      }
      final rawEditorJson = row.read(collagesTable.editorStateJson);
      if (rawEditorJson != null && rawEditorJson.trim().isNotEmpty) {
        uris.addAll(CollageProject.extractEditorStatePhotoUris(rawEditorJson));
      }
    }
    return uris;
  }

  /// Returns all non-empty exported PNG and thumbnail paths stored in `collages`.
  Future<List<String>> getAllExportedFilePaths() async {
    final query = selectOnly(collagesTable)
      ..addColumns([
        collagesTable.exportedFilePath,
        collagesTable.thumbnailFilePath,
      ]);
    final rows = await query.get();
    final paths = <String>[];
    for (final row in rows) {
      final exported = row.read(collagesTable.exportedFilePath);
      if (exported != null && exported.trim().isNotEmpty) {
        paths.add(exported);
      }
      final thumb = row.read(collagesTable.thumbnailFilePath);
      if (thumb != null && thumb.trim().isNotEmpty) {
        paths.add(thumb);
      }
    }
    return paths;
  }
}

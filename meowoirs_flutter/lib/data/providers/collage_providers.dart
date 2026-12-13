import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/early_access/early_access_providers.dart';
import '../../services/collage/collage_export_service.dart';
import '../../services/collage/collage_gallery_service.dart';
import '../../services/collage/collage_share_service.dart';
import '../models/collage_project.dart';
import '../models/memory_photo_source.dart';
import '../repositories/collage_repository.dart';
import 'database_provider.dart';

/// Singleton-per-container [CollageRepository] backed by Drift DAOs.
final collageRepositoryProvider = Provider<CollageRepository>((ref) {
  final collageDao = ref.watch(collageDaoProvider);
  final memoryDao = ref.watch(memoryDaoProvider);
  final catDao = ref.watch(catDaoProvider);
  return CollageRepository(
    collageDao: collageDao,
    memoryDao: memoryDao,
    catDao: catDao,
  );
});

/// Real PNG render, validation & atomic export service provider.
final collageExportServiceProvider = Provider<CollageExportService>((ref) {
  final repo = ref.watch(collageRepositoryProvider);
  return CollageExportService(collageRepository: repo);
});

/// Overridable platform share client provider (native Android/iOS MethodChannel).
final collageShareClientProvider = Provider<CollageSharePlatformClient>((ref) {
  return const MethodChannelSharePlatformClient();
});

/// System share sheet service provider.
final collageShareServiceProvider = Provider<CollageShareService>((ref) {
  final client = ref.watch(collageShareClientProvider);
  return CollageShareService(client: client);
});

/// Overridable platform gallery save client provider (`gal`).
final collageGalleryClientProvider = Provider<CollageGalleryPlatformClient>((
  ref,
) {
  return const GalGalleryPlatformClient();
});

/// Scoped-storage / iOS add-only gallery export service provider.
final collageGalleryServiceProvider = Provider<CollageGalleryService>((ref) {
  final client = ref.watch(collageGalleryClientProvider);
  return CollageGalleryService(client: client);
});

/// Reactive stream of all saved Memory Collage projects.
final savedCollagesStreamProvider = StreamProvider<List<CollageProject>>((ref) {
  final repo = ref.watch(collageRepositoryProvider);
  return repo.watchSavedCollages();
});

/// Reactive list of existing MEOWOIRS memory photos available for collage picking.
final selectableMemoryPhotosProvider =
    StreamProvider.family<List<MemoryPhotoSource>, String?>((ref, catId) {
      final repo = ref.watch(collageRepositoryProvider);
      return repo.watchSelectableMemoryPhotos(catId: catId);
    });

/// Archive snapshot combining persisted collages with the Phase 3.1.1
/// early-access entitlement decision (preserving saved collages read-only if
/// Premium expires).
final collageArchiveSnapshotProvider = Provider<CollageArchiveSnapshot>((ref) {
  final repo = ref.watch(collageRepositoryProvider);
  final projects =
      ref.watch(savedCollagesStreamProvider).valueOrNull ??
      const <CollageProject>[];
  final evaluation = ref.watch(collageAccessEvaluationProvider);
  return repo.buildArchiveSnapshot(projects: projects, evaluation: evaluation);
});

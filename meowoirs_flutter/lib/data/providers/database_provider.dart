import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../domain/story/story_metrics.dart';
import '../../domain/story/story_metrics_calculator.dart';
import '../../features/legal/kvkk_visibility_policy.dart';
import '../database/daos/cat_dao.dart';
import '../database/daos/collage_dao.dart';
import '../database/daos/memory_dao.dart';
import '../database/meowoirs_database.dart';
import '../models/cat.dart';
import '../models/legal_consent_record.dart';
import '../models/memory.dart';
import '../models/theme_mode.dart';
import '../models/user_profile.dart';
import '../repositories/meowoirs_repository.dart';
import '../repositories/preferences_repository.dart';

export '../models/legal_consent_record.dart';
export '../models/theme_mode.dart';

/// Database instance provider.
final databaseProvider = Provider<MeowoirsDatabase>((ref) {
  throw UnimplementedError(
    'databaseProvider must be overridden in ProviderScope',
  );
});

/// Preferences repository provider.
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  throw UnimplementedError(
    'preferencesRepositoryProvider must be overridden in ProviderScope',
  );
});

/// Cat DAO provider.
final catDaoProvider = Provider<CatDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.catDao;
});

/// Memory DAO provider.
final memoryDaoProvider = Provider<MemoryDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.memoryDao;
});

/// Collage DAO provider.
final collageDaoProvider = Provider<CollageDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.collageDao;
});

/// Primary repository provider.
final repositoryProvider = Provider<MeowoirsRepository>((ref) {
  throw UnimplementedError(
    'repositoryProvider must be overridden in ProviderScope',
  );
});

// ─── Stream Providers ─────────────────────────────────────────

/// Local Drift / SharedPreferences streams expose explicit Retry controls in UI,
/// so disable Riverpod 3 automatic exponential-backoff retries on stream errors.
Duration? _noStreamRetry(int retryCount, Object error) => null;

/// Stream of all cats.
final catsStreamProvider = StreamProvider<List<Cat>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo.getCats();
}, retry: _noStreamRetry);

/// Stream of recent memories (default 10).
final recentMemoriesStreamProvider = StreamProvider<List<Memory>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo.getRecentMemories();
}, retry: _noStreamRetry);

/// Stream of all memories.
final allMemoriesStreamProvider = StreamProvider<List<Memory>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo.getAllMemories();
}, retry: _noStreamRetry);

/// Stream of memories for a specific cat.
final catMemoriesStreamProvider = StreamProvider.family<List<Memory>, String>((
  ref,
  catId,
) {
  final repo = ref.watch(repositoryProvider);
  return repo.getMemoriesForCat(catId);
}, retry: _noStreamRetry);

/// Stream of single cat by ID.
final catByIdStreamProvider = StreamProvider.family<Cat?, String>((ref, catId) {
  final repo = ref.watch(repositoryProvider);
  return repo.getCatById(catId);
}, retry: _noStreamRetry);

/// Stream of single memory by ID.
final memoryByIdStreamProvider = StreamProvider.family<Memory?, String>((
  ref,
  memoryId,
) {
  final repo = ref.watch(repositoryProvider);
  return repo.getMemoryById(memoryId);
}, retry: _noStreamRetry);

/// Stream of memory count for a specific cat.
final memoryCountForCatProvider = StreamProvider.family<int, String>((
  ref,
  catId,
) {
  final repo = ref.watch(repositoryProvider);
  return repo.getMemoryCountForCat(catId);
});

/// Derived provider for total count of cats.
final catCountProvider = Provider<int>((ref) {
  final cats = ref.watch(catsStreamProvider).value ?? [];
  return cats.length;
});

/// Derived provider for total count of memories.
final totalMemoryCountProvider = Provider<int>((ref) {
  final memories = ref.watch(allMemoriesStreamProvider).value ?? [];
  return memories.length;
});

/// Stream of user profile preference.
final userProfileStreamProvider = StreamProvider<UserProfile>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.getUserProfile();
  yield* prefs.userProfileStream;
});

/// Stream of current theme mode.
final themeModeStreamProvider = StreamProvider<AppThemeMode>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.getThemeMode();
  yield* prefs.themeModeStream;
});

/// Stream of selected language code preference.
final languageCodeStreamProvider = StreamProvider<String>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.getLanguageCode();
  yield* prefs.languageCodeStream;
});

/// Stream of onboarding completion status.
final onboardingCompletedStreamProvider = StreamProvider<bool>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.isOnboardingCompleted();
  yield* prefs.onboardingCompletedStream;
});

/// Active required legal version. Can be overridden in tests to verify re-consent prompts.
final requiredLegalVersionProvider = Provider<String>((ref) {
  return AppConfig.currentLegalVersion;
});

/// Controls UI visibility of the dedicated Turkish KVKK disclosure entry
/// point based on non-IP device/distribution signals (does not determine
/// statutory legal applicability under Law No. 6698).
final kvkkNoticeVisibleProvider = Provider<bool>((ref) {
  final appLang = ref.watch(languageCodeStreamProvider).value;
  final deviceLocales = WidgetsBinding.instance.platformDispatcher.locales;
  final tzName = DateTime.now().timeZoneName;
  return KvkkVisibilityPolicy.shouldShowKvkkNotice(
    deviceLocales: deviceLocales,
    appLanguageCode: appLang,
    timeZoneName: tzName,
  );
});

/// Stream of accepted legal version.
final acceptedLegalVersionStreamProvider = StreamProvider<String>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.getAcceptedLegalVersion();
  yield* prefs.acceptedLegalVersionStream;
});

/// Stream of structured versioned legal consent record.
final legalConsentRecordStreamProvider = StreamProvider<LegalConsentRecord>((
  ref,
) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.getLegalConsentRecord();
  yield* prefs.legalConsentRecordStream;
});

/// Stream of optional diagnostics / crash reporting consent (defaults to false).
final diagnosticsConsentStreamProvider = StreamProvider<bool>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.isDiagnosticsConsentEnabled();
  yield* prefs.diagnosticsConsentEnabledStream;
});

/// Stream of Premium `Branding on Collage` preference (defaults to false = Hide).
final collageBrandingEnabledStreamProvider = StreamProvider<bool>((ref) async* {
  final prefs = ref.watch(preferencesRepositoryProvider);
  yield prefs.isCollageBrandingEnabled();
  yield* prefs.collageBrandingEnabledStream;
});

/// Resolves the favorite Cat domain model based on favoriteCatId in profile.
final favoriteCatProvider = Provider<Cat?>((ref) {
  final profile = ref.watch(userProfileStreamProvider).value;
  final favId = profile?.favoriteCatId;
  if (favId == null || favId.isEmpty) return null;
  final cats = ref.watch(catsStreamProvider).value ?? [];
  return cats.firstWhereOrNull((c) => c.id == favId);
});

/// Centralized story metrics provider for MyStory and Profile.
final storyMetricsProvider = Provider<StoryMetrics>((ref) {
  final cats = ref.watch(catsStreamProvider).value ?? [];
  final memories = ref.watch(allMemoriesStreamProvider).value ?? [];
  return StoryMetricsCalculator.calculate(cats, memories);
});

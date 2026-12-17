import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/legal_consent_record.dart';
import '../models/theme_mode.dart';
import '../models/user_profile.dart';
import '../../features/memories/models/memories_view_mode.dart';

/// SharedPreferences-backed repository for user settings and preferences.
/// Exact parity with UserPreferencesRepository.kt.
class PreferencesRepository {
  PreferencesRepository(this._prefs) {
    _initStreams();
  }

  final SharedPreferences _prefs;

  static const String _keyNickname = 'nickname';
  static const String _keyAvatarId = 'avatar_id';
  static const String _keyFavoriteCatId = 'favorite_cat_id';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguageCode = 'language_code';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyAcceptedLegalVersion = 'accepted_legal_version';
  static const String _keyAcceptedPrivacyPolicyVersion =
      'accepted_privacy_policy_version';
  static const String _keyAcceptedTermsVersion = 'accepted_terms_version';
  static const String _keyAcceptedLegalAt = 'accepted_legal_at';
  static const String _keyLegalConsentHistory = 'legal_consent_history';
  static const String _keyMemoriesViewMode = 'memories_view_mode';
  static const String keyDiagnosticsConsentEnabled =
      'diagnostics_consent_enabled';
  static const String keyCollageBrandingEnabled = 'collage_branding_enabled';

  final _userProfileController = StreamController<UserProfile>.broadcast();
  final _themeModeController = StreamController<AppThemeMode>.broadcast();
  final _languageCodeController = StreamController<String>.broadcast();
  final _onboardingCompletedController = StreamController<bool>.broadcast();
  final _acceptedLegalVersionController = StreamController<String>.broadcast();
  final _legalConsentController =
      StreamController<LegalConsentRecord>.broadcast();
  final _memoriesViewModeController =
      StreamController<MemoriesViewMode>.broadcast();
  final _diagnosticsConsentController = StreamController<bool>.broadcast();
  final _collageBrandingController = StreamController<bool>.broadcast();

  void _initStreams() {
    _userProfileController.add(getUserProfile());
    _themeModeController.add(getThemeMode());
    _languageCodeController.add(getLanguageCode());
    _onboardingCompletedController.add(isOnboardingCompleted());
    _acceptedLegalVersionController.add(getAcceptedLegalVersion());
    _legalConsentController.add(getLegalConsentRecord());
    _memoriesViewModeController.add(getMemoriesViewMode());
    _diagnosticsConsentController.add(isDiagnosticsConsentEnabled());
    _collageBrandingController.add(isCollageBrandingEnabled());
  }

  // ─── Getters ────────────────────────────────────────────────

  UserProfile getUserProfile() {
    return UserProfile(
      nickname: _prefs.getString(_keyNickname) ?? '',
      avatarId: _prefs.getString(_keyAvatarId) ?? 'avatar_warm_cat',
      favoriteCatId: _prefs.getString(_keyFavoriteCatId) ?? '',
    );
  }

  AppThemeMode getThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    return AppThemeMode.fromString(raw);
  }

  String getLanguageCode() {
    return _prefs.getString(_keyLanguageCode) ?? '';
  }

  bool isOnboardingCompleted() {
    return _prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  bool get isOnboardingCompletedValue => isOnboardingCompleted();

  String getAcceptedLegalVersion() {
    return _prefs.getString(_keyAcceptedLegalVersion) ?? '';
  }

  String getAcceptedPrivacyPolicyVersion() {
    return _prefs.getString(_keyAcceptedPrivacyPolicyVersion) ?? '';
  }

  String getAcceptedTermsVersion() {
    return _prefs.getString(_keyAcceptedTermsVersion) ?? '';
  }

  String getAcceptedLegalAt() {
    return _prefs.getString(_keyAcceptedLegalAt) ?? '';
  }

  /// Returns locally recorded prior accepted legal consent entries (`version|utcTimestamp`).
  List<String> getLegalConsentHistory() {
    return List<String>.unmodifiable(
      _prefs.getStringList(_keyLegalConsentHistory) ?? const <String>[],
    );
  }

  LegalConsentRecord getLegalConsentRecord() {
    return LegalConsentRecord(
      legalConsentVersion: getAcceptedLegalVersion(),
      acceptedPrivacyPolicyVersion: getAcceptedPrivacyPolicyVersion(),
      acceptedTermsVersion: getAcceptedTermsVersion(),
      acceptedAt: getAcceptedLegalAt(),
    );
  }

  bool hasAcceptedRequiredLegalVersion(String requiredVersion) {
    return getLegalConsentRecord().isSatisfiedFor(requiredVersion);
  }

  MemoriesViewMode getMemoriesViewMode() {
    final raw = _prefs.getString(_keyMemoriesViewMode);
    return MemoriesViewMode.fromString(raw);
  }

  /// Whether the user has opted into optional technical diagnostics/crash
  /// reporting. Strictly defaults to `false` for fresh and upgraded users.
  bool isDiagnosticsConsentEnabled() {
    return _prefs.getBool(keyDiagnosticsConsentEnabled) ?? false;
  }

  bool get diagnosticsConsentEnabled => isDiagnosticsConsentEnabled();

  /// Premium user preference for `Branding on Collage`. Defaults to `false`
  /// (`Hide branding`). Preserved across subscription expiration so restoring
  /// Premium restores the user's prior choice.
  bool isCollageBrandingEnabled() {
    return _prefs.getBool(keyCollageBrandingEnabled) ?? false;
  }

  bool get collageBrandingEnabled => isCollageBrandingEnabled();

  UserProfile get userProfile => getUserProfile();
  AppThemeMode get themeMode => getThemeMode();
  String get languageCode => getLanguageCode();
  String get acceptedLegalVersion => getAcceptedLegalVersion();
  LegalConsentRecord get legalConsentRecord => getLegalConsentRecord();
  MemoriesViewMode get memoriesViewMode => getMemoriesViewMode();

  Future<void> setThemeMode(AppThemeMode mode) => updateThemeMode(mode);
  Future<void> setLanguageCode(String code) => updateLanguageCode(code);
  Future<void> setMemoriesViewMode(MemoriesViewMode mode) =>
      updateMemoriesViewMode(mode);
  Future<void> setUserProfile(UserProfile profile) async {
    await updateNickname(profile.nickname);
    await updateAvatarId(profile.avatarId);
    await updateFavoriteCatId(profile.favoriteCatId);
  }

  // ─── Streams ────────────────────────────────────────────────

  Stream<UserProfile> get userProfileStream => _userProfileController.stream;
  Stream<AppThemeMode> get themeModeStream => _themeModeController.stream;
  Stream<String> get languageCodeStream => _languageCodeController.stream;
  Stream<bool> get onboardingCompletedStream =>
      _onboardingCompletedController.stream;
  Stream<String> get acceptedLegalVersionStream =>
      _acceptedLegalVersionController.stream;
  Stream<LegalConsentRecord> get legalConsentRecordStream =>
      _legalConsentController.stream;
  Stream<MemoriesViewMode> get memoriesViewModeStream =>
      _memoriesViewModeController.stream;
  Stream<bool> get diagnosticsConsentEnabledStream =>
      _diagnosticsConsentController.stream;
  Stream<bool> get collageBrandingEnabledStream =>
      _collageBrandingController.stream;

  // ─── Mutations ──────────────────────────────────────────────

  Future<void> updateNickname(String nickname) async {
    final trimmed = nickname.trim();
    final clean = trimmed.length > 30 ? trimmed.substring(0, 30) : trimmed;
    await _prefs.setString(_keyNickname, clean);
    _userProfileController.add(getUserProfile());
  }

  Future<void> clearNickname() => updateNickname('');

  Future<void> updateAvatarId(String avatarId) async {
    await _prefs.setString(_keyAvatarId, avatarId);
    _userProfileController.add(getUserProfile());
  }

  Future<void> updateFavoriteCatId(String catId) async {
    await _prefs.setString(_keyFavoriteCatId, catId);
    _userProfileController.add(getUserProfile());
  }

  Future<void> clearFavoriteCat() => updateFavoriteCatId('');

  Future<void> clearFavoriteCatIfMatches(String catId) async {
    if (getUserProfile().favoriteCatId == catId) {
      await _prefs.setString(_keyFavoriteCatId, '');
      _userProfileController.add(getUserProfile());
    }
  }

  Future<void> updateThemeMode(AppThemeMode mode) async {
    await _prefs.setString(_keyThemeMode, mode.toStorageString());
    _themeModeController.add(mode);
  }

  Future<void> updateLanguageCode(String code) async {
    await _prefs.setString(_keyLanguageCode, code);
    _languageCodeController.add(code);
  }

  Future<void> updateMemoriesViewMode(MemoriesViewMode mode) async {
    await _prefs.setString(_keyMemoriesViewMode, mode.toStorageString());
    _memoriesViewModeController.add(mode);
  }

  /// Persists the optional diagnostics / crash reporting preference
  /// independently from mandatory legal document acceptance. Defaults to false.
  Future<void> setDiagnosticsConsentEnabled(bool enabled) async {
    final ok = await _prefs.setBool(keyDiagnosticsConsentEnabled, enabled);
    if (!ok || isDiagnosticsConsentEnabled() != enabled) {
      throw StateError('Failed to persist diagnostics consent preference.');
    }
    _diagnosticsConsentController.add(enabled);
  }

  /// Persists the Premium `Branding on Collage` preference (`false` = Hide
  /// branding, `true` = Show branding).
  Future<void> setCollageBrandingEnabled(bool enabled) async {
    final ok = await _prefs.setBool(keyCollageBrandingEnabled, enabled);
    if (!ok || isCollageBrandingEnabled() != enabled) {
      throw StateError('Failed to persist collage branding preference.');
    }
    _collageBrandingController.add(enabled);
  }

  /// Persists explicit versioned legal consent for Privacy Policy and Terms of Service.
  Future<void> acceptLegalConsent({
    required String version,
    DateTime? acceptedAt,
  }) async {
    final previousVersion = getAcceptedLegalVersion();
    final existingAt = getAcceptedLegalAt();
    if (previousVersion.isNotEmpty && previousVersion != version) {
      final priorEntry = existingAt.isNotEmpty
          ? '$previousVersion|$existingAt'
          : previousVersion;
      final history = List<String>.from(
        _prefs.getStringList(_keyLegalConsentHistory) ?? const <String>[],
      );
      if (!history.contains(priorEntry)) {
        history.add(priorEntry);
        await _prefs.setStringList(_keyLegalConsentHistory, history);
      }
    }
    final timestamp = acceptedAt != null
        ? acceptedAt.toUtc().toIso8601String()
        : (hasAcceptedRequiredLegalVersion(version) && existingAt.isNotEmpty
              ? existingAt
              : DateTime.now().toUtc().toIso8601String());
    final ok1 = await _prefs.setString(_keyAcceptedLegalVersion, version);
    final ok2 = await _prefs.setString(
      _keyAcceptedPrivacyPolicyVersion,
      version,
    );
    final ok3 = await _prefs.setString(_keyAcceptedTermsVersion, version);
    final ok4 = await _prefs.setString(_keyAcceptedLegalAt, timestamp);
    if (!ok1 || !ok2 || !ok3 || !ok4) {
      throw StateError('Failed to persist legal consent record.');
    }
    _acceptedLegalVersionController.add(version);
    _legalConsentController.add(getLegalConsentRecord());
  }

  /// Clears stored legal consent metadata.
  Future<void> clearLegalConsent() async {
    await _prefs.setString(_keyAcceptedLegalVersion, '');
    await _prefs.setString(_keyAcceptedPrivacyPolicyVersion, '');
    await _prefs.setString(_keyAcceptedTermsVersion, '');
    await _prefs.setString(_keyAcceptedLegalAt, '');
    _acceptedLegalVersionController.add('');
    _legalConsentController.add(const LegalConsentRecord.empty());
  }

  Future<void> completeOnboarding(String legalVersion) async {
    if (!hasAcceptedRequiredLegalVersion(legalVersion)) {
      await acceptLegalConsent(version: legalVersion);
    }
    if (!hasAcceptedRequiredLegalVersion(legalVersion)) {
      throw StateError('Legal consent persistence verification failed.');
    }
    final ok = await _prefs.setBool(_keyOnboardingCompleted, true);
    if (!ok || !isOnboardingCompleted()) {
      throw StateError('Failed to persist onboarding completion.');
    }
    _onboardingCompletedController.add(true);
  }

  Future<void> resetOnboarding() async {
    await _prefs.setBool(_keyOnboardingCompleted, false);
    await clearLegalConsent();
    _onboardingCompletedController.add(false);
  }

  void dispose() {
    _userProfileController.close();
    _themeModeController.close();
    _languageCodeController.close();
    _onboardingCompletedController.close();
    _acceptedLegalVersionController.close();
    _legalConsentController.close();
    _memoriesViewModeController.close();
    _diagnosticsConsentController.close();
    _collageBrandingController.close();
  }
}

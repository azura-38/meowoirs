import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../services/ads/ad_manager.dart';
import '../../services/crashlytics/crashlytics_service.dart';
import '../../services/purchases/revenuecat_service.dart';
import 'onboarding_state.dart';

class OnboardingNotifier extends StateNotifier<OnboardingUiState> {
  OnboardingNotifier(
    this._preferencesRepository, {
    String requiredLegalVersion = AppConfig.currentLegalVersion,
  }) : _requiredLegalVersion = requiredLegalVersion,
       super(const OnboardingUiState());

  final PreferencesRepository _preferencesRepository;
  final String _requiredLegalVersion;

  void nextStep() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void skipToLegal() {
    state = state.copyWith(currentStep: 4);
  }

  bool previousStep() {
    if (state.currentStep > 1) {
      state = state.copyWith(currentStep: state.currentStep - 1);
      return true;
    }
    return false;
  }

  Future<void> updateLanguage(String languageCode) async {
    await _preferencesRepository.updateLanguageCode(languageCode);
  }

  void setPrivacyAccepted(bool accepted) {
    state = state.copyWith(
      privacyAccepted: accepted,
      combinedLegalAccepted: accepted && state.termsAccepted,
      hasPersistenceError: false,
    );
  }

  void setTermsAccepted(bool accepted) {
    state = state.copyWith(
      termsAccepted: accepted,
      combinedLegalAccepted: state.privacyAccepted && accepted,
      hasPersistenceError: false,
    );
  }

  void setCombinedLegalAccepted(bool accepted) {
    state = state.copyWith(
      combinedLegalAccepted: accepted,
      privacyAccepted: accepted,
      termsAccepted: accepted,
      hasPersistenceError: false,
    );
  }

  void setDiagnosticsConsentEnabled(bool enabled) {
    state = state.copyWith(
      diagnosticsConsentEnabled: enabled,
      hasPersistenceError: false,
      hasDiagnosticsPersistenceError: false,
    );
  }

  Future<bool> completeOnboarding() async {
    if (!state.canStart || state.isSubmitting) return false;
    state = state.copyWith(
      isSubmitting: true,
      hasPersistenceError: false,
      hasDiagnosticsPersistenceError: false,
    );

    try {
      await _preferencesRepository.completeOnboarding(_requiredLegalVersion);
      if (!_preferencesRepository.hasAcceptedRequiredLegalVersion(
            _requiredLegalVersion,
          ) ||
          !_preferencesRepository.isOnboardingCompleted()) {
        throw StateError(
          'Legal or onboarding persistence verification failed.',
        );
      }

      var diagnosticsPersistFailed = false;
      var effectiveDiagnosticsConsent = false;
      try {
        await _preferencesRepository.setDiagnosticsConsentEnabled(
          state.diagnosticsConsentEnabled,
        );
        effectiveDiagnosticsConsent =
            _preferencesRepository.isDiagnosticsConsentEnabled();
      } catch (_) {
        diagnosticsPersistFailed = true;
        effectiveDiagnosticsConsent = false;
      }

      unawaited(
        CrashlyticsService.instance.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: effectiveDiagnosticsConsent,
        ),
      );
      unawaited(
        RevenueCatService.instance.initializeIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        ),
      );
      unawaited(
        AdManager.instance.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        ),
      );

      state = state.copyWith(
        isSubmitting: false,
        isCompleted: true,
        hasPersistenceError: false,
        hasDiagnosticsPersistenceError: diagnosticsPersistFailed,
        diagnosticsConsentEnabled:
            _preferencesRepository.isDiagnosticsConsentEnabled(),
      );
      return true;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        isCompleted: false,
        hasPersistenceError: true,
      );
      return false;
    }
  }

  void reset() {
    state = const OnboardingUiState();
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingUiState>((ref) {
      final prefsRepo = ref.watch(preferencesRepositoryProvider);
      final requiredLegalVersion = ref.watch(requiredLegalVersionProvider);
      final notifier = OnboardingNotifier(
        prefsRepo,
        requiredLegalVersion: requiredLegalVersion,
      );
      final sub = prefsRepo.onboardingCompletedStream.listen((completed) {
        if (!completed) {
          notifier.reset();
        }
      });
      ref.onDispose(sub.cancel);
      return notifier;
    });

class OnboardingUiState {
  const OnboardingUiState({
    this.currentStep = 1,
    this.privacyAccepted = false,
    this.termsAccepted = false,
    this.combinedLegalAccepted = false,
    this.diagnosticsConsentEnabled = false,
    this.isCompleted = false,
    this.isSubmitting = false,
    this.hasPersistenceError = false,
    this.hasDiagnosticsPersistenceError = false,
  });

  final int currentStep;
  final bool privacyAccepted;
  final bool termsAccepted;
  final bool combinedLegalAccepted;
  final bool diagnosticsConsentEnabled;
  final bool isCompleted;
  final bool isSubmitting;
  final bool hasPersistenceError;
  final bool hasDiagnosticsPersistenceError;

  bool get canStart =>
      !isSubmitting &&
      (combinedLegalAccepted || (privacyAccepted && termsAccepted));

  OnboardingUiState copyWith({
    int? currentStep,
    bool? privacyAccepted,
    bool? termsAccepted,
    bool? combinedLegalAccepted,
    bool? diagnosticsConsentEnabled,
    bool? isCompleted,
    bool? isSubmitting,
    bool? hasPersistenceError,
    bool? hasDiagnosticsPersistenceError,
  }) {
    return OnboardingUiState(
      currentStep: currentStep ?? this.currentStep,
      privacyAccepted: privacyAccepted ?? this.privacyAccepted,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      combinedLegalAccepted:
          combinedLegalAccepted ?? this.combinedLegalAccepted,
      diagnosticsConsentEnabled:
          diagnosticsConsentEnabled ?? this.diagnosticsConsentEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasPersistenceError: hasPersistenceError ?? this.hasPersistenceError,
      hasDiagnosticsPersistenceError:
          hasDiagnosticsPersistenceError ?? this.hasDiagnosticsPersistenceError,
    );
  }
}

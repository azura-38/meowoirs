import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/astryx_motion.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/providers/database_provider.dart';
import '../legal/legal_document_viewer.dart';
import 'onboarding_provider.dart';
import 'pages/onboarding_page_1.dart';
import 'pages/onboarding_page_2.dart';
import 'pages/onboarding_page_3.dart';
import 'pages/onboarding_page_4.dart';
import 'widgets/onboarding_header.dart';
import 'widgets/onboarding_pagination.dart';

/// Full 4-page Onboarding experience matching OnboardingScreen.kt.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key, required this.onOnboardingFinished});

  final VoidCallback onOnboardingFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final colors = context.meowoirsColors;
    final l10n = AppLocalizations.of(context);
    final currentLanguage =
        ref.watch(languageCodeStreamProvider).value ??
        ref.watch(preferencesRepositoryProvider).getLanguageCode();
    final showKvkkNotice = ref.watch(kvkkNoticeVisibleProvider);

    // Listen for persistence error & verified completion
    ref.listen(onboardingProvider, (previous, next) {
      if (next.hasPersistenceError &&
          !(previous?.hasPersistenceError ?? false)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('onboarding_legal_persist_error_snackbar'),
              content: Text(l10n.errorGenericOperation),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } else if (next.hasDiagnosticsPersistenceError &&
          !(previous?.hasDiagnosticsPersistenceError ?? false)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('onboarding_diagnostics_persist_error_snackbar'),
              content: Text(
                '${l10n.settingsDiagnosticsSectionTitle}: ${l10n.errorGenericOperation}',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }

      if (next.isCompleted && !(previous?.isCompleted ?? false)) {
        final prefs = ref.read(preferencesRepositoryProvider);
        final reqVer = ref.read(requiredLegalVersionProvider);
        if (prefs.hasAcceptedRequiredLegalVersion(reqVer) &&
            prefs.isOnboardingCompleted()) {
          onOnboardingFinished();
        }
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && uiState.currentStep > 1) {
          notifier.previousStep();
        }
      },
      child: Scaffold(
        backgroundColor: colors.cream,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              OnboardingHeader(
                currentLanguageCode: currentLanguage,
                onSelectLanguage: (code) => notifier.updateLanguage(code),
                onSkip: () => notifier.skipToLegal(),
                showSkip: uiState.currentStep < 4,
              ),

              // Step Content with smooth AnimatedSwitcher (fade + slide + scale)
              Expanded(
                child: AnimatedSwitcher(
                  duration: AstryxMotion.mediumMin,
                  switchInCurve: AstryxMotion.easeEntrance,
                  switchOutCurve: AstryxMotion.easeExit,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        for (final child in previousChildren) child,
                        ?currentChild,
                      ],
                    );
                  },
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: AstryxMotion.easeEntrance,
                    );
                    return FadeTransition(
                      opacity: curved,
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            ).animate(curved),
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.985, end: 1).animate(
                            curved,
                          ),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<int>(uiState.currentStep),
                    child: switch (uiState.currentStep) {
                      1 => OnboardingPage1(
                        onContinue: () => notifier.nextStep(),
                      ),
                      2 => OnboardingPage2(
                        onContinue: () => notifier.nextStep(),
                      ),
                      3 => OnboardingPage3(
                        onContinue: () => notifier.nextStep(),
                      ),
                      4 => OnboardingPage4(
                        uiState: uiState,
                        showKvkkNotice: showKvkkNotice,
                        onPrivacyToggle: (val) =>
                            notifier.setPrivacyAccepted(val),
                        onTermsToggle: (val) => notifier.setTermsAccepted(val),
                        onCombinedLegalToggle: (val) =>
                            notifier.setCombinedLegalAccepted(val),
                        onDiagnosticsToggle: (val) =>
                            notifier.setDiagnosticsConsentEnabled(val),
                        onOpenDocument: (doc) {
                          LegalDocumentViewerDialog.show(context, doc);
                        },
                        onStart: () => notifier.completeOnboarding(),
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                ),
              ),

              // Fixed Pagination at bottom
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: OnboardingPagination(
                  currentStep: uiState.currentStep,
                  totalSteps: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

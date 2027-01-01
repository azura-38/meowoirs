import 'package:flutter/material.dart';
import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../../legal/legal_document.dart';
import '../onboarding_state.dart';
import '../widgets/onboarding_feature_card.dart';
import '../widgets/privacy_lock_illustration.dart';
import '../widgets/onboarding_stagger.dart';

class OnboardingPage4 extends StatelessWidget {
  const OnboardingPage4({
    super.key,
    required this.uiState,
    this.onPrivacyToggle,
    this.onTermsToggle,
    this.onCombinedLegalToggle,
    this.onDiagnosticsToggle,
    required this.onOpenDocument,
    required this.onStart,
    this.showKvkkNotice = false,
  });

  final OnboardingUiState uiState;
  final ValueChanged<bool>? onPrivacyToggle;
  final ValueChanged<bool>? onTermsToggle;
  final ValueChanged<bool>? onCombinedLegalToggle;
  final ValueChanged<bool>? onDiagnosticsToggle;
  final ValueChanged<LegalDocument> onOpenDocument;
  final VoidCallback onStart;
  final bool showKvkkNotice;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    final chapText = l10n.onboardingStep4Chap;
    final titleText = l10n.onboardingStep4Title;
    final descText = l10n.onboardingStep4Desc;
    final featureTitle = l10n.onboardingStep4FeatureTitle;
    final featureDesc = l10n.onboardingStep4FeatureDesc;
    final startText = l10n.onboardingStep4Start;
    final footerText = l10n.onboardingStep4Footer;

    final privacyChecked =
        uiState.privacyAccepted || uiState.combinedLegalAccepted;
    final termsChecked = uiState.termsAccepted || uiState.combinedLegalAccepted;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: OnboardingStagger(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Chapter Label
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    chapText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 2,
                      color: colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Lock & Brand Illustration
          const PrivacyLockIllustration(),

          const SizedBox(height: 8),

          // Title: "Hikâyen senin."
          Text(
            titleText,
            style: TextStyle(
              fontFamily: 'serif',
              fontWeight: FontWeight.w600,
              fontSize: 28,
              color: colors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Legal Version Badge
          Container(
            key: const Key('onboarding_legal_version_badge'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: colors.accentLavenderContainer,
              borderRadius: shapes.fullRadius,
            ),
            child: Text(
              AppConfig.hasFinalizedLegalEffectiveDate
                  ? l10n.legalConsentVersionBadge(
                      AppConfig.currentLegalVersion,
                      AppConfig.currentLegalEffectiveDate,
                    )
                  : l10n.legalConsentVersionBadgePending(
                      AppConfig.currentLegalVersion,
                      AppConfig.currentLegalEffectiveDate,
                    ),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 8),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              descText,
              style: TextStyle(
                fontSize: 14,
                height: 22 / 14,
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // Feature Card: "Cihazında Kalır"
          OnboardingFeatureCard(
            icon: Icons.smartphone_outlined,
            title: featureTitle,
            description: featureDesc,
            iconTint: colors.sage,
          ),

          const SizedBox(height: 18),

          // Explicit Required Privacy Policy & Terms of Service Checkboxes + Document Links
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: shapes.largeRadius,
              border: Border.all(color: colors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _OnboardingConsentRow(
                  checkboxKey: const Key('onboarding_privacy_checkbox'),
                  documentLinkKey: const Key('onboarding_open_privacy'),
                  checked: privacyChecked,
                  label: l10n.legalConsentPrivacyCheckbox,
                  documentTitle: LegalDocument.privacyPolicy.localizedTitle(
                    l10n,
                  ),
                  onToggle: () {
                    final nextVal = !privacyChecked;
                    if (onPrivacyToggle != null) {
                      onPrivacyToggle!(nextVal);
                    } else if (onCombinedLegalToggle != null && !nextVal) {
                      onCombinedLegalToggle!(false);
                    }
                  },
                  onOpenDocument: () =>
                      onOpenDocument(LegalDocument.privacyPolicy),
                ),
                Divider(color: colors.cardBorder, height: 18),
                _OnboardingConsentRow(
                  checkboxKey: const Key('onboarding_terms_checkbox'),
                  documentLinkKey: const Key('onboarding_open_terms'),
                  checked: termsChecked,
                  label: l10n.legalConsentTermsCheckbox,
                  documentTitle: LegalDocument.termsOfService.localizedTitle(
                    l10n,
                  ),
                  onToggle: () {
                    final nextVal = !termsChecked;
                    if (onTermsToggle != null) {
                      onTermsToggle!(nextVal);
                    } else if (onCombinedLegalToggle != null && !nextVal) {
                      onCombinedLegalToggle!(false);
                    }
                  },
                  onOpenDocument: () =>
                      onOpenDocument(LegalDocument.termsOfService),
                ),
                if (showKvkkNotice) ...[
                  Divider(color: colors.cardBorder, height: 18),
                  InkWell(
                    key: const Key('onboarding_open_kvkk'),
                    onTap: () => onOpenDocument(LegalDocument.kvkkNotice),
                    borderRadius: shapes.smallRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 18,
                            color: colors.orange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              LegalDocument.kvkkNotice.localizedTitle(l10n),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: colors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Separate Optional Diagnostics Consent (unchecked by default)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: shapes.largeRadius,
              border: Border.all(color: colors.cardBorder),
            ),
            child: Semantics(
              button: true,
              checked: uiState.diagnosticsConsentEnabled,
              label: l10n.diagnosticsConsentCheckbox,
              child: InkWell(
                key: const Key('onboarding_diagnostics_checkbox'),
                onTap: () => onDiagnosticsToggle?.call(
                  !uiState.diagnosticsConsentEnabled,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: uiState.diagnosticsConsentEnabled
                              ? colors.orange
                              : colors.cardBackground,
                          border: Border.all(
                            color: uiState.diagnosticsConsentEnabled
                                ? colors.orange
                                : colors.cardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: uiState.diagnosticsConsentEnabled
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.diagnosticsConsentCheckbox,
                          style: TextStyle(
                            fontSize: 13,
                            height: 19 / 13,
                            color: colors.textPrimary,
                            fontWeight: uiState.diagnosticsConsentEnabled
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          // CTA Button: "Meowoirs'e Başla →" (Disabled until both checkboxes accepted)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              key: const Key('onboarding_start_button'),
              onPressed: uiState.canStart ? onStart : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.orange,
                disabledBackgroundColor: colors.cardBorder,
                foregroundColor: Colors.white,
                disabledForegroundColor: colors.textTertiary,
                shape: const StadiumBorder(),
                elevation: uiState.canStart ? 3 : 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      startText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Footer with Shield icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, size: 13, color: colors.textTertiary),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  footerText,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                    letterSpacing: 2,
                    color: colors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          SizedBox(height: spacing.medium),
        ],
      ),
    );
  }
}

class _OnboardingConsentRow extends StatelessWidget {
  const _OnboardingConsentRow({
    required this.checkboxKey,
    required this.documentLinkKey,
    required this.checked,
    required this.label,
    required this.documentTitle,
    required this.onToggle,
    required this.onOpenDocument,
  });

  final Key checkboxKey;
  final Key documentLinkKey;
  final bool checked;
  final String label;
  final String documentTitle;
  final VoidCallback onToggle;
  final VoidCallback onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          checked: checked,
          label: label,
          child: InkWell(
            key: checkboxKey,
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: checked ? colors.orange : colors.cardBackground,
                      border: Border.all(
                        color: checked ? colors.orange : colors.cardBorder,
                        width: 1.5,
                      ),
                    ),
                    child: checked
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        height: 19 / 13,
                        color: colors.textPrimary,
                        fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.only(left: 34),
          child: TextButton.icon(
            key: documentLinkKey,
            onPressed: onOpenDocument,
            style: TextButton.styleFrom(
              foregroundColor: colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              minimumSize: const Size(44, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.description_outlined, size: 15),
            label: Text(
              documentTitle,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

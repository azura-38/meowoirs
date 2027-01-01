import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/providers/database_provider.dart';
import '../../services/ads/ad_manager.dart';
import '../../services/crashlytics/crashlytics_service.dart';
import '../../services/purchases/revenuecat_service.dart';
import '../../widgets/meowoirs_button.dart';
import '../../widgets/meowoirs_card.dart';
import 'legal_document.dart';
import 'legal_document_viewer.dart';

/// Mandatory full-screen legal consent gate blocking entry into Meowoirs until
/// the user reviews and explicitly accepts the current required Legal Version
/// (Privacy Policy & Terms of Service).
class LegalConsentGateScreen extends ConsumerStatefulWidget {
  const LegalConsentGateScreen({
    super.key,
    this.onAccepted,
    this.onExitAppOverride,
    this.requiredVersionOverride,
    this.onInitializeAdsOverride,
    this.showKvkkNoticeOverride,
  });

  final VoidCallback? onAccepted;
  final VoidCallback? onExitAppOverride;
  final String? requiredVersionOverride;
  final Future<void> Function()? onInitializeAdsOverride;
  final bool? showKvkkNoticeOverride;

  @override
  ConsumerState<LegalConsentGateScreen> createState() =>
      _LegalConsentGateScreenState();
}

class _LegalConsentGateScreenState
    extends ConsumerState<LegalConsentGateScreen> {
  bool _privacyAccepted = false;
  bool _termsAccepted = false;
  bool _diagnosticsConsentEnabled = false;
  bool _isSubmitting = false;

  bool get _canContinue => _privacyAccepted && _termsAccepted && !_isSubmitting;

  Future<void> _handleAccept(String requiredVersion) async {
    if (!_canContinue) return;
    setState(() => _isSubmitting = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    final diagnosticsErrorText =
        '${l10n.settingsDiagnosticsSectionTitle}: ${l10n.errorGenericOperation}';

    try {
      final prefs = ref.read(preferencesRepositoryProvider);
      await prefs.acceptLegalConsent(version: requiredVersion);

      if (!prefs.hasAcceptedRequiredLegalVersion(requiredVersion)) {
        throw StateError('Legal consent persistence verification failed.');
      }

      var diagnosticsPersistFailed = false;
      var effectiveDiagnosticsConsent = false;
      try {
        await prefs.setDiagnosticsConsentEnabled(_diagnosticsConsentEnabled);
        effectiveDiagnosticsConsent = prefs.isDiagnosticsConsentEnabled();
      } catch (_) {
        diagnosticsPersistFailed = true;
        effectiveDiagnosticsConsent = false;
        if (mounted) {
          setState(() {
            _diagnosticsConsentEnabled = prefs.isDiagnosticsConsentEnabled();
          });
        }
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
      if (widget.onInitializeAdsOverride != null) {
        await widget.onInitializeAdsOverride!();
      } else {
        unawaited(
          AdManager.instance.initializeAdsIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
          ),
        );
      }

      if (diagnosticsPersistFailed) {
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('legal_consent_diagnostics_persist_error_snackbar'),
              content: Text(diagnosticsErrorText),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      widget.onAccepted?.call();
    } catch (_) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const Key('legal_consent_persist_error_snackbar'),
            content: Text(l10n.errorGenericOperation),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _handleExitApp(AppLocalizations l10n) async {
    if (widget.onExitAppOverride != null) {
      widget.onExitAppOverride!();
      return;
    }

    if (!kIsWeb && Platform.isAndroid) {
      await SystemNavigator.pop();
    }

    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const Key('legal_consent_declined_snackbar'),
            content: Text(l10n.legalConsentDeclinedNotice),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);
    final String requiredVersion =
        widget.requiredVersionOverride ??
        ref.watch(requiredLegalVersionProvider).toString();
    final bool showKvkkNotice =
        widget.showKvkkNoticeOverride ?? ref.watch(kvkkNoticeVisibleProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Strictly block Android/system back navigation from bypassing the gate.
      },
      child: Scaffold(
        key: const Key('legal_consent_gate_screen'),
        backgroundColor: colors.cream,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                key: const Key('legal_consent_scroll_view'),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.mediumLarge,
                  vertical: spacing.large,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - spacing.large * 2)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Brand / Shield Emblem
                          Center(
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: colors.accentOrangeContainer,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.orange.withValues(alpha: 0.35),
                                  width: 2,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 34,
                                    color: colors.orange,
                                  ),
                                  Positioned(
                                    right: 12,
                                    bottom: 12,
                                    child: Icon(
                                      Icons.pets_rounded,
                                      size: 14,
                                      color: colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.medium),

                          // Legal Version Pill
                          Center(
                            child: Container(
                              key: const Key('legal_consent_version_badge'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accentLavenderContainer,
                                borderRadius: shapes.fullRadius,
                                border: Border.all(
                                  color: colors.lavender.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                AppConfig.hasFinalizedLegalEffectiveDate
                                    ? l10n.legalConsentVersionBadge(
                                        requiredVersion,
                                        AppConfig.currentLegalEffectiveDate,
                                      )
                                    : l10n.legalConsentVersionBadgePending(
                                        requiredVersion,
                                        AppConfig.currentLegalEffectiveDate,
                                      ),
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.medium),

                          // Header Title
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.legalConsentGateTitle,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: spacing.small),

                          // Description
                          Text(
                            l10n.legalConsentGateDescription,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colors.textSecondary,
                                  height: 1.45,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: spacing.large),

                          // Clickable Legal Documents Card
                          MeowoirsCard(
                            shape: shapes.largeShape,
                            padding: EdgeInsets.all(spacing.medium),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.legalConsentReviewSectionTitle,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.textSecondary,
                                      ),
                                ),
                                SizedBox(height: spacing.small),
                                _DocumentReviewTile(
                                  key: const Key('legal_consent_open_privacy'),
                                  icon: Icons.privacy_tip_outlined,
                                  title: LegalDocument.privacyPolicy
                                      .localizedTitle(l10n),
                                  subtitle: l10n.legalConsentReadDocumentHint,
                                  onTap: () => LegalDocumentViewerDialog.show(
                                    context,
                                    LegalDocument.privacyPolicy,
                                  ),
                                ),
                                Divider(
                                  color: colors.cardBorder,
                                  height: spacing.medium,
                                ),
                                _DocumentReviewTile(
                                  key: const Key('legal_consent_open_terms'),
                                  icon: Icons.policy_outlined,
                                  title: LegalDocument.termsOfService
                                      .localizedTitle(l10n),
                                  subtitle: l10n.legalConsentReadDocumentHint,
                                  onTap: () => LegalDocumentViewerDialog.show(
                                    context,
                                    LegalDocument.termsOfService,
                                  ),
                                ),
                                if (showKvkkNotice) ...[
                                  Divider(
                                    color: colors.cardBorder,
                                    height: spacing.medium,
                                  ),
                                  _DocumentReviewTile(
                                    key: const Key('legal_consent_open_kvkk'),
                                    icon: Icons.description_outlined,
                                    title: LegalDocument.kvkkNotice
                                        .localizedTitle(l10n),
                                    subtitle: l10n.legalConsentReadDocumentHint,
                                    onTap: () => LegalDocumentViewerDialog.show(
                                      context,
                                      LegalDocument.kvkkNotice,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: spacing.medium),

                          // Mandatory Unchecked Checkboxes Card
                          MeowoirsCard(
                            shape: shapes.largeShape,
                            padding: EdgeInsets.all(spacing.medium),
                            child: Column(
                              children: [
                                _ConsentCheckboxRow(
                                  key: const Key(
                                    'legal_consent_privacy_checkbox',
                                  ),
                                  checked: _privacyAccepted,
                                  label: l10n.legalConsentPrivacyCheckbox,
                                  onChanged: (val) =>
                                      setState(() => _privacyAccepted = val),
                                ),
                                SizedBox(height: spacing.small),
                                Divider(color: colors.cardBorder, height: 1),
                                SizedBox(height: spacing.small),
                                _ConsentCheckboxRow(
                                  key: const Key(
                                    'legal_consent_terms_checkbox',
                                  ),
                                  checked: _termsAccepted,
                                  label: l10n.legalConsentTermsCheckbox,
                                  onChanged: (val) =>
                                      setState(() => _termsAccepted = val),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spacing.medium),

                          // Separate Optional Diagnostics Consent Card (unchecked by default)
                          MeowoirsCard(
                            shape: shapes.largeShape,
                            padding: EdgeInsets.all(spacing.medium),
                            child: _ConsentCheckboxRow(
                              key: const Key('legal_consent_diagnostics_checkbox'),
                              checked: _diagnosticsConsentEnabled,
                              label: l10n.diagnosticsConsentCheckbox,
                              onChanged: (val) => setState(
                                () => _diagnosticsConsentEnabled = val,
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.large),

                          // Primary Button: Accept & Continue
                          MeowoirsPrimaryButton(
                            key: const Key('legal_consent_accept_button'),
                            text: l10n.legalConsentAcceptContinue,
                            width: double.infinity,
                            height: 52,
                            enabled: _canContinue,
                            onPressed: _canContinue
                                ? () => _handleAccept(requiredVersion)
                                : null,
                          ),
                          SizedBox(height: spacing.small),

                          // Secondary Action: Exit App
                          TextButton.icon(
                            key: const Key('legal_consent_exit_button'),
                            onPressed: _isSubmitting
                                ? null
                                : () => _handleExitApp(l10n),
                            style: TextButton.styleFrom(
                              foregroundColor: colors.textSecondary,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: shapes.mediumRadius,
                              ),
                            ),
                            icon: const Icon(
                              Icons.exit_to_app_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.legalConsentExitApp),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DocumentReviewTile extends StatelessWidget {
  const _DocumentReviewTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: onTap,
        borderRadius: shapes.mediumRadius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: spacing.extraSmall,
            horizontal: spacing.extraSmall,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.accentOrangeContainer,
                  borderRadius: shapes.smallRadius,
                ),
                child: Icon(icon, size: 20, color: colors.orange),
              ),
              SizedBox(width: spacing.mediumSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckboxRow extends StatelessWidget {
  const _ConsentCheckboxRow({
    super.key,
    required this.checked,
    required this.label,
    required this.onChanged,
  });

  final bool checked;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    return Semantics(
      button: true,
      checked: checked,
      label: label,
      child: InkWell(
        onTap: () => onChanged(!checked),
        borderRadius: shapes.smallRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.only(top: 1),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? colors.orange : colors.cardBackground,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: checked ? colors.orange : colors.cardBorder,
                    width: 2,
                  ),
                ),
                child: checked
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

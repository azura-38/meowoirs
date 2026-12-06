import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/localization/app_localizations.dart';
import '../../services/subscription/supporter_membership_models.dart';
import '../../services/subscription/supporter_membership_provider.dart';
import '../legal/legal_document.dart';
import '../legal/legal_document_viewer.dart';

/// Supporter Pack Paywall & Membership Sanctuary Screen.
///
/// Designed with a warm dark charcoal-brown and muted amber-gold editorial palette
/// celebrating the cat-owner memory bond while maintaining 100% RevenueCat store
/// truthfulness (no hardcoded prices, no invented savings percentages, no fake
/// free-trial badges, and no simulated purchases).
class SupporterPaywallScreen extends ConsumerStatefulWidget {
  const SupporterPaywallScreen({
    super.key,
    this.onBack,
  });

  final VoidCallback? onBack;

  @override
  ConsumerState<SupporterPaywallScreen> createState() =>
      _SupporterPaywallScreenState();
}

class _SupporterPaywallScreenState
    extends ConsumerState<SupporterPaywallScreen> {
  // Warm dark sanctuary tokens tailored to Meowoirs' cat-memory identity
  static const Color _bgDeep = Color(0xFF1A1411);
  static const Color _bgCard = Color(0xFF261D19);
  static const Color _bgCardElevated = Color(0xFF312621);
  static const Color _borderWarm = Color(0xFF473730);
  static const Color _goldAccent = Color(0xFFE5A94E);
  static const Color _amberPrimary = Color(0xFFE8753D);
  static const Color _textCream = Color(0xFFFBF5EE);
  static const Color _textMuted = Color(0xFFCBBBA8);
  static const Color _sageSuccess = Color(0xFF8CBDA0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final service = ref.read(supporterMembershipServiceProvider);
      if (!service.state.isInitialized) {
        service.initialize();
      }
    });
  }

  void _handleClose() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handlePurchase(AppLocalizations l10n) async {
    final service = ref.read(supporterMembershipServiceProvider);
    final result = await service.purchaseSelectedPackage();
    if (!mounted) return;

    final message = switch (result.status) {
      SupporterPurchaseOutcomeStatus.success => l10n.supporterPurchaseSuccess,
      SupporterPurchaseOutcomeStatus.cancelled =>
        l10n.supporterPurchaseCancelled,
      SupporterPurchaseOutcomeStatus.storeUnavailable ||
      SupporterPurchaseOutcomeStatus.configurationMissing =>
        l10n.supporterStoreUnavailable,
      SupporterPurchaseOutcomeStatus.networkError => l10n.supporterNetworkError,
      SupporterPurchaseOutcomeStatus.failed =>
        result.errorMessage ?? l10n.errorGenericOperation,
    };

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          key: const Key('supporter_paywall_feedback_snackbar'),
          backgroundColor: result.isSuccess ? _sageSuccess : _bgCardElevated,
          content: Text(
            message,
            style: TextStyle(
              color: result.isSuccess ? _bgDeep : _textCream,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _handleRestore(AppLocalizations l10n) async {
    final service = ref.read(supporterMembershipServiceProvider);
    final result = await service.restorePurchases();
    if (!mounted) return;

    final message = switch (result.status) {
      SupporterPurchaseOutcomeStatus.success =>
        result.entitlementStatus == SupporterEntitlementStatus.active
            ? l10n.supporterRestoreSuccess
            : l10n.supporterRestoreEmpty,
      SupporterPurchaseOutcomeStatus.storeUnavailable ||
      SupporterPurchaseOutcomeStatus.configurationMissing =>
        l10n.supporterStoreUnavailable,
      SupporterPurchaseOutcomeStatus.networkError => l10n.supporterNetworkError,
      _ => result.errorMessage ?? l10n.errorGenericOperation,
    };

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          key: const Key('supporter_paywall_restore_snackbar'),
          backgroundColor:
              result.entitlementStatus == SupporterEntitlementStatus.active
                  ? _sageSuccess
                  : _bgCardElevated,
          content: Text(
            message,
            style: TextStyle(
              color:
                  result.entitlementStatus == SupporterEntitlementStatus.active
                      ? _bgDeep
                      : _textCream,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _handleManageSubscription() async {
    final uri = Uri.parse(
      SupporterMembershipConfig.googlePlaySubscriptionManagementUrl,
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final membershipState = ref.watch(supporterMembershipStateProvider);
    final selectedPkg = membershipState.selectedPackage;

    return Scaffold(
      backgroundColor: _bgDeep,
      appBar: AppBar(
        backgroundColor: _bgDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          key: const Key('supporter_paywall_close_button'),
          icon: const Icon(Icons.close_rounded, color: _textCream),
          tooltip: l10n.actionBack,
          onPressed: _handleClose,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: _goldAccent, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.supporterPackBadge,
                style: const TextStyle(
                  color: _goldAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('supporter_paywall_scroll_view'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Section A: Hero Section
            _buildHeroSection(l10n),
            const SizedBox(height: 20),

            // Section B: Supporter Pack Identity Card
            _buildIdentityCard(l10n, membershipState),
            const SizedBox(height: 24),

            // Section C: 5 Benefit Cards
            _buildBenefitsSection(l10n),
            const SizedBox(height: 24),

            // Section D: 90-Day Early-Access Explanation
            _buildEarlyAccessTimelineCard(l10n),
            const SizedBox(height: 24),

            // Section E: Pricing Selection (RevenueCat store offerings)
            _buildPricingSection(l10n, membershipState),
            const SizedBox(height: 20),

            // Status / Error Banner if store returned an error or cancellation
            if (membershipState.lastOutcomeStatus != null) ...[
              _buildOutcomeStatusBanner(l10n, membershipState),
              const SizedBox(height: 16),
            ],

            // Section F: Primary Purchase Action & Secondary Links
            _buildPurchaseActionSection(l10n, membershipState, selectedPkg),
            const SizedBox(height: 24),

            // Section G: Transparency Guarantee
            _buildTransparencySection(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(AppLocalizations l10n) {
    return Container(
      key: const Key('supporter_hero_section'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E221C), Color(0xFF1E1713)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _goldAccent.withValues(alpha: 0.32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Emotional visual centerpiece illustrating the bond between cat and guardian
          Container(
            height: 148,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF3E2D24), Color(0xFF281D18)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border.all(color: _goldAccent.withValues(alpha: 0.25)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/onboarding/onboarding_step1_hero.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          _bgDeep.withValues(alpha: 0.65),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 14,
                  right: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _bgDeep.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _goldAccent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              size: 14,
                              color: _amberPrimary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l10n.supporterCoreMessage,
                                style: const TextStyle(
                                  color: _textCream,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.supporterHeroHeadline,
            style: const TextStyle(
              color: _textCream,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.supporterHeroSubtitle,
            style: const TextStyle(
              color: _textMuted,
              fontSize: 14,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityCard(
    AppLocalizations l10n,
    SupporterMembershipState membershipState,
  ) {
    final isSupporter = membershipState.isActiveSupporter;
    return Container(
      key: const Key('supporter_identity_card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _goldAccent.withValues(alpha: 0.18),
            _amberPrimary.withValues(alpha: 0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _goldAccent.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _goldAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _goldAccent.withValues(alpha: 0.5)),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: _goldAccent,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.supporterPackBadge,
                      style: const TextStyle(
                        color: _goldAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    if (isSupporter)
                      Container(
                        key: const Key('supporter_active_badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _sageSuccess.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _sageSuccess),
                        ),
                        child: Text(
                          l10n.supporterStatusActive,
                          style: const TextStyle(
                            color: _sageSuccess,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.supporterIdentityTagline,
                  style: const TextStyle(
                    color: _textCream,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsSection(AppLocalizations l10n) {
    final benefits = [
      (
        icon: Icons.block_rounded,
        title: l10n.supporterBenefit1Title,
        desc: l10n.supporterBenefit1Desc,
      ),
      (
        icon: Icons.bolt_rounded,
        title: l10n.supporterBenefit2Title,
        desc: l10n.supporterBenefit2Desc,
      ),
      (
        icon: Icons.collections_rounded,
        title: l10n.supporterBenefit3Title,
        desc: l10n.supporterBenefit3Desc,
      ),
      (
        icon: Icons.auto_awesome_rounded,
        title: l10n.supporterBenefit4Title,
        desc: l10n.supporterBenefit4Desc,
      ),
      (
        icon: Icons.favorite_outline_rounded,
        title: l10n.supporterBenefit5Title,
        desc: l10n.supporterBenefit5Desc,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < benefits.length; i++) ...[
          Container(
            key: Key('supporter_benefit_card_${i + 1}'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _borderWarm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _bgCardElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    benefits[i].icon,
                    color: _goldAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        benefits[i].title,
                        style: const TextStyle(
                          color: _textCream,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        benefits[i].desc,
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (i < benefits.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildEarlyAccessTimelineCard(AppLocalizations l10n) {
    return Container(
      key: const Key('supporter_90_day_explanation_card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _bgCardElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _goldAccent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: _goldAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.supporterEarlyAccessTitle,
                  style: const TextStyle(
                    color: _goldAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.supporterEarlyAccessTagline,
            style: const TextStyle(
              color: _textCream,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _buildTimelinePoint(
            icon: Icons.flash_on_rounded,
            color: _goldAccent,
            text: l10n.supporterEarlyAccessPoint1,
          ),
          const SizedBox(height: 8),
          _buildTimelinePoint(
            icon: Icons.lock_open_rounded,
            color: _sageSuccess,
            text: l10n.supporterEarlyAccessPoint2,
          ),
          const SizedBox(height: 8),
          _buildTimelinePoint(
            icon: Icons.timer_outlined,
            color: _amberPrimary,
            text: l10n.supporterEarlyAccessPoint3,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelinePoint({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: _textMuted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingSection(
    AppLocalizations l10n,
    SupporterMembershipState membershipState,
  ) {
    if (membershipState.isLoadingOfferings) {
      return Container(
        key: const Key('supporter_offerings_loading'),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderWarm),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: _goldAccent),
        ),
      );
    }

    if (membershipState.availablePackages.isEmpty) {
      return Container(
        key: const Key('supporter_offerings_unavailable_card'),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderWarm),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.storefront_outlined,
              color: _goldAccent,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.supporterStoreUnavailable,
              style: const TextStyle(
                color: _textCream,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('supporter_retry_offerings_button'),
              onPressed: () {
                ref
                    .read(supporterMembershipServiceProvider)
                    .refreshCustomerInfoAndOfferings();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _goldAccent,
                side: const BorderSide(color: _goldAccent),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l10n.actionRetry),
            ),
          ],
        ),
      );
    }

    final selectedId = membershipState.selectedPackage?.packageIdentifier;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.supporterChoosePlanTitle,
          style: const TextStyle(
            color: _textCream,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final pkg in membershipState.availablePackages) ...[
          _buildPackageOptionCard(
            l10n: l10n,
            package: pkg,
            isSelected: pkg.packageIdentifier == selectedId,
            onTap: () {
              ref
                  .read(supporterMembershipServiceProvider)
                  .selectPackage(pkg.packageIdentifier);
            },
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Text(
          l10n.supporterRenewalNotice,
          style: const TextStyle(
            color: _textMuted,
            fontSize: 11,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPackageOptionCard({
    required AppLocalizations l10n,
    required SupporterPackageOffering package,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final durationTitle = switch (package.duration) {
      SupporterPackageDuration.monthly => l10n.supporterPlanMonthly,
      SupporterPackageDuration.threeMonths => l10n.supporterPlanThreeMonths,
      SupporterPackageDuration.sixMonths => l10n.supporterPlanSixMonths,
    };

    final billingPeriodSubtitle = switch (package.duration) {
      SupporterPackageDuration.monthly => l10n.supporterBillingMonthly,
      SupporterPackageDuration.threeMonths => l10n.supporterBillingThreeMonths,
      SupporterPackageDuration.sixMonths => l10n.supporterBillingSixMonths,
    };

    return Semantics(
      selected: isSelected,
      button: true,
      label: '$durationTitle, ${package.localizedPriceString}',
      child: InkWell(
        key: Key('supporter_package_${package.packageIdentifier}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? _bgCardElevated : _bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? _goldAccent : _borderWarm,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected ? _goldAccent : _textMuted,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          durationTitle,
                          style: const TextStyle(
                            color: _textCream,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        // Free trial badge displayed ONLY when genuinely reported by store product
                        if (package.isEligibleForFreeTrialDisplay)
                          Container(
                            key: Key(
                              'supporter_trial_badge_${package.packageIdentifier}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _goldAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _goldAccent),
                            ),
                            child: Text(
                              l10n.supporterFreeTrialBadge(
                                package.freeTrialDays,
                              ),
                              style: const TextStyle(
                                color: _goldAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      billingPeriodSubtitle,
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                package.localizedPriceString,
                key: Key('supporter_price_${package.packageIdentifier}'),
                style: const TextStyle(
                  color: _textCream,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOutcomeStatusBanner(
    AppLocalizations l10n,
    SupporterMembershipState membershipState,
  ) {
    final status = membershipState.lastOutcomeStatus!;
    final isSuccess = status == SupporterPurchaseOutcomeStatus.success &&
        membershipState.isActiveSupporter;
    final text = switch (status) {
      SupporterPurchaseOutcomeStatus.success =>
        membershipState.isActiveSupporter
            ? l10n.supporterPurchaseSuccess
            : l10n.supporterRestoreEmpty,
      SupporterPurchaseOutcomeStatus.cancelled =>
        l10n.supporterPurchaseCancelled,
      SupporterPurchaseOutcomeStatus.storeUnavailable ||
      SupporterPurchaseOutcomeStatus.configurationMissing =>
        l10n.supporterStoreUnavailable,
      SupporterPurchaseOutcomeStatus.networkError => l10n.supporterNetworkError,
      SupporterPurchaseOutcomeStatus.failed =>
        membershipState.lastErrorMessage ?? l10n.errorGenericOperation,
    };

    return Container(
      key: const Key('supporter_outcome_status_banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSuccess
            ? _sageSuccess.withValues(alpha: 0.16)
            : _amberPrimary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSuccess ? _sageSuccess : _amberPrimary,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            color: isSuccess ? _sageSuccess : _goldAccent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _textCream,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseActionSection(
    AppLocalizations l10n,
    SupporterMembershipState membershipState,
    SupporterPackageOffering? selectedPkg,
  ) {
    final isBusy = membershipState.isPurchasing || membershipState.isRestoring;
    final buttonLabel = selectedPkg != null
        ? '${l10n.supporterPrimaryCta} • ${selectedPkg.localizedPriceString}'
        : l10n.supporterPrimaryCta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 54,
          child: ElevatedButton(
            key: const Key('supporter_purchase_cta_button'),
            onPressed: (isBusy || membershipState.isActiveSupporter)
                ? null
                : () => _handlePurchase(l10n),
            style: ElevatedButton.styleFrom(
              backgroundColor: _amberPrimary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _bgCardElevated,
              disabledForegroundColor: _textMuted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: membershipState.isPurchasing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    membershipState.isActiveSupporter
                        ? l10n.supporterStatusActive
                        : buttonLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            TextButton(
              key: const Key('supporter_restore_purchases_button'),
              onPressed: isBusy ? null : () => _handleRestore(l10n),
              child: Text(
                l10n.supporterRestorePurchases,
                style: const TextStyle(
                  color: _goldAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              key: const Key('supporter_manage_subscription_button'),
              onPressed: _handleManageSubscription,
              child: Text(
                l10n.supporterManageSubscription,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            TextButton(
              key: const Key('supporter_terms_link_button'),
              onPressed: () => LegalDocumentViewerDialog.show(
                context,
                LegalDocument.termsOfService,
              ),
              child: Text(
                l10n.settingsTermsOfService,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            TextButton(
              key: const Key('supporter_privacy_link_button'),
              onPressed: () => LegalDocumentViewerDialog.show(
                context,
                LegalDocument.privacyPolicy,
              ),
              child: Text(
                l10n.settingsPrivacyPolicy,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTransparencySection(AppLocalizations l10n) {
    return Container(
      key: const Key('supporter_transparency_card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderWarm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: _sageSuccess,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.supporterTransparencyNotice,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../services/purchases/revenuecat_providers.dart';
import '../../services/purchases/revenuecat_service.dart';
import '../../services/purchases/storekit_preview_catalog.dart';
import '../../widgets/meowoirs_card.dart';
import '../legal/legal_document.dart';
import '../legal/legal_document_viewer.dart';
import 'premium_package_helper.dart';
import 'premium_subscription_details.dart';

enum _PaywallFeedbackKind { info, success, pending, warning, error }

/// Production Premium Paywall screen backed by Phase 1.1 [RevenueCatService]
/// and styled with Project A's [MeowoirsTheme] tokens (light & dark mode).
class PremiumPaywallScreen extends ConsumerStatefulWidget {
  const PremiumPaywallScreen({
    super.key,
    this.onBack,
    this.launchUrlOverride,
    this.platformOverride,
    this.initialSelectedPackageId,
    this.initialScrollOffset,
    this.captureMode = false,
  });

  final VoidCallback? onBack;

  /// Optional RevenueCat package identifier to preselect when the paywall
  /// opens. Used exclusively by the internal-test IAP review screenshot
  /// capture mode (see PreviewScreenshotConfig); null in production.
  final String? initialSelectedPackageId;

  /// Optional initial scroll offset for the paywall list. Used exclusively by
  /// the internal-test IAP review screenshot capture mode; null in production.
  final double? initialScrollOffset;

  /// Internal-test IAP screenshot capture mode (only fed by
  /// PreviewScreenshotConfig): hides the StoreKit preview development banner
  /// ("purchases are disabled in this preview build") and auto-frames the
  /// paywall list from the real layout so the three plan cards, the trial
  /// disclosure / renewal notice, the purchase CTA and the Terms/Privacy
  /// links are inside the captured viewport. Always false in production.
  final bool captureMode;

  /// Optional external URL launcher override for deterministic widget tests.
  final Future<bool> Function(Uri uri)? launchUrlOverride;

  /// Optional store platform override (used to pick the store-specific
  /// auto-renew disclosure) for deterministic widget tests.
  final RevenueCatPlatform? platformOverride;

  @override
  ConsumerState<PremiumPaywallScreen> createState() =>
      _PremiumPaywallScreenState();
}

class _PremiumPaywallScreenState extends ConsumerState<PremiumPaywallScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedPackageId;
  bool _isRefreshingOfferings = false;
  String? _feedbackMessage;
  _PaywallFeedbackKind _feedbackKind = _PaywallFeedbackKind.info;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Reacts to `premium` entitlement transitions driven by RevenueCat
  /// CustomerInfo (purchase, restore, listener updates, expiration).
  void _onPremiumStatusChanged(bool? wasPremium, bool isPremium) {
    if (wasPremium == isPremium || !mounted) return;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    if (!isPremium) {
      // Subscription ended: drop stale success banners and make sure the
      // plans are loaded so the user can subscribe again.
      setState(() => _feedbackMessage = null);
      final state = ref.read(revenueCatControllerProvider);
      if (state.isInitialized && state.availablePackages.isEmpty) {
        _handleRefreshOfferings();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialSelectedPackageId != null) {
      _selectedPackageId = widget.initialSelectedPackageId;
    }
    if (widget.initialScrollOffset != null) {
      _applyInitialScrollOffset();
    }
    if (widget.captureMode) {
      _applyCaptureFrame();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(revenueCatControllerProvider);
      if (state.isInitialized) {
        if (state.availablePackages.isEmpty) {
          _handleRefreshOfferings();
        }
        final service = ref.read(revenueCatServiceProvider);
        if (state.customerInfo == null || service.hasExpiredCachedEntitlement) {
          ref
              .read(revenueCatControllerProvider.notifier)
              .refreshCustomerInfo(forceRefresh: true);
        }
      }
    });
  }

  /// Internal-test screenshot capture only: jumps the paywall list to the
  /// requested offset once layout is available (retried briefly because the
  /// package list can appear one frame after initialization).
  void _applyInitialScrollOffset() {
    void jump() {
      if (!mounted || !_scrollController.hasClients) return;
      final target = widget.initialScrollOffset!.clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      if ((_scrollController.offset - target).abs() > 0.5) {
        _scrollController.jumpTo(target);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      jump();
      Future<void>.delayed(const Duration(milliseconds: 600), jump);
      Future<void>.delayed(const Duration(seconds: 2), jump);
    });
  }

  final GlobalKey _captureFirstCardKey = GlobalKey();
  final GlobalKey _capturePrivacyKey = GlobalKey();

  /// Internal-test IAP screenshot capture framing. Computes, from the real
  /// device layout at runtime, a scroll offset whose viewport contains the
  /// three plan cards, the trial disclosure / renewal notice, the purchase
  /// CTA and the Terms/Privacy links (production layout untouched). Logs the
  /// geometry so the CI run has visibility; the screenshot validator
  /// cross-checks the captured pixels via OCR.
  void _captureFrameJump() {
    if (!mounted || !_scrollController.hasClients) return;
    final firstCardCtx = _captureFirstCardKey.currentContext;
    final privacyCtx = _capturePrivacyKey.currentContext;
    if (firstCardCtx == null || privacyCtx == null) return;
    final firstCardBox = firstCardCtx.findRenderObject();
    final privacyBox = privacyCtx.findRenderObject();
    if (firstCardBox is! RenderBox ||
        privacyBox is! RenderBox ||
        !firstCardBox.attached ||
        !privacyBox.attached) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(firstCardBox);
    if (viewport == null) return;
    final cardTop = viewport.getOffsetToReveal(firstCardBox, 0.0).offset;
    final privacyTop = viewport.getOffsetToReveal(privacyBox, 0.0).offset;
    final privacyBottom = privacyTop + privacyBox.size.height;
    final position = _scrollController.position;
    final vpDim = position.viewportDimension;
    final span = privacyBottom - cardTop;
    const margin = 4.0;
    final fits = span + margin * 2 <= vpDim;
    double target;
    if (fits) {
      target = privacyBottom + margin - vpDim;
      if (target > cardTop - margin) target = cardTop - margin;
    } else {
      target = cardTop - margin;
    }
    target = target.clamp(0.0, position.maxScrollExtent);
    if ((_scrollController.offset - target).abs() > 0.5) {
      _scrollController.jumpTo(target);
    }
    debugPrint(
      'PAYWALL_CAPTURE_FRAME fits=$fits viewport=${vpDim.toStringAsFixed(1)} '
      'cardTop=${cardTop.toStringAsFixed(1)} '
      'privacyBottom=${privacyBottom.toStringAsFixed(1)} '
      'span=${span.toStringAsFixed(1)} offset=${target.toStringAsFixed(1)}',
    );
  }

  void _applyCaptureFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _captureFrameJump();
      Future<void>.delayed(const Duration(milliseconds: 500), _captureFrameJump);
      Future<void>.delayed(
        const Duration(milliseconds: 1500),
        _captureFrameJump,
      );
      Future<void>.delayed(const Duration(seconds: 3), _captureFrameJump);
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

  Package? _resolveSelectedPackage(List<Package> packages) {
    if (packages.isEmpty) return null;
    if (_selectedPackageId != null) {
      for (final pkg in packages) {
        if (pkg.identifier == _selectedPackageId) {
          return pkg;
        }
      }
    }
    return PremiumPackageHelper.resolveDefaultPackage(packages);
  }

  Future<void> _handleRefreshOfferings() async {
    if (_isRefreshingOfferings) return;
    final currentState = ref.read(revenueCatControllerProvider);
    if (!currentState.isInitialized) return;

    setState(() => _isRefreshingOfferings = true);
    try {
      await ref.read(revenueCatControllerProvider.notifier).refreshOfferings();
    } finally {
      if (mounted) {
        setState(() => _isRefreshingOfferings = false);
      }
    }
  }

  Future<void> _handlePurchase(AppLocalizations l10n, Package package) async {
    final currentState = ref.read(revenueCatControllerProvider);
    if (currentState.isBusy || currentState.isPremiumActive) return;

    // StoreKit preview packages are display-only: never start a real (or
    // test) purchase and never grant a Premium entitlement from the preview
    // catalog.
    if (StoreKitPreviewCatalog.isPreviewPackage(package)) {
      _showFeedback(
        l10n.premiumStorekitPreviewNotice,
        _PaywallFeedbackKind.info,
        snackBarKey: const Key('premium_storekit_preview_snackbar'),
      );
      return;
    }

    final outcome = await ref
        .read(revenueCatControllerProvider.notifier)
        .purchasePackage(package);
    if (!mounted) return;

    final (message, kind) = switch (outcome.status) {
      RevenueCatPurchaseStatus.purchasedWithPremium => (
        l10n.premiumPurchaseSuccess,
        _PaywallFeedbackKind.success,
      ),
      RevenueCatPurchaseStatus.purchasedPendingEntitlement ||
      RevenueCatPurchaseStatus.paymentPending => (
        l10n.premiumPurchasePending,
        _PaywallFeedbackKind.pending,
      ),
      RevenueCatPurchaseStatus.cancelled => (
        l10n.premiumPurchaseCancelled,
        _PaywallFeedbackKind.info,
      ),
      RevenueCatPurchaseStatus.alreadyOwned => (
        l10n.premiumPurchaseAlreadyOwned,
        outcome.isPremiumActive
            ? _PaywallFeedbackKind.success
            : _PaywallFeedbackKind.info,
      ),
      RevenueCatPurchaseStatus.alreadyInProgress => (
        l10n.premiumPurchaseInProgress,
        _PaywallFeedbackKind.warning,
      ),
      RevenueCatPurchaseStatus.networkError => (
        l10n.premiumPurchaseNetworkError,
        _PaywallFeedbackKind.error,
      ),
      RevenueCatPurchaseStatus.storeUnavailable ||
      RevenueCatPurchaseStatus.notInitialized => (
        l10n.premiumOfferingsUnavailable,
        _PaywallFeedbackKind.error,
      ),
      RevenueCatPurchaseStatus.failed => (
        l10n.premiumPurchaseFailed,
        _PaywallFeedbackKind.error,
      ),
    };

    _showFeedback(
      message,
      kind,
      snackBarKey: const Key('premium_purchase_snackbar'),
    );
  }

  Future<void> _handleRestore(AppLocalizations l10n) async {
    if (ref.read(revenueCatControllerProvider).isBusy) return;

    final outcome = await ref
        .read(revenueCatControllerProvider.notifier)
        .restorePurchases();
    if (!mounted) return;

    final (message, kind) = switch (outcome.status) {
      RevenueCatRestoreStatus.restoredPremium => (
        l10n.premiumRestoreSuccess,
        _PaywallFeedbackKind.success,
      ),
      RevenueCatRestoreStatus.noActivePurchases => (
        l10n.premiumRestoreEmpty,
        _PaywallFeedbackKind.info,
      ),
      RevenueCatRestoreStatus.alreadyInProgress => (
        l10n.premiumPurchaseInProgress,
        _PaywallFeedbackKind.warning,
      ),
      RevenueCatRestoreStatus.networkError => (
        l10n.premiumPurchaseNetworkError,
        _PaywallFeedbackKind.error,
      ),
      RevenueCatRestoreStatus.storeUnavailable ||
      RevenueCatRestoreStatus.notInitialized => (
        l10n.premiumOfferingsUnavailable,
        _PaywallFeedbackKind.error,
      ),
      RevenueCatRestoreStatus.failed => (
        l10n.premiumRestoreFailed,
        _PaywallFeedbackKind.error,
      ),
    };

    _showFeedback(
      message,
      kind,
      snackBarKey: const Key('premium_restore_snackbar'),
    );
  }

  void _showFeedback(
    String message,
    _PaywallFeedbackKind kind, {
    required Key snackBarKey,
  }) {
    final colors = context.meowoirsColors;
    setState(() {
      _feedbackMessage = message;
      _feedbackKind = kind;
    });

    final bgColor = switch (kind) {
      _PaywallFeedbackKind.success => colors.sage,
      _PaywallFeedbackKind.error => colors.error,
      _PaywallFeedbackKind.pending ||
      _PaywallFeedbackKind.warning => colors.orange,
      _PaywallFeedbackKind.info => colors.darkBrown,
    };

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          key: snackBarKey,
          behavior: SnackBarBehavior.floating,
          backgroundColor: bgColor,
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _handleManageSubscription(CustomerInfo? customerInfo) async {
    final uri = PremiumPackageHelper.resolveSubscriptionManagementUri(
      customerInfo: customerInfo,
    );
    try {
      if (widget.launchUrlOverride != null) {
        await widget.launchUrlOverride!(uri);
        return;
      }
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;

    ref.listen<bool>(
      revenueCatControllerProvider.select((s) => s.isPremiumActive),
      _onPremiumStatusChanged,
    );

    final rcState = ref.watch(revenueCatControllerProvider);
    // Display packages: real RevenueCat packages, with the local StoreKit
    // preview catalog as an internal-test-only fallback (simulator preview).
    final packages = ref.watch(revenueCatDisplayPackagesProvider);
    final selectedPkg = _resolveSelectedPackage(packages);
    final isPremium = rcState.isPremiumActive;

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(
        backgroundColor: colors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          key: const Key('premium_paywall_close_button'),
          icon: Icon(Icons.close_rounded, color: colors.textPrimary),
          tooltip: l10n.actionBack,
          onPressed: _handleClose,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, color: colors.orange, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.premiumBadge,
                style: TextStyle(
                  color: colors.orange,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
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
          key: const Key('premium_paywall_scroll_view'),
          controller: _scrollController,
          // Capture mode builds the whole paywall eagerly so the framing
          // anchors (plan cards + Privacy link) always have live render
          // objects, even while off-screen. Production keeps the default.
          cacheExtent: widget.captureMode ? 6000 : null,
          padding: EdgeInsets.fromLTRB(
            spacing.medium,
            spacing.small,
            spacing.medium,
            spacing.extraLarge,
          ),
          children: isPremium
              ? [
                  // Premium active: thank-you & membership screen instead of
                  // the purchase flow.
                  _buildActivePremiumCard(l10n),
                  SizedBox(height: spacing.medium),
                  if (_feedbackMessage != null) ...[
                    _buildFeedbackBanner(_feedbackMessage!, _feedbackKind),
                    SizedBox(height: spacing.medium),
                  ],
                  _buildActiveBenefitsCard(l10n),
                  SizedBox(height: spacing.medium),
                  _buildMembershipDetailsCard(l10n, rcState),
                  SizedBox(height: spacing.medium),
                  _buildActivePrimaryActions(l10n, rcState),
                  SizedBox(height: spacing.small),
                  _buildActionSection(l10n, rcState, selectedPkg),
                  SizedBox(height: spacing.large),
                  _buildTransparencySection(l10n),
                ]
              : [
                  _buildHeroSection(l10n),
                  SizedBox(height: spacing.large),
                  _buildBenefitsSection(l10n),
                  SizedBox(height: spacing.large),
                  _buildPricingSection(l10n, rcState, packages, selectedPkg),
                  SizedBox(height: spacing.medium),
                  if (_feedbackMessage != null) ...[
                    _buildFeedbackBanner(_feedbackMessage!, _feedbackKind),
                    SizedBox(height: spacing.medium),
                  ],
                  _buildActionSection(l10n, rcState, selectedPkg),
                  SizedBox(height: spacing.large),
                  _buildTransparencySection(l10n),
                ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(AppLocalizations l10n) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;

    return Container(
      key: const Key('premium_hero_section'),
      padding: EdgeInsets.all(spacing.medium + 4),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: shapes.largeRadius,
        border: Border.all(color: colors.orange.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: colors.orange.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 144,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: shapes.mediumRadius,
              color: colors.accentOrangeContainer,
              border: Border.all(color: colors.orange.withValues(alpha: 0.25)),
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
                          Colors.black.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.58),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.cardBackground.withValues(alpha: 0.92),
                        borderRadius: shapes.fullRadius,
                        border: Border.all(
                          color: colors.orange.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: colors.orange,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.premiumHeroPill,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: spacing.medium),
          Text(
            l10n.premiumHeroTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.small),
          Text(
            l10n.premiumHeroSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivePremiumCard(AppLocalizations l10n) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;
    final textTheme = Theme.of(context).textTheme;

    return MeowoirsCard(
      key: const Key('premium_active_status_card'),
      backgroundColor: colors.accentSageContainer,
      borderColor: colors.sage,
      shape: shapes.largeShape,
      padding: EdgeInsets.all(spacing.medium + 4),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.sage.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified_rounded, color: colors.sage, size: 36),
          ),
          SizedBox(height: spacing.medium),
          Text(
            l10n.premiumActiveTitle,
            key: const Key('premium_active_title'),
            style: textTheme.headlineSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.small + 2),
          Text(
            l10n.premiumActiveThanks,
            key: const Key('premium_active_thanks'),
            style: textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.small),
          Text(
            l10n.premiumActiveDescription,
            key: const Key('premium_active_description'),
            style: textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBenefitsCard(AppLocalizations l10n) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;
    final textTheme = Theme.of(context).textTheme;

    Widget benefitRow(Key key, IconData icon, Color color, String text) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          key: key,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: shapes.smallRadius,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: spacing.small + 4),
            Expanded(
              child: Text(
                text,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.check_circle_rounded, color: colors.sage, size: 20),
          ],
        ),
      );
    }

    return MeowoirsCard(
      key: const Key('premium_active_benefits_card'),
      shape: shapes.mediumShape,
      padding: EdgeInsets.all(spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.premiumActiveBenefitsTitle,
            style: textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.small),
          benefitRow(
            const Key('premium_active_benefit_ad_free'),
            Icons.block_rounded,
            colors.orange,
            l10n.premiumActiveBenefitAdFree,
          ),
          benefitRow(
            const Key('premium_active_benefit_instant'),
            Icons.bolt_rounded,
            colors.sage,
            l10n.premiumActiveBenefitInstantAccess,
          ),
          benefitRow(
            const Key('premium_active_benefit_new_features'),
            Icons.auto_awesome_rounded,
            colors.lavender,
            l10n.premiumActiveBenefitNewFeatures,
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipDetailsCard(
    AppLocalizations l10n,
    RevenueCatState rcState,
  ) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;
    final textTheme = Theme.of(context).textTheme;

    final details = PremiumSubscriptionDetails.fromCustomerInfo(
      rcState.customerInfo,
      packages: rcState.availablePackages,
    );

    final rows = <Widget>[];
    void addRow(String key, String label, String value) {
      if (rows.isNotEmpty) {
        rows.add(Divider(height: 1, color: colors.cardBorder));
      }
      rows.add(
        Padding(
          key: Key('premium_detail_$key'),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              SizedBox(width: spacing.small),
              Flexible(
                child: Text(
                  value,
                  key: Key('premium_detail_${key}_value'),
                  textAlign: TextAlign.end,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (details != null) {
      final planLabel = switch (details.tier) {
        PremiumPlanTier.monthly => l10n.premiumPlanMonthly,
        PremiumPlanTier.threeMonths => l10n.premiumPlanThreeMonths,
        PremiumPlanTier.sixMonths => l10n.premiumPlanSixMonths,
        PremiumPlanTier.other || null => null,
      };
      if (planLabel != null) {
        addRow('plan', l10n.premiumDetailPlan, planLabel);
      }

      final statusLabel = switch (details.status) {
        PremiumSubscriptionStatus.activeRenewing =>
          l10n.premiumStatusActiveRenewing,
        PremiumSubscriptionStatus.trial => l10n.premiumStatusTrial,
        PremiumSubscriptionStatus.cancelled => l10n.premiumStatusCancelled,
        PremiumSubscriptionStatus.nonRenewing => l10n.premiumStatusNonRenewing,
        PremiumSubscriptionStatus.billingIssue =>
          l10n.premiumStatusBillingIssue,
      };
      addRow('status', l10n.premiumDetailStatus, statusLabel);

      final expiration = details.expirationDate;
      if (expiration != null) {
        final formatted = _formatDisplayDate(context, expiration);
        if (details.willRenew) {
          addRow('renewal_date', l10n.premiumDetailNextRenewal, formatted);
        } else {
          addRow('access_until', l10n.premiumDetailAccessUntil, formatted);
        }
      }

      final price = details.renewalPriceString;
      if (price != null) {
        addRow('renewal_price', l10n.premiumDetailRenewalPrice, price);
      }
    }

    final showPartialNote = details == null || details.hasMissingFields;

    return MeowoirsCard(
      key: const Key('premium_membership_details_card'),
      shape: shapes.mediumShape,
      padding: EdgeInsets.fromLTRB(
        spacing.medium,
        spacing.medium,
        spacing.medium,
        spacing.small + 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.premiumMembershipTitle,
            style: textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.small),
          ...rows,
          if (showPartialNote) ...[
            SizedBox(height: spacing.small),
            Text(
              l10n.premiumDetailsPartial,
              key: const Key('premium_details_partial_note'),
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDisplayDate(BuildContext context, DateTime date) {
    final localeTag = Localizations.localeOf(context).toString();
    try {
      return DateFormat.yMMMMd(localeTag).format(date);
    } catch (_) {
      try {
        return DateFormat.yMMMMd().format(date);
      } catch (_) {
        final d = date.day.toString().padLeft(2, '0');
        final m = date.month.toString().padLeft(2, '0');
        return '$d.$m.${date.year}';
      }
    }
  }

  Widget _buildActivePrimaryActions(
    AppLocalizations l10n,
    RevenueCatState rcState,
  ) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            key: const Key('premium_active_manage_button'),
            onPressed: () => _handleManageSubscription(rcState.customerInfo),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.orange,
              side: BorderSide(color: colors.orange, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: shapes.mediumRadius),
            ),
            icon: const Icon(Icons.manage_accounts_rounded, size: 20),
            label: Text(
              l10n.premiumManageSubscription,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            key: const Key('premium_active_return_button'),
            onPressed: _handleClose,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.sage,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: shapes.mediumRadius),
            ),
            child: Text(
              l10n.premiumActiveReturnCta,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitsSection(AppLocalizations l10n) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;

    return Column(
      key: const Key('premium_benefits_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.premiumBenefitsTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: spacing.small + 4),
        _buildBenefitCard(
          icon: Icons.block_rounded,
          iconColor: colors.orange,
          containerColor: colors.accentOrangeContainer,
          title: l10n.premiumBenefitAdFreeTitle,
          description: l10n.premiumBenefitAdFreeDesc,
        ),
        SizedBox(height: spacing.small),
        _buildBenefitCard(
          icon: Icons.bolt_rounded,
          iconColor: colors.sage,
          containerColor: colors.accentSageContainer,
          title: l10n.premiumBenefitImmediateTitle,
          description: l10n.premiumBenefitImmediateDesc,
        ),
        SizedBox(height: spacing.small),
        _buildBenefitCard(
          icon: Icons.auto_awesome_mosaic_rounded,
          iconColor: colors.lavender,
          containerColor: colors.accentLavenderContainer,
          title: l10n.premiumBenefitCollageTitle,
          description: l10n.premiumBenefitCollageDesc,
        ),
      ],
    );
  }

  Widget _buildBenefitCard({
    required IconData icon,
    required Color iconColor,
    required Color containerColor,
    required String title,
    required String description,
  }) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;

    return MeowoirsCard(
      padding: EdgeInsets.all(spacing.medium),
      shape: shapes.mediumShape,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: shapes.smallRadius,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          SizedBox(width: spacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSection(
    AppLocalizations l10n,
    RevenueCatState rcState,
    List<Package> packages,
    Package? selectedPkg,
  ) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;

    final isLoading =
        rcState.initializationStatus ==
            RevenueCatInitializationStatus.initializing ||
        _isRefreshingOfferings;

    if (isLoading && packages.isEmpty) {
      return MeowoirsCard(
        key: const Key('premium_offerings_loading'),
        padding: EdgeInsets.all(spacing.large),
        shape: shapes.mediumShape,
        child: Column(
          children: [
            CircularProgressIndicator(color: colors.orange),
            SizedBox(height: spacing.medium),
            Text(
              l10n.premiumOfferingsLoading,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (packages.isEmpty) {
      return MeowoirsCard(
        key: const Key('premium_offerings_unavailable_card'),
        padding: EdgeInsets.all(spacing.medium + 2),
        shape: shapes.mediumShape,
        child: Column(
          children: [
            Icon(Icons.storefront_outlined, color: colors.orange, size: 30),
            SizedBox(height: spacing.small),
            Text(
              l10n.premiumOfferingsUnavailable,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.medium),
            OutlinedButton.icon(
              key: const Key('premium_retry_offerings_button'),
              onPressed: rcState.isInitialized ? _handleRefreshOfferings : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.orange,
                side: BorderSide(color: colors.orange),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.actionRetry),
            ),
          ],
        ),
      );
    }

    final selectedTrialDays = selectedPkg != null
        ? PremiumPackageHelper.eligibleFreeTrialDays(selectedPkg)
        : null;

    final isPreviewCatalogActive =
        packages.isNotEmpty && StoreKitPreviewCatalog.isPreviewPackage(packages.first);

    return Column(
      key: const Key('premium_pricing_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPreviewCatalogActive && !widget.captureMode)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              key: const Key('premium_storekit_preview_banner'),
              children: [
                Icon(Icons.science_outlined, size: 15, color: colors.orange),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.premiumStorekitPreviewBadge,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Text(
          l10n.premiumChoosePlanTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: spacing.small + 4),
        for (final pkg in packages) ...[
          KeyedSubtree(
            key: widget.captureMode && identical(pkg, packages.first)
                ? _captureFirstCardKey
                : null,
            child: _buildPackageCard(
              l10n: l10n,
              package: pkg,
              isSelected: selectedPkg?.identifier == pkg.identifier,
              isEnabled: !rcState.isBusy,
              onTap: () {
                setState(() {
                  _selectedPackageId = pkg.identifier;
                });
              },
            ),
          ),
          SizedBox(height: spacing.small + 2),
        ],
        if (selectedPkg != null && selectedTrialDays != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.premiumTrialDisclosure(
                selectedTrialDays,
                selectedPkg.storeProduct.priceString,
                _renewalPeriodLabel(l10n, selectedPkg),
              ),
              key: const Key('premium_trial_billing_detail'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.orange,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        Text(
          _autoRenewNotice(l10n),
          key: const Key('premium_renewal_notice'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.textSecondary,
            height: 1.45,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Store-specific auto-renew disclosure. The app ships through Google Play;
  /// the generic store wording is kept for iOS builds.
  String _autoRenewNotice(AppLocalizations l10n) {
    final platform =
        widget.platformOverride ?? RevenueCatConfig.currentPlatform();
    return platform == RevenueCatPlatform.ios
        ? l10n.premiumRenewalNotice
        : l10n.premiumAutoRenewNoticeGooglePlay;
  }

  String _renewalPeriodLabel(AppLocalizations l10n, Package package) {
    return switch (PremiumPackageHelper.tierForPackage(package)) {
      PremiumPlanTier.monthly => l10n.premiumRenewalPeriodMonthly,
      PremiumPlanTier.threeMonths => l10n.premiumRenewalPeriodThreeMonths,
      PremiumPlanTier.sixMonths => l10n.premiumRenewalPeriodSixMonths,
      PremiumPlanTier.other => package.storeProduct.description,
    };
  }

  Widget _buildPackageCard({
    required AppLocalizations l10n,
    required Package package,
    required bool isSelected,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;

    final tier = PremiumPackageHelper.tierForPackage(package);
    final title = switch (tier) {
      PremiumPlanTier.monthly => l10n.premiumPlanMonthly,
      PremiumPlanTier.threeMonths => l10n.premiumPlanThreeMonths,
      PremiumPlanTier.sixMonths => l10n.premiumPlanSixMonths,
      PremiumPlanTier.other => package.storeProduct.title,
    };
    final billingSubtitle = switch (tier) {
      PremiumPlanTier.monthly => l10n.premiumBillingMonthly,
      PremiumPlanTier.threeMonths => l10n.premiumBillingThreeMonths,
      PremiumPlanTier.sixMonths => l10n.premiumBillingSixMonths,
      PremiumPlanTier.other => package.storeProduct.description,
    };
    final trialDays = PremiumPackageHelper.eligibleFreeTrialDays(package);
    final priceText = package.storeProduct.priceString;

    return Semantics(
      selected: isSelected,
      button: true,
      enabled: isEnabled,
      label: '$title, $priceText',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('premium_package_${package.identifier}'),
          onTap: isEnabled ? onTap : null,
          borderRadius: shapes.mediumRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 68),
            padding: EdgeInsets.all(spacing.medium),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.accentOrangeContainer.withValues(alpha: 0.55)
                  : colors.cardBackground,
              borderRadius: shapes.mediumRadius,
              border: Border.all(
                color: isSelected ? colors.orange : colors.cardBorder,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected ? colors.orange : colors.textTertiary,
                  size: 22,
                ),
                SizedBox(width: spacing.small + 4),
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
                            title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (trialDays != null)
                            Container(
                              key: Key(
                                'premium_trial_badge_${package.identifier}',
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accentOrangeContainer,
                                borderRadius: shapes.smallRadius,
                                border: Border.all(color: colors.orange),
                              ),
                              child: Text(
                                l10n.premiumTrialBadge(trialDays),
                                style: TextStyle(
                                  color: colors.orange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        billingSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.small),
                Text(
                  priceText,
                  key: Key('premium_price_${package.identifier}'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackBanner(String message, _PaywallFeedbackKind kind) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    final accentColor = switch (kind) {
      _PaywallFeedbackKind.success => colors.sage,
      _PaywallFeedbackKind.error => colors.error,
      _PaywallFeedbackKind.pending ||
      _PaywallFeedbackKind.warning => colors.orange,
      _PaywallFeedbackKind.info => colors.textSecondary,
    };
    final bgColor = switch (kind) {
      _PaywallFeedbackKind.success => colors.accentSageContainer,
      _PaywallFeedbackKind.error => colors.error.withValues(alpha: 0.12),
      _PaywallFeedbackKind.pending ||
      _PaywallFeedbackKind.warning => colors.accentOrangeContainer,
      _PaywallFeedbackKind.info => colors.surfaceContainer,
    };
    final icon = switch (kind) {
      _PaywallFeedbackKind.success => Icons.check_circle_rounded,
      _PaywallFeedbackKind.error => Icons.error_outline_rounded,
      _PaywallFeedbackKind.pending => Icons.hourglass_top_rounded,
      _PaywallFeedbackKind.warning ||
      _PaywallFeedbackKind.info => Icons.info_outline_rounded,
    };

    return Container(
      key: const Key('premium_outcome_banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: shapes.mediumRadius,
        border: Border.all(color: accentColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection(
    AppLocalizations l10n,
    RevenueCatState rcState,
    Package? selectedPkg,
  ) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    final trialDays = selectedPkg != null
        ? PremiumPackageHelper.eligibleFreeTrialDays(selectedPkg)
        : null;
    final ctaLabel = selectedPkg == null
        ? l10n.premiumCtaSubscribeFallback
        : (trialDays != null
              ? l10n.premiumCtaStartTrial(trialDays)
              : l10n.premiumCtaSubscribe(selectedPkg.storeProduct.priceString));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!rcState.isPremiumActive) ...[
          SizedBox(
            height: 54,
            child: ElevatedButton(
              key: const Key('premium_purchase_cta_button'),
              onPressed: (rcState.isBusy || selectedPkg == null)
                  ? null
                  : () => _handlePurchase(l10n, selectedPkg),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.orange,
                foregroundColor: Colors.white,
                disabledBackgroundColor: colors.surfaceContainerHigh,
                disabledForegroundColor: colors.textTertiary,
                shape: RoundedRectangleBorder(
                  borderRadius: shapes.mediumRadius,
                ),
                elevation: 2,
              ),
              child: rcState.isBusy
                  ? const SizedBox(
                      key: Key('premium_purchase_loading_indicator'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      ctaLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            TextButton(
              key: const Key('premium_restore_button'),
              onPressed: rcState.isBusy ? null : () => _handleRestore(l10n),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(
                l10n.premiumRestorePurchases,
                style: TextStyle(
                  color: colors.orange,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!rcState.isPremiumActive)
              TextButton(
                key: const Key('premium_manage_subscription_button'),
                onPressed: () =>
                    _handleManageSubscription(rcState.customerInfo),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  l10n.premiumManageSubscription,
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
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
              key: const Key('premium_terms_link_button'),
              onPressed: () => LegalDocumentViewerDialog.show(
                context,
                LegalDocument.termsOfService,
              ),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(
                l10n.settingsTermsOfService,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            KeyedSubtree(
              key: widget.captureMode ? _capturePrivacyKey : null,
              child: TextButton(
                key: const Key('premium_privacy_link_button'),
                onPressed: () => LegalDocumentViewerDialog.show(
                  context,
                  LegalDocument.privacyPolicy,
                ),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  l10n.settingsPrivacyPolicy,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTransparencySection(AppLocalizations l10n) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;
    final spacing = context.meowoirsSpacing;

    return MeowoirsCard(
      key: const Key('premium_transparency_card'),
      padding: EdgeInsets.all(spacing.medium),
      shape: shapes.mediumShape,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: colors.sage, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.premiumTransparencyNotice,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

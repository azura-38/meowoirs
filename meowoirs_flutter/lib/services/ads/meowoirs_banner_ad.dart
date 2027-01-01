import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/theme/meowoirs_theme.dart';
import 'ad_manager.dart';

/// High-performance, lifecycle-aware Banner Ad component for Meowoirs.
/// Owns an independent [BannerAd] instance (strict 1:1 [BannerAd] <-> [AdWidget]
/// mapping) while coordinating readiness, UMP privacy refreshes, and consent
/// revocation through [AdManager].
/// Collapses cleanly to 0 height when loading, unready, or on failure (never showing fake ads).
/// Direct parity with MeowoirsBannerAd.kt.
class MeowoirsBannerAd extends StatefulWidget {
  const MeowoirsBannerAd({super.key});

  @override
  State<MeowoirsBannerAd> createState() => _MeowoirsBannerAdState();
}

class _MeowoirsBannerAdState extends State<MeowoirsBannerAd> {
  BannerAd? _mountedBannerAd;
  BannerAd? _loadingBannerAd;
  final List<BannerAd> _pendingDisposeAds = <BannerAd>[];

  bool _isLoading = false;
  int _localRequestGen = 0;
  int _retryAttempt = 0;
  Timer? _retryTimer;
  int _lastHandledInvalidation = 0;

  @override
  void initState() {
    super.initState();
    AdManager.instance.registerBannerWidget();
    _lastHandledInvalidation =
        AdManager.instance.bannerCacheInvalidationNotifier.value;
    AdManager.instance.bannerReadinessNotifier.addListener(
      _handleReadinessChanged,
    );
    AdManager.instance.bannerCacheInvalidationNotifier.addListener(
      _handleCacheInvalidation,
    );

    // Defer UI demand registration and ad creation until after the build phase
    // so notifier mutations never occur during initState()/build().
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AdManager.instance.requestBannerLoadFromWidget();
      if (AdManager.instance.canLoadBannerAds) {
        _loadBannerAd();
      }
    });
  }

  void _handleReadinessChanged() {
    if (!mounted) return;
    if (AdManager.instance.canLoadBannerAds) {
      if (_mountedBannerAd == null && !_isLoading) {
        _loadBannerAd();
      }
    } else {
      _unmountAndDeferDispose(countAsDispose: true, reloadAfterUnmount: false);
    }
  }

  void _handleCacheInvalidation() {
    final current = AdManager.instance.bannerCacheInvalidationNotifier.value;
    if (current == _lastHandledInvalidation) return;
    _lastHandledInvalidation = current;
    if (!mounted) return;
    _unmountAndDeferDispose(
      countAsDispose: true,
      reloadAfterUnmount: AdManager.instance.canLoadBannerAds,
    );
  }

  void _disposeAdImmediately(Ad ad) {
    try {
      ad.dispose();
    } catch (_) {}
  }

  void _flushPendingDisposals() {
    if (_pendingDisposeAds.isEmpty) return;
    final toDispose = List<BannerAd>.from(_pendingDisposeAds);
    _pendingDisposeAds.clear();
    for (final ad in toDispose) {
      _disposeAdImmediately(ad);
    }
  }

  void _unmountAndDeferDispose({
    required bool countAsDispose,
    required bool reloadAfterUnmount,
  }) {
    _localRequestGen++;
    _retryTimer?.cancel();
    _retryTimer = null;
    _isLoading = false;
    _retryAttempt = 0;

    if (_loadingBannerAd != null) {
      _disposeAdImmediately(_loadingBannerAd!);
      _loadingBannerAd = null;
    }

    if (_mountedBannerAd != null) {
      final oldAd = _mountedBannerAd!;
      _pendingDisposeAds.add(oldAd);
      setState(() {
        _mountedBannerAd = null;
      });
      AdManager.instance.reportBannerSlotUnloaded(
        wasLoaded: true,
        countAsDispose: countAsDispose,
      );
      // Dispose old BannerAd strictly after the next frame unmounts AdWidget.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _flushPendingDisposals();
        if (reloadAfterUnmount &&
            mounted &&
            AdManager.instance.canLoadBannerAds) {
          _loadBannerAd();
        }
      });
    } else if (reloadAfterUnmount &&
        mounted &&
        AdManager.instance.canLoadBannerAds) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && AdManager.instance.canLoadBannerAds) {
          _loadBannerAd();
        }
      });
    }
  }

  void _loadBannerAd() {
    if (!mounted ||
        !AdManager.instance.canLoadBannerAds ||
        _isLoading ||
        _mountedBannerAd != null) {
      return;
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _isLoading = true;
    final requestGen = ++_localRequestGen;

    if (_loadingBannerAd != null) {
      _disposeAdImmediately(_loadingBannerAd!);
      _loadingBannerAd = null;
    }

    final bannerAd = AdManager.instance.createManagedBannerAd(
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted ||
              requestGen != _localRequestGen ||
              !AdManager.instance.canLoadBannerAds) {
            if (identical(_loadingBannerAd, ad)) {
              _loadingBannerAd = null;
            }
            _disposeAdImmediately(ad);
            return;
          }
          if (identical(_mountedBannerAd, ad)) {
            _retryAttempt = 0;
            _retryTimer?.cancel();
            _retryTimer = null;
            AdManager.instance.reportBannerSlotLoaded(countSlot: false);
            return;
          }
          _loadingBannerAd = null;
          _isLoading = false;
          _retryAttempt = 0;
          _retryTimer?.cancel();
          _retryTimer = null;
          setState(() {
            _mountedBannerAd = ad as BannerAd;
          });
          AdManager.instance.reportBannerSlotLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          if (identical(_loadingBannerAd, ad)) {
            _loadingBannerAd = null;
          }
          final wasMountedAd = identical(_mountedBannerAd, ad);
          if (!wasMountedAd) {
            _disposeAdImmediately(ad);
          }
          if (!mounted || requestGen != _localRequestGen) {
            return;
          }
          _isLoading = false;
          if (wasMountedAd) {
            _unmountAndDeferDispose(
              countAsDispose: true,
              reloadAfterUnmount: false,
            );
          }

          final currentAttempt = _retryAttempt;
          if (AdManager.instance.canLoadBannerAds &&
              _retryAttempt < AdManager.bannerRetryDelays.length) {
            final delayMs = AdManager.bannerRetryDelays[_retryAttempt++];
            AdManager.instance.reportBannerSlotFailed(
              errorCode: error.code,
              errorMessage: error.message,
              retryAttempt: _retryAttempt,
            );
            _retryTimer?.cancel();
            _retryTimer = Timer(Duration(milliseconds: delayMs), () {
              if (mounted &&
                  requestGen == _localRequestGen &&
                  AdManager.instance.canLoadBannerAds) {
                _loadBannerAd();
              }
            });
          } else {
            AdManager.instance.reportBannerSlotFailed(
              errorCode: error.code,
              errorMessage: error.message,
              retryAttempt: currentAttempt,
            );
          }
        },
      ),
    );

    _loadingBannerAd = bannerAd;
    try {
      final loadFuture = bannerAd.load();
      unawaited(loadFuture.catchError((_) {}));
    } catch (e) {
      if (identical(_loadingBannerAd, bannerAd)) {
        _loadingBannerAd = null;
      }
      _isLoading = false;
      _disposeAdImmediately(bannerAd);
      if (mounted && requestGen == _localRequestGen) {
        AdManager.instance.reportBannerSlotFailed(
          errorCode: -1,
          errorMessage: e.toString(),
          retryAttempt: _retryAttempt,
        );
      }
    }
  }

  @override
  void dispose() {
    _localRequestGen++;
    _retryTimer?.cancel();
    _retryTimer = null;
    AdManager.instance.bannerReadinessNotifier.removeListener(
      _handleReadinessChanged,
    );
    AdManager.instance.bannerCacheInvalidationNotifier.removeListener(
      _handleCacheInvalidation,
    );
    AdManager.instance.unregisterBannerWidget();

    if (_loadingBannerAd != null) {
      _disposeAdImmediately(_loadingBannerAd!);
      _loadingBannerAd = null;
    }

    if (_mountedBannerAd != null) {
      _pendingDisposeAds.add(_mountedBannerAd!);
      _mountedBannerAd = null;
      AdManager.instance.reportBannerSlotUnloaded(
        wasLoaded: true,
        countAsDispose: true,
        deferNotifications: true,
      );
    }

    if (_pendingDisposeAds.isNotEmpty) {
      final toDispose = List<BannerAd>.from(_pendingDisposeAds);
      _pendingDisposeAds.clear();
      // Defer BannerAd.dispose() until after Flutter completes synchronous
      // unmount() of child _AdWidgetState during tree teardown.
      Future.microtask(() {
        for (final ad in toDispose) {
          _disposeAdImmediately(ad);
        }
      });
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdManager.instance.isSupportedMobilePlatform) {
      return const SizedBox.shrink();
    }

    final colors = context.meowoirsColors;
    final bannerAd = _mountedBannerAd;
    final isLoaded = bannerAd != null && AdManager.instance.canLoadBannerAds;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: isLoaded ? 58.0 : 0.0,
      width: double.infinity,
      color: colors.cream,
      child: isLoaded
          ? Center(
              child: SizedBox(
                width: bannerAd.size.width.toDouble(),
                height: bannerAd.size.height.toDouble(),
                child: KeyedSubtree(
                  key: ValueKey<int>(bannerAd.hashCode),
                  child: AdManager.instance.buildBannerAdWidget(bannerAd),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

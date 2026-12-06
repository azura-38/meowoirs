import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/theme/meowoirs_theme.dart';
import 'ad_manager.dart';

/// High-performance, lifecycle-aware Banner Ad component for Meowoirs.
/// Displays an AdMob 320x50 banner in a visually harmonious container when loaded.
/// Collapses cleanly to 0 height when loading, unready, on failure, or when
/// the user is an active Supporter Pack member (never showing fake ads).
/// Enforces strict 1:1 BannerAd-to-AdWidget ownership so two AdWidgets never
/// mount the same BannerAd instance during route transitions.
class MeowoirsBannerAd extends StatefulWidget {
  const MeowoirsBannerAd({super.key});

  @override
  State<MeowoirsBannerAd> createState() => _MeowoirsBannerAdState();
}

class _MeowoirsBannerAdState extends State<MeowoirsBannerAd> {
  final Object _ownerToken = Object();

  @override
  void initState() {
    super.initState();
    if (!AdManager.instance.isSupporterEntitlementActive) {
      AdManager.instance.preloadBanner();
    }
  }

  @override
  void dispose() {
    AdManager.instance.releaseBannerOwner(_ownerToken);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return const SizedBox.shrink();
    }

    final colors = context.meowoirsColors;

    return ValueListenableBuilder<bool>(
      valueListenable: AdManager.instance.supporterEntitlementNotifier,
      builder: (context, isSupporter, _) {
        if (isSupporter) {
          AdManager.instance.releaseBannerOwner(_ownerToken);
          return const SizedBox.shrink();
        }

        return ValueListenableBuilder<BannerState>(
          valueListenable: AdManager.instance.bannerStateNotifier,
          builder: (context, state, _) {
            final bannerAd = AdManager.instance.activeBannerAd;
            final canOwn = bannerAd != null &&
                state == BannerState.loaded &&
                AdManager.instance.claimBannerOwner(_ownerToken);
            final isLoaded = canOwn && bannerAd != null;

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
                          key: ValueKey<int>(
                            Object.hash(bannerAd.hashCode, _ownerToken.hashCode),
                          ),
                          child: AdWidget(ad: bannerAd),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/database_provider.dart';
import '../../features/cats/add_cat_screen.dart';
import '../../features/cats/cat_detail_screen.dart';
import '../../features/cats/cats_screen.dart';
import '../../features/collage/collage_screen.dart';
import '../../features/collage/showcase/collage_studio_showcase_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/legal/legal_consent_gate_screen.dart';
import '../../features/memories/add_memory_screen.dart';
import '../../features/memories/memories_screen.dart';
import '../../features/memories/memory_detail_screen.dart';
import '../../features/my_story/my_story_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../config/preview_screenshot_config.dart';
import '../../features/premium/premium_paywall_screen.dart';
import '../../features/profile/coming_soon_screen.dart';
import '../../features/profile/limanex_apps_showcase_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../services/ads/ad_manager.dart';
import '../../widgets/main_scaffold.dart';

void _safePop(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

/// Helper to refresh GoRouter whenever any observed preference stream emits.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(
    Stream<dynamic> stream, [
    List<Stream<dynamic>> additionalStreams = const [],
  ]) {
    notifyListeners();
    for (final s in [stream, ...additionalStreams]) {
      _subscriptions.add(
        s.asBroadcastStream().listen((_) => notifyListeners()),
      );
    }
  }

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(preferencesRepositoryProvider);
  final requiredLegalVersion = ref.watch(requiredLegalVersionProvider);

  final refreshListenable = GoRouterRefreshStream(
    prefs.onboardingCompletedStream,
    [prefs.acceptedLegalVersionStream, prefs.legalConsentRecordStream],
  );
  ref.onDispose(refreshListenable.dispose);

  final initialOnboardingCompleted = prefs.isOnboardingCompleted();
  final initialHasLegalConsent = prefs.hasAcceptedRequiredLegalVersion(
    requiredLegalVersion,
  );
  final initialLocation = PreviewScreenshotConfig.isPaywallCaptureMode
      ? '/premium'
      : (!initialOnboardingCompleted
            ? '/onboarding'
            : (!initialHasLegalConsent ? '/legal_consent' : '/'));

  final router = GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final isOnboardingCompleted = prefs.isOnboardingCompleted();
      final hasLegalConsent = prefs.hasAcceptedRequiredLegalVersion(
        requiredLegalVersion,
      );
      final isOnboardingRoute = state.matchedLocation == '/onboarding';
      final isLegalConsentRoute = state.matchedLocation == '/legal_consent';

      // Fresh installation or incomplete onboarding:
      // OnboardingPage4 is the canonical legal consent step before app entry.
      if (!isOnboardingCompleted) {
        return isOnboardingRoute ? null : '/onboarding';
      }

      // Existing onboarded user whose required Legal Version is missing or outdated:
      // Block all routes on the standalone LegalConsentGateScreen.
      if (!hasLegalConsent) {
        return isLegalConsentRoute ? null : '/legal_consent';
      }

      if (isOnboardingRoute || isLegalConsentRoute) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/legal_consent',
        builder: (context, state) => const LegalConsentGateScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(
          onOnboardingFinished: () {
            context.go('/');
          },
        ),
      ),

      // Main 4 Top-level Tabs wrapped in StatefulShellRoute to preserve tab states
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(
            navigationShell: navigationShell,
            currentLocation: state.matchedLocation,
            child: navigationShell,
          );
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Branch 1: Cats
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cats',
                builder: (context, state) => CatsScreen(
                  onNavigateToAddCat: () => context.push('/add_cat'),
                  onNavigateToCatDetail: (catId) =>
                      context.push('/cat_detail/$catId'),
                ),
              ),
            ],
          ),
          // Branch 2: Memories
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/memories',
                builder: (context, state) => MemoriesScreen(
                  onNavigateToCatDetail: (catId) =>
                      context.push('/cat_detail/$catId'),
                  onNavigateToMemoryDetail: (memId) =>
                      context.push('/memory_detail/$memId'),
                  onNavigateToAddMemory: (catId) {
                    if (catId != null) {
                      context.push('/add_memory?catId=$catId');
                    } else {
                      context.push('/add_memory');
                    }
                  },
                ),
              ),
            ],
          ),
          // Branch 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => ProfileScreen(
                  onNavigateToSettings: () => context.push('/settings'),
                  onNavigateToMyStory: () => context.push('/story'),
                  onNavigateToAddCat: () => context.push('/cats/add'),
                  onNavigateToCatDetail: (catId) =>
                      context.push('/cats/$catId'),
                  onNavigateToOtherApps: () => context.push('/other_apps'),
                  onNavigateToComingSoon: () => context.push('/coming_soon'),
                  onNavigateToCollage: () => context.push('/collage'),
                  onNavigateToPremium: () => context.push('/premium'),
                ),
              ),
            ],
          ),
        ],
      ),

      // Redirect for /home
      GoRoute(path: '/home', redirect: (_, __) => '/'),

      // Detail and Feature routes
      GoRoute(
        path: '/cats/add',
        builder: (context, state) {
          final catId = state.uri.queryParameters['catId'];
          return AddCatScreen(catId: catId, onBack: () => _safePop(context));
        },
      ),
      GoRoute(
        path: '/cats/:catId',
        builder: (context, state) {
          final catId = state.pathParameters['catId'] ?? '';
          return CatDetailScreen(
            catId: catId,
            onBack: () => _safePop(context),
            onNavigateToEditCat: (id) => context.push('/add_cat?catId=$id'),
            onNavigateToAddMemory: (id) =>
                context.push('/add_memory?catId=$id'),
            onNavigateToMemoryDetail: (id) =>
                context.push('/memory_detail/$id'),
          );
        },
      ),
      GoRoute(
        path: '/memories/add',
        builder: (context, state) {
          final catId = state.uri.queryParameters['catId'];
          final memoryId = state.uri.queryParameters['memoryId'];
          return AddMemoryScreen(
            initialCatId: catId,
            memoryId: memoryId,
            onBack: () => _safePop(context),
            onNavigateToAddCat: () => context.push('/cats/add'),
          );
        },
      ),
      GoRoute(
        path: '/memories/:memoryId',
        builder: (context, state) {
          final memoryId = state.pathParameters['memoryId'] ?? '';
          return MemoryDetailScreen(
            memoryId: memoryId,
            onBack: () => _safePop(context),
            onNavigateToEditMemory: (id) =>
                context.push('/memories/add?memoryId=$id'),
            onNavigateToCatDetail: (catId) => context.push('/cats/$catId'),
          );
        },
      ),
      GoRoute(
        path: '/story',
        builder: (context, state) => MyStoryScreen(
          onNavigateToCats: () => context.go('/cats'),
          onNavigateToCatDetail: (catId) => context.push('/cats/$catId'),
          onNavigateToAddMemory: () => context.push('/memories/add'),
          onNavigateToAddCat: () => context.push('/cats/add'),
          onBack: () => _safePop(context),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) =>
            SettingsScreen(onBack: () => _safePop(context)),
      ),
      GoRoute(
        path: '/other_apps',
        builder: (context, state) =>
            LimanexAppsShowcaseScreen(onBack: () => _safePop(context)),
      ),
      GoRoute(
        path: '/coming_soon',
        builder: (context, state) =>
            ComingSoonScreen(onBack: () => _safePop(context)),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => PremiumPaywallScreen(
          onBack: () => _safePop(context),
          // Internal-test screenshot capture only (null in production):
          // preselects the plan and frames the pricing cards cleanly.
          initialSelectedPackageId:
              PreviewScreenshotConfig.initialSelectedPackageId,
          initialScrollOffset: PreviewScreenshotConfig.isPaywallCaptureMode
              ? PreviewScreenshotConfig.paywallScrollOffset
              : null,
        ),
      ),
      GoRoute(
        path: '/collage',
        builder: (context, state) {
          final collageId = state.uri.queryParameters['collageId'];
          final initialEditorStateJson = state.extra is String
              ? state.extra as String
              : null;
          final openEditorDirectly =
              (collageId != null && collageId.trim().isNotEmpty) ||
              (initialEditorStateJson != null &&
                  initialEditorStateJson.trim().isNotEmpty) ||
              state.uri.queryParameters['mode'] == 'editor';
          if (openEditorDirectly) {
            return CollageScreen(
              collageId: collageId,
              initialEditorStateJson: initialEditorStateJson,
            );
          }
          return const CollageStudioShowcaseScreen();
        },
        routes: [
          GoRoute(
            path: 'studio',
            builder: (context, state) =>
                const CollageStudioShowcaseScreen(),
          ),
          GoRoute(
            path: 'editor',
            builder: (context, state) => CollageScreen(
              collageId: state.uri.queryParameters['collageId'],
              initialEditorStateJson: state.extra is String
                  ? state.extra as String
                  : null,
            ),
          ),
          GoRoute(
            path: 'saved',
            builder: (context, state) => const CollageArchiveScreen(),
          ),
          GoRoute(
            path: 'archive',
            builder: (context, state) => const CollageArchiveScreen(),
            routes: [
              GoRoute(
                path: ':collageId',
                builder: (context, state) => CollageDetailScreen(
                  collageId: state.pathParameters['collageId'] ?? '',
                ),
              ),
            ],
          ),
        ],
      ),

      // Route aliases for 100% Kotlin navigation parity
      GoRoute(path: '/my_story', redirect: (_, __) => '/story'),
      GoRoute(
        path: '/add_cat',
        redirect: (_, state) =>
            '/cats/add${state.uri.query.isNotEmpty ? "?${state.uri.query}" : ""}',
      ),
      GoRoute(
        path: '/add_memory',
        redirect: (_, state) =>
            '/memories/add${state.uri.query.isNotEmpty ? "?${state.uri.query}" : ""}',
      ),
      GoRoute(
        path: '/cat_detail/:catId',
        redirect: (_, state) => '/cats/${state.pathParameters["catId"]}',
      ),
      GoRoute(
        path: '/memory_detail/:memoryId',
        redirect: (_, state) => '/memories/${state.pathParameters["memoryId"]}',
      ),
    ],
  );

  void onRouteChanged() {
    AdManager.instance.updateActiveRoute(
      router.routerDelegate.currentConfiguration.uri.path,
    );
  }

  AdManager.instance.updateActiveRoute(initialLocation);
  router.routerDelegate.addListener(onRouteChanged);
  ref.onDispose(() {
    router.routerDelegate.removeListener(onRouteChanged);
  });

  return router;
});

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:meowoirs/services/ads/meowoirs_banner_ad.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInitStatus extends Fake implements InitializationStatus {}

class _TrackingFakeBannerAd extends Fake implements BannerAd {
  _TrackingFakeBannerAd({
    required this.id,
    required this.size,
    required this.listener,
    required this.mountedIds,
    required this.eventLog,
  });

  final int id;
  @override
  final AdSize size;
  @override
  final BannerAdListener listener;
  final Set<int> mountedIds;
  final List<String> eventLog;

  int loadCalls = 0;
  int disposeCalls = 0;
  bool isLoaded = false;
  bool isDisposed = false;

  @override
  Future<void> load() async {
    loadCalls++;
    eventLog.add('load:$id');
  }

  void completeLoad() {
    isLoaded = true;
    eventLog.add('onAdLoaded:$id');
    listener.onAdLoaded?.call(this);
  }

  void failLoad({int code = 3, String message = 'No fill'}) {
    eventLog.add('onAdFailedToLoad:$id');
    listener.onAdFailedToLoad?.call(
      this,
      LoadAdError(code, 'com.google.android.gms.ads', message, null),
    );
  }

  @override
  Future<void> dispose() async {
    if (mountedIds.contains(id)) {
      throw FlutterError(
        'BannerAd disposed before AdWidget unmounted (adId=$id)',
      );
    }
    isDisposed = true;
    disposeCalls++;
    eventLog.add('dispose:$id');
  }
}

/// Strictly mirrors `google_mobile_ads`'s `_AdWidgetState` + `AdInstanceManager`
/// invariant checks inside Flutter tests (where desktop Platform checks would
/// otherwise skip native `AdWidget` creation).
class _StrictAdWidgetMock extends StatefulWidget {
  const _StrictAdWidgetMock({
    required this.ad,
    required this.mountedIds,
    required this.eventLog,
  });

  final _TrackingFakeBannerAd ad;
  final Set<int> mountedIds;
  final List<String> eventLog;

  @override
  State<_StrictAdWidgetMock> createState() => _StrictAdWidgetMockState();
}

class _StrictAdWidgetMockState extends State<_StrictAdWidgetMock> {
  bool _alreadyMounted = false;
  bool _loadNotCalled = false;

  @override
  void initState() {
    super.initState();
    if (!widget.ad.isLoaded) {
      _loadNotCalled = true;
      return;
    }
    if (widget.ad.isDisposed) {
      throw FlutterError('AdWidget mounted with an already-disposed BannerAd');
    }
    if (widget.mountedIds.contains(widget.ad.id)) {
      _alreadyMounted = true;
      return;
    }
    widget.mountedIds.add(widget.ad.id);
    widget.eventLog.add('mount:${widget.ad.id}');
  }

  @override
  void dispose() {
    widget.mountedIds.remove(widget.ad.id);
    widget.eventLog.add('unmount:${widget.ad.id}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_alreadyMounted) {
      throw FlutterError('This AdWidget is already in the Widget tree');
    }
    if (_loadNotCalled) {
      throw FlutterError(
        'AdWidget requires Ad.load to be called before AdWidget is inserted into the tree',
      );
    }
    return SizedBox(
      key: ValueKey<String>('strict_ad_${widget.ad.id}'),
      width: widget.ad.size.width.toDouble(),
      height: widget.ad.size.height.toDouble(),
    );
  }
}

class _TrackingFakeInterstitialAd extends Fake implements InterstitialAd {
  _TrackingFakeInterstitialAd({
    this.throwSynchronously = false,
    this.throwAsynchronously = false,
  });

  final bool throwSynchronously;
  final bool throwAsynchronously;
  int showCalls = 0;
  int disposeCalls = 0;

  @override
  Future<void> show() {
    showCalls++;
    if (throwSynchronously) {
      throw StateError('Simulated synchronous InterstitialAd.show() failure');
    }
    if (throwAsynchronously) {
      return Future<void>.error(
        StateError('Simulated asynchronous InterstitialAd.show() failure'),
      );
    }
    return Future<void>.value();
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}

class _Harness {
  final List<_TrackingFakeBannerAd> createdAds = [];
  final Set<int> mountedIds = <int>{};
  final List<String> eventLog = <String>[];
  bool canRequestAds = true;
  int mobileAdsInitCalls = 0;
  int _nextId = 1;

  void configure({
    bool autoCompleteLoad = false,
    bool initialCanRequestAds = true,
  }) {
    canRequestAds = initialCanRequestAds;
    AdManager.instance.configureForTesting(
      isSupportedPlatform: true,
      isAdConfigReady: true,
      canRequestAdsFetcher: () async => canRequestAds,
      consentStatusFetcher: () async =>
          canRequestAds ? ConsentStatus.obtained : ConsentStatus.required,
      privacyOptionsStatusFetcher: () async =>
          PrivacyOptionsRequirementStatus.required,
      requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
      loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
      showPrivacyOptionsFormRunner: (onDismissed) async {
        onDismissed(null);
      },
      mobileAdsInitializer: () async {
        mobileAdsInitCalls++;
        return _FakeInitStatus();
      },
      bannerAdFactory: ({
        required String adUnitId,
        required AdSize size,
        required AdRequest request,
        required BannerAdListener listener,
      }) {
        final ad = _TrackingFakeBannerAd(
          id: _nextId++,
          size: size,
          listener: listener,
          mountedIds: mountedIds,
          eventLog: eventLog,
        );
        createdAds.add(ad);
        if (autoCompleteLoad) {
          Future.microtask(ad.completeLoad);
        }
        return ad;
      },
      adWidgetBuilder: (BannerAd ad) => _StrictAdWidgetMock(
        ad: ad as _TrackingFakeBannerAd,
        mountedIds: mountedIds,
        eventLog: eventLog,
      ),
    );
  }
}

Widget _wrapApp(Widget home, {NavigatorObserver? observer}) {
  return MaterialApp(
    theme: MeowoirsTheme.lightTheme,
    navigatorObservers: observer == null ? const [] : [observer],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AdManager adMgr;
  late _Harness harness;

  setUp(() {
    adMgr = AdManager.instance;
    adMgr.resetForTesting();
    harness = _Harness();
  });

  tearDown(() {
    adMgr.resetForTesting();
  });

  group('BannerAd 1:1 lifecycle & navigation regression suite', () {
    testWidgets(
      '1. Mounting 2 and 3 MeowoirsBannerAd widgets concurrently gives each its own BannerAd',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            const Scaffold(
              body: Column(
                children: [
                  MeowoirsBannerAd(key: ValueKey('slot_1')),
                  MeowoirsBannerAd(key: ValueKey('slot_2')),
                  MeowoirsBannerAd(key: ValueKey('slot_3')),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(harness.createdAds.length, 3);
        expect(adMgr.mountedBannerSlotCount, 3);
        final uniqueIds = harness.createdAds.map((a) => a.id).toSet();
        expect(uniqueIds.length, 3);

        for (final ad in harness.createdAds) {
          ad.completeLoad();
        }
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(_StrictAdWidgetMock), findsNWidgets(3));
        expect(harness.mountedIds, equals({1, 2, 3}));

        // Verify all 3 render at 58.0dp container height
        await tester.pump(const Duration(milliseconds: 220));
        expect(
          tester.getSize(find.byKey(const ValueKey('slot_1'))).height,
          58.0,
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('slot_2'))).height,
          58.0,
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('slot_3'))).height,
          58.0,
        );
      },
    );

    testWidgets(
      '2. Push/pop navigation (MainScaffold -> MyStory -> CatDetail -> pop -> pop) never shares BannerAd and unmounts before dispose',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Column(
                children: [
                  const MeowoirsBannerAd(key: ValueKey('main_banner')),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: const Text('My Story')),
                              body: Column(
                                children: [
                                  const MeowoirsBannerAd(
                                    key: ValueKey('story_banner'),
                                  ),
                                  Builder(
                                    builder: (storyCtx) => ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(storyCtx).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => Scaffold(
                                              appBar: AppBar(
                                                title: const Text('Cat Detail'),
                                              ),
                                              body: const MeowoirsBannerAd(
                                                key: ValueKey('cat_banner'),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Push CatDetail'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text('Push MyStory'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(harness.createdAds.length, 1);
        harness.createdAds[0].completeLoad();
        await tester.pump();
        expect(harness.mountedIds, equals({1}));

        // Push MyStoryScreen while MainScaffold banner remains mounted underneath
        await tester.tap(find.text('Push MyStory'));
        await tester.pumpAndSettle();

        expect(harness.createdAds.length, 2);
        harness.createdAds[1].completeLoad();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({1, 2}));

        // Push CatDetailScreen on top of MyStoryScreen
        await tester.tap(find.text('Push CatDetail'));
        await tester.pumpAndSettle();

        expect(harness.createdAds.length, 3);
        harness.createdAds[2].completeLoad();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({1, 2, 3}));

        // Pop CatDetailScreen: ad 3 MUST unmount BEFORE ad 3 dispose runs
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({1, 2}));
        expect(harness.createdAds[2].isDisposed, isTrue);
        final unmount3Idx = harness.eventLog.indexOf('unmount:3');
        final dispose3Idx = harness.eventLog.indexOf('dispose:3');
        expect(unmount3Idx, greaterThan(-1));
        expect(dispose3Idx, greaterThan(unmount3Idx));

        // Pop MyStoryScreen: ad 2 MUST unmount BEFORE ad 2 dispose runs
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({1}));
        expect(harness.createdAds[1].isDisposed, isTrue);
        final unmount2Idx = harness.eventLog.indexOf('unmount:2');
        final dispose2Idx = harness.eventLog.indexOf('dispose:2');
        expect(unmount2Idx, greaterThan(-1));
        expect(dispose2Idx, greaterThan(unmount2Idx));
        expect(harness.createdAds[0].isDisposed, isFalse);
      },
    );

    testWidgets(
      '3. Late onAdLoaded callback arriving after widget dispose does not call setState and disposes stale BannerAd',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: const Text('Temp')),
                          body: const MeowoirsBannerAd(
                            key: ValueKey('temp_banner'),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(harness.createdAds.length, 1);
        final loadingAd = harness.createdAds.single;
        expect(loadingAd.isLoaded, isFalse);

        // Pop the route BEFORE onAdLoaded fires
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pump();
        expect(loadingAd.isDisposed, isTrue);

        // Now deliver a late onAdLoaded callback on that stale ad
        loadingAd.completeLoad();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(loadingAd.disposeCalls, greaterThanOrEqualTo(1));
        expect(harness.mountedIds, isEmpty);
      },
    );

    testWidgets(
      '4. Push while first banner is still loading then completing both loads creates two distinct mounted ads',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Column(
                children: [
                  const MeowoirsBannerAd(key: ValueKey('base_banner')),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const Scaffold(
                              body: MeowoirsBannerAd(
                                key: ValueKey('pushed_banner'),
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text('Push'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // First ad is still loading (not loaded yet) when user pushes detail screen
        expect(harness.createdAds.length, 1);
        await tester.tap(find.text('Push'));
        await tester.pumpAndSettle();

        expect(harness.createdAds.length, 2);

        // Complete both loads in reverse order
        harness.createdAds[1].completeLoad();
        harness.createdAds[0].completeLoad();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({1, 2}));
      },
    );

    testWidgets(
      '5. UMP Privacy Options change with canRequestAds == true unmounts old AdWidgets before disposing and reloads fresh BannerAds',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            const Scaffold(
              body: Column(
                children: [
                  MeowoirsBannerAd(key: ValueKey('b1')),
                  MeowoirsBannerAd(key: ValueKey('b2')),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(harness.createdAds.length, 2);
        harness.createdAds[0].completeLoad();
        harness.createdAds[1].completeLoad();
        await tester.pump();
        expect(harness.mountedIds, equals({1, 2}));

        // User changes UMP privacy preferences and saves (canRequestAds stays true)
        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        // Pump unmount frame + postFrame disposal/reload + pump next frame
        await tester.pump();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mobileAdsInitCalls, 1);
        expect(harness.createdAds[0].isDisposed, isTrue);
        expect(harness.createdAds[1].isDisposed, isTrue);

        // Strict ordering: unmount occurred BEFORE dispose for both old ads
        expect(
          harness.eventLog.indexOf('unmount:1'),
          lessThan(harness.eventLog.indexOf('dispose:1')),
        );
        expect(
          harness.eventLog.indexOf('unmount:2'),
          lessThan(harness.eventLog.indexOf('dispose:2')),
        );

        // Fresh ads loaded cleanly for both widgets
        expect(harness.createdAds.length, 4);
        harness.createdAds[2].completeLoad();
        harness.createdAds[3].completeLoad();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, equals({3, 4}));
      },
    );

    testWidgets(
      '6. UMP consent revocation (canRequestAds == false) unmounts old AdWidgets before dispose, collapses height, and sends zero new loads',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            const Scaffold(
              body: Column(
                children: [
                  MeowoirsBannerAd(key: ValueKey('rev_1')),
                  MeowoirsBannerAd(key: ValueKey('rev_2')),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        harness.createdAds[0].completeLoad();
        harness.createdAds[1].completeLoad();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(harness.mountedIds, equals({1, 2}));
        expect(tester.getSize(find.byKey(const ValueKey('rev_1'))).height, 58.0);

        // Revoke consent in UMP Privacy Options
        harness.canRequestAds = false;
        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));

        expect(tester.takeException(), isNull);
        expect(adMgr.canRequestAds, isFalse);
        expect(harness.mountedIds, isEmpty);
        expect(harness.createdAds.length, 2); // Zero new BannerAds created
        expect(harness.createdAds[0].isDisposed, isTrue);
        expect(harness.createdAds[1].isDisposed, isTrue);
        expect(
          harness.eventLog.indexOf('unmount:1'),
          lessThan(harness.eventLog.indexOf('dispose:1')),
        );
        expect(
          harness.eventLog.indexOf('unmount:2'),
          lessThan(harness.eventLog.indexOf('dispose:2')),
        );
        expect(tester.getSize(find.byKey(const ValueKey('rev_1'))).height, 0.0);
        expect(tester.getSize(find.byKey(const ValueKey('rev_2'))).height, 0.0);
      },
    );

    testWidgets(
      '7. Widget dispose unmounts AdWidget strictly before disposing loaded BannerAd',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            const Scaffold(body: MeowoirsBannerAd(key: ValueKey('disposable'))),
          ),
        );
        await tester.pump();
        harness.createdAds.single.completeLoad();
        await tester.pump();
        expect(harness.mountedIds, equals({1}));

        // Dispose entire widget tree cleanly
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(harness.mountedIds, isEmpty);
        expect(harness.createdAds.single.isDisposed, isTrue);
        expect(
          harness.eventLog.indexOf('unmount:1'),
          lessThan(harness.eventLog.indexOf('dispose:1')),
        );
      },
    );

    testWidgets(
      '8. Mounting and disposing MeowoirsBannerAd while sibling/ancestor listens to diagnostics & bannerState does NOT mutate notifiers during build phase',
      (tester) async {
        harness.configure();
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        final capturedErrors = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          capturedErrors.add(details);
        };
        addTearDown(() => FlutterError.onError = prevOnError);

        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Column(
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: adMgr.diagnosticsRevisionNotifier,
                    builder: (_, rev, __) => Text('rev:$rev'),
                  ),
                  ValueListenableBuilder<BannerState>(
                    valueListenable: adMgr.bannerStateNotifier,
                    builder: (_, st, __) => Text('state:${st.name}'),
                  ),
                  const MeowoirsBannerAd(key: ValueKey('build_safe_banner')),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        harness.createdAds.single.completeLoad();
        await tester.pump();

        // Remove banner while listeners remain active
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Column(
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: adMgr.diagnosticsRevisionNotifier,
                    builder: (_, rev, __) => Text('rev:$rev'),
                  ),
                  ValueListenableBuilder<BannerState>(
                    valueListenable: adMgr.bannerStateNotifier,
                    builder: (_, st, __) => Text('state:${st.name}'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(capturedErrors, isEmpty);
      },
    );

    testWidgets(
      '9a. Pending InterstitialAd timer is cancelled when app moves to background',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          LaunchCounterManager.keyLaunchCount: 5,
          LaunchCounterManager.keyCurrentThreshold: 5,
          LaunchCounterManager.keyTotalLaunches: 5,
        });
        final prefs = await SharedPreferences.getInstance();
        final counter = LaunchCounterManager(prefs);

        var showCalls = 0;
        adMgr.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          mobileAdsInitializer: () async => _FakeInitStatus(),
          interstitialLoadExecutor: () =>
              adMgr.completeInterstitialLoadForTesting(success: true),
          interstitialShowExecutor: () => showCalls++,
          interstitialShowDelay: const Duration(milliseconds: 50),
        );
        adMgr.setLaunchCounterManager(counter);
        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        adMgr.checkAndShowLaunchInterstitial(currentRoute: '/');
        expect(adMgr.isInterstitialShowPending, isTrue);

        // Simulate app moving to background before the 50ms timer expires
        adMgr.didChangeAppLifecycleState(AppLifecycleState.paused);
        expect(adMgr.isInterstitialShowPending, isFalse);

        await tester.pump(const Duration(milliseconds: 100));
        expect(showCalls, 0);
      },
    );

    testWidgets(
      '9b. Synchronous & asynchronous InterstitialAd.show() failures are caught, reset pending state, and dispose the ad',
      (tester) async {
        for (final asyncFailure in [false, true]) {
          adMgr.resetForTesting();
          SharedPreferences.setMockInitialValues({
            LaunchCounterManager.keyLaunchCount: 5,
            LaunchCounterManager.keyCurrentThreshold: 5,
            LaunchCounterManager.keyTotalLaunches: 5,
          });
          final prefs = await SharedPreferences.getInstance();
          final counter = LaunchCounterManager(prefs);

          adMgr.configureForTesting(
            isSupportedPlatform: true,
            isAdConfigReady: true,
            canRequestAdsFetcher: () async => true,
            consentStatusFetcher: () async => ConsentStatus.obtained,
            privacyOptionsStatusFetcher: () async =>
                PrivacyOptionsRequirementStatus.notRequired,
            requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
            loadAndShowConsentFormRunner: (onDismissed) async =>
                onDismissed(null),
            mobileAdsInitializer: () async => _FakeInitStatus(),
            interstitialLoadExecutor: () {},
            interstitialShowDelay: const Duration(milliseconds: 20),
          );
          adMgr.setLaunchCounterManager(counter);
          await adMgr.initializeAdsIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
          );

          final fakeInterstitial = _TrackingFakeInterstitialAd(
            throwSynchronously: !asyncFailure,
            throwAsynchronously: asyncFailure,
          );
          adMgr.attachLoadedInterstitialForTesting(fakeInterstitial);

          adMgr.checkAndShowLaunchInterstitial(currentRoute: '/');
          expect(adMgr.isInterstitialShowPending, isTrue);

          await tester.pump(const Duration(milliseconds: 40));
          await tester.pump();

          expect(tester.takeException(), isNull);
          expect(fakeInterstitial.showCalls, 1);
          expect(fakeInterstitial.disposeCalls, 1);
          expect(adMgr.isInterstitialShowPending, isFalse);
          expect(adMgr.isInterstitialLoaded, isFalse);
        }
      },
    );
  });
}

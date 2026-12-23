import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';
import 'package:meowoirs/collage/widgets/collage_editor.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/collage/countdown/collage_countdown.dart';
import 'package:meowoirs/features/collage/showcase/collage_studio_showcase_screen.dart';
import 'package:meowoirs/features/premium/premium_paywall_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:path/path.dart' as p;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _minimalPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a1h8AAAAASUVORK5CYII=',
);

Future<Uint8List> _solidPngBytes({int width = 320, int height = 320}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFFAF7F0),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

class _SinglePhotoPicker extends ImagePicker {
  _SinglePhotoPicker(this.path);
  final String path;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async => [XFile(path)];
}

class _FailingOfferingsRevenueCatClient implements RevenueCatClient {
  bool _configured = false;

  CustomerInfo _freeInfo() => CustomerInfo(
    const EntitlementInfos(<String, EntitlementInfo>{}, <String, EntitlementInfo>{}),
    const <String, String?>{},
    const <String>[],
    const <String>[],
    const <StoreTransaction>[],
    '2026-01-01T00:00:00Z',
    'test-free-user',
    const <String, String?>{},
    '2026-12-22T10:00:00Z',
  );

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    _configured = true;
  }

  @override
  Future<bool> isConfigured() async => _configured;

  @override
  Future<void> setLogLevel(LogLevel level) async {}

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}

  @override
  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}

  @override
  Future<CustomerInfo> getCustomerInfo() async => _freeInfo();

  @override
  Future<Offerings> getOfferings() async {
    throw Exception('Offerings unavailable in offline test');
  }

  @override
  Future<PurchaseResult> purchasePackage(Package package) async =>
      throw Exception('Purchase unavailable');

  @override
  Future<CustomerInfo> restorePurchases() async => _freeInfo();
}

class _LiveEntitlementNotifier extends Notifier<PremiumEntitlementState> {
  @override
  PremiumEntitlementState build() => PremiumEntitlementState.premium;

  void setEntitlement(PremiumEntitlementState next) {
    state = next;
  }
}

final _liveEntitlementProvider =
    NotifierProvider<_LiveEntitlementNotifier, PremiumEntitlementState>(
      _LiveEntitlementNotifier.new,
    );

class _TestEnv {
  _TestEnv({
    required this.root,
    required this.docs,
    required this.db,
    required this.prefsRepo,
    required this.mainRepo,
    required this.collageRepo,
  });

  final Directory root;
  final Directory docs;
  final MeowoirsDatabase db;
  final PreferencesRepository prefsRepo;
  final DriftMeowoirsRepository mainRepo;
  final CollageRepository collageRepo;

  Future<String> writeSamplePhoto(String name) async {
    final file = File(p.join(docs.path, 'meowoirs_photos', name));
    await file.writeAsBytes(_minimalPng);
    return file.path;
  }

  Future<void> dispose() async {
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    await db.close();
    prefsRepo.dispose();
    if (root.existsSync()) {
      try {
        await root.delete(recursive: true);
      } catch (_) {}
    }
  }
}

Future<_TestEnv> _createEnv() async {
  final root = await Directory.systemTemp.createTemp('meowoirs_redesign_');
  final docs = Directory(p.join(root.path, 'docs'));
  await Directory(p.join(docs.path, 'meowoirs_photos')).create(recursive: true);
  await Directory(p.join(docs.path, 'collages')).create(recursive: true);
  LocalPhotoStorage.setCachedDocumentsDirForTesting(docs);

  SharedPreferences.setMockInitialValues(<String, Object>{
    'onboarding_completed': true,
    'accepted_legal_version': '1.2',
    'accepted_privacy_policy_version': '1.2',
    'accepted_terms_version': '1.2',
    'accepted_legal_at': '2026-12-22T09:00:00.000Z',
  });
  final prefs = await SharedPreferences.getInstance();
  final prefsRepo = PreferencesRepository(prefs);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final mainRepo = DriftMeowoirsRepository(
    catDao: db.catDao,
    memoryDao: db.memoryDao,
    collageDao: db.collageDao,
    preferencesRepository: prefsRepo,
    documentsDirProvider: () async => docs,
  );
  var seq = 0;
  final collageRepo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'redesign-${seq++}',
  );
  return _TestEnv(
    root: root,
    docs: docs,
    db: db,
    prefsRepo: prefsRepo,
    mainRepo: mainRepo,
    collageRepo: collageRepo,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MEOWOIRS Collage Studio Free/Premium Redesign — All 14 Scenarios', () {
    testWidgets(
      '1. Free and Premium users both land on Collage Studio as the primary /collage entry screen',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        for (final entitlement in [
          PremiumEntitlementState.free,
          PremiumEntitlementState.premium,
        ]) {
          final container = ProviderContainer(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              repositoryProvider.overrideWithValue(env.mainRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              catsStreamProvider.overrideWith((_) => Stream.value(const [])),
              recentMemoriesStreamProvider.overrideWith(
                (_) => Stream.value(const []),
              ),
              premiumEntitlementStateProvider.overrideWithValue(entitlement),
              isPremiumProvider.overrideWithValue(
                entitlement == PremiumEntitlementState.premium,
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: Consumer(
                builder: (context, ref, _) {
                  return MaterialApp.router(
                    theme: MeowoirsTheme.lightTheme,
                    locale: const Locale('tr'),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    routerConfig: ref.watch(routerProvider),
                  );
                },
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 200));

          await tester.tap(find.byKey(const Key('home_collage_entry_button')));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 200));

          expect(
            find.byType(CollageStudioShowcaseScreen),
            findsOneWidget,
            reason: '/collage must land on Collage Studio for $entitlement',
          );
          expect(find.byType(CollageScreen), findsNothing);
          expect(find.byKey(const Key('collage_studio_title')), findsOneWidget);
          expect(
            find.byKey(const Key('collage_studio_hero_title')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('collage_studio_create_button')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('collage_studio_explore_hint')),
            findsOneWidget,
          );

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          container.dispose();
        }
      },
    );

    testWidgets(
      '2. Free user taps Kolaj Olustur on Collage Studio, enters editor, and saves a collage with mandatory branding',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        final router = GoRouter(
          initialLocation: '/collage',
          routes: [
            GoRoute(
              path: '/collage',
              builder: (_, state) => state.extra is String
                  ? CollageScreen(
                      initialEditorStateJson: state.extra as String,
                    )
                  : const CollageStudioShowcaseScreen(),
            ),
            GoRoute(
              path: '/premium',
              builder: (_, _) =>
                  const Scaffold(key: Key('premium_paywall_probe')),
            ),
          ],
        );

        final capturedPng = (await tester.runAsync(_solidPngBytes))!;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              collageExportServiceProvider.overrideWithValue(
                CollageExportService(
                  collageRepository: env.collageRepo,
                  boundaryCapturer:
                      ({
                        required repaintBoundaryKey,
                        required targetMaxDimensionPx,
                      }) async => capturedPng,
                  random: math.Random(1),
                  brandingRenderer: CollageBrandingRenderer(
                    logoLoader: () async => null,
                  ),
                ),
              ),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
              earlyAccessClockProvider.overrideWithValue(
                () => DateTime.utc(2027, 1, 15),
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CollageStudioShowcaseScreen), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('collage_studio_create_button')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('collage_studio_create_button')));
        await tester.pumpAndSettle();

        expect(find.byType(CollageScreen), findsOneWidget);
        expect(find.byType(CollageEditor), findsOneWidget);
        expect(find.text('Meowoirs · Autumn Light'), findsOneWidget);

        await tester.tap(find.byTooltip('Save'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final saved = (await tester.runAsync(
          () => env.collageRepo.getSavedCollages(),
        ))!;
        expect(saved, hasLength(1));
        expect(
          saved.single.includeAppBranding,
          isTrue,
          reason: 'Free saved collage must enforce mandatory branding',
        );
      },
    );

    testWidgets(
      '3. Free user can replace photos in existing slots via UI and controller',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        final replacementPath = (await tester.runAsync(
          () => env.writeSamplePhoto('free_replace.png'),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        final sampleState = EditorialTemplateCatalog.byId(
          'linen-monograph',
        ).buildSampleState();
        final picker = _SinglePhotoPicker(replacementPath);
        final capturedPng = (await tester.runAsync(_solidPngBytes))!;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              collageExportServiceProvider.overrideWithValue(
                CollageExportService(
                  collageRepository: env.collageRepo,
                  boundaryCapturer:
                      ({
                        required repaintBoundaryKey,
                        required targetMaxDimensionPx,
                      }) async => capturedPng,
                  random: math.Random(1),
                  brandingRenderer: CollageBrandingRenderer(
                    logoLoader: () async => null,
                  ),
                ),
              ),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CollageScreen(
                imagePicker: picker,
                initialEditorStateJson: sampleState.serialize(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final replaceBtn = find.byKey(
          const Key('collage_free_replace_photo_button'),
        );
        expect(replaceBtn, findsOneWidget);

        await tester.tap(replaceBtn);
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.byTooltip('Save'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final saved = (await tester.runAsync(
          () => env.collageRepo.getSavedCollages(),
        ))!;
        expect(saved, hasLength(1));
        final restored = CollageState.deserialize(saved.single.editorStateJson!);
        final photos = restored.layers.whereType<PhotoLayer>().toList();
        expect(
          photos.length,
          sampleState.layers.whereType<PhotoLayer>().length,
          reason: 'Replace must preserve slot count without adding freeform layers',
        );
        expect(
          photos.first.imageUri,
          contains('meowoirs_photos'),
          reason: 'First slot photo must be replaced with the newly picked photo',
        );
      },
    );

    testWidgets(
      '4 & 5. Free user can remove sample text, cannot re-add text, and cannot edit text',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        var paywallOpenedCount = 0;
        final router = GoRouter(
          initialLocation: '/collage',
          routes: [
            GoRoute(
              path: '/collage',
              builder: (_, _) => CollageScreen(
                initialEditorStateJson: EditorialTemplateCatalog.byId(
                  'linen-monograph',
                ).buildSampleState().serialize(),
              ),
            ),
            GoRoute(
              path: '/premium',
              builder: (_, _) {
                paywallOpenedCount++;
                return Scaffold(
                  key: const Key('premium_paywall_probe'),
                  appBar: AppBar(title: const Text('Premium')),
                );
              },
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Meowoirs · Autumn Light'), findsOneWidget);

        // Open Text tab in Free mode
        await tester.tap(find.text('Text'));
        await tester.pumpAndSettle();

        // Trying to edit text opens Premium paywall
        await tester.tap(find.byKey(const Key('collage_locked_edit_text_field')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('premium_paywall_probe')), findsOneWidget);
        expect(paywallOpenedCount, 1);
        router.pop();
        await tester.pumpAndSettle();

        // Removing existing sample text succeeds
        await tester.tap(find.byKey(const Key('collage_free_remove_text_button')));
        await tester.pumpAndSettle();
        expect(find.text('Meowoirs · Autumn Light'), findsNothing);
        expect(
          find.byKey(const Key('collage_free_remove_text_button')),
          findsNothing,
        );

        // Trying to add text again is locked and opens Premium paywall
        await tester.tap(find.byKey(const Key('collage_locked_add_text_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('premium_paywall_probe')), findsOneWidget);
        expect(paywallOpenedCount, 2);
      },
    );

    test(
      '5, 6 & 7. Controller-level enforcement blocks layout, filters, text add/edit, bg, borders, stickers, shapes, layers, and undo text restoration in Free mode',
      () {
        final blockedFeatures = <CollageEditorFeature>[];
        final sampleState = EditorialTemplateCatalog.byId(
          'linen-monograph',
        ).buildSampleState();
        final controller = CollageController(
          initialState: sampleState,
          access: const CollageEditorAccess.freeLimited(),
          onLockedFeatureAttempt: blockedFeatures.add,
        );

        final firstPhoto = controller.state.layers
            .whereType<PhotoLayer>()
            .first;
        final secondPhoto = controller.state.layers
            .whereType<PhotoLayer>()
            .elementAt(1);
        final sampleText = controller.state.layers
            .whereType<TextLayer>()
            .first;
        final initialLayout = controller.state.layoutId;
        final initialAspect = controller.state.aspectRatio;
        final initialBgColor = controller.state.backgroundLayer.color;
        final initialBorderThickness =
            controller.state.border.canvasBorderThickness;

        // 5. Cannot add or edit text
        expect(controller.addTextLayer(text: 'Blocked'), isEmpty);
        controller.updateTextLayer(
          sampleText.id,
          (t) => t.copyWith(text: 'Edited', fontSize: 64),
        );
        expect(
          controller.state.layers.whereType<TextLayer>().single.text,
          sampleText.text,
        );

        // 6. Cannot switch layout or aspect ratio
        controller.switchLayout('2-split-vertical');
        controller.setAspectRatio(CollageAspectRatio.square);
        expect(controller.state.layoutId, initialLayout);
        expect(controller.state.aspectRatio, initialAspect);

        // 7. Cannot apply filters, transforms, crop, bg, border, stickers, shapes, layer ops
        controller.updatePhotoLayer(
          firstPhoto.id,
          (p) => p.copyWith(
            adjustments: const PhotoAdjustments(brightness: 1.4, contrast: 1.3),
          ),
        );
        controller.applyFilmAdjustmentsToAll(
          const PhotoAdjustments(saturation: 0.0),
        );
        controller.updatePhotoLayer(
          firstPhoto.id,
          (p) => p.copyWith(zoom: 2.5, crop: const CropInsets(top: 0.2)),
        );
        controller.swapPhotos(firstPhoto.id, secondPhoto.id);
        controller.shufflePhotoSlots();
        controller.transformLayer(firstPhoto.id, x: 0.5, y: 0.5, rotation: 45);
        controller.updateBackground(
          (bg) => bg.copyWith(color: Colors.black),
        );
        controller.updateBorderConfig(
          const BorderConfig(canvasBorderThickness: 80),
        );
        expect(
          controller.addStickerLayer(isEmoji: true, value: '🐾'),
          isEmpty,
        );
        expect(controller.addShapeLayer(ShapeKind.circle), isEmpty);
        controller.duplicateLayer(firstPhoto.id);
        controller.reorderLayer(firstPhoto.id, LayerOrderDirection.front);
        controller.updateLayerBlendMode(sampleText.id, LayerBlendMode.multiply);
        controller.deleteLayer(firstPhoto.id);

        expect(controller.state.backgroundLayer.color, initialBgColor);
        expect(
          controller.state.border.canvasBorderThickness,
          initialBorderThickness,
        );
        expect(controller.state.layers.whereType<StickerLayer>(), isEmpty);
        expect(controller.state.layers.whereType<ShapeLayer>(), isEmpty);
        expect(
          controller.state.layers.whereType<PhotoLayer>().first.zoom,
          firstPhoto.zoom,
        );
        expect(
          controller.state.layers.whereType<PhotoLayer>().first.adjustments,
          firstPhoto.adjustments,
        );
        expect(blockedFeatures, contains(CollageEditorFeature.addText));
        expect(blockedFeatures, contains(CollageEditorFeature.editText));
        expect(blockedFeatures, contains(CollageEditorFeature.switchLayout));
        expect(blockedFeatures, contains(CollageEditorFeature.photoFilters));
        expect(blockedFeatures, contains(CollageEditorFeature.photoTransform));
        expect(
          blockedFeatures,
          contains(CollageEditorFeature.backgroundControls),
        );
        expect(
          blockedFeatures,
          contains(CollageEditorFeature.framesAndBorders),
        );
        expect(
          blockedFeatures,
          contains(CollageEditorFeature.stickersAndDecorations),
        );
        expect(blockedFeatures, contains(CollageEditorFeature.layerManagement));
        expect(blockedFeatures, contains(CollageEditorFeature.photoDelete));

        // 4. Allowed: replacePhoto & removeTextLayer (and undo cannot bring text back!)
        controller.replacePhoto(
          firstPhoto.id,
          const CollagePhotoInput(uri: '/tmp/new_cat.png', label: 'New Cat'),
        );
        expect(
          controller.state.layers.whereType<PhotoLayer>().first.imageUri,
          '/tmp/new_cat.png',
        );

        expect(controller.removeTextLayer(sampleText.id), isTrue);
        expect(controller.state.layers.whereType<TextLayer>(), isEmpty);

        // Undo reverts photo replacement but NEVER re-adds removed text in Free mode
        controller.undo();
        expect(controller.state.layers.whereType<TextLayer>(), isEmpty);
      },
    );

    testWidgets(
      '8. Tapping locked editor tools opens real MEOWOIRS Premium paywall and surfaces real RevenueCat error without fake purchase',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        final rcService = RevenueCatService(
          client: _FailingOfferingsRevenueCatClient(),
          platformResolver: () => RevenueCatPlatform.ios,
          iosApiKeyOverride: 'appl_test_key',
        );
        await rcService.initialize();

        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          rcService.dispose();
          await tester.runAsync(env.dispose);
        });

        final router = GoRouter(
          initialLocation: '/collage',
          routes: [
            GoRoute(
              path: '/collage',
              builder: (_, _) => CollageScreen(
                initialEditorStateJson: EditorialTemplateCatalog.byId(
                  'linen-monograph',
                ).buildSampleState().serialize(),
              ),
            ),
            GoRoute(
              path: '/premium',
              builder: (context, _) => PremiumPaywallScreen(
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              revenueCatServiceProvider.overrideWithValue(rcService),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap locked Layout tab -> opens real PremiumPaywallScreen
        expect(find.byKey(const Key('collage_tab_lock_layout')), findsOneWidget);
        await tester.tap(find.text('Layout'));
        await tester.pumpAndSettle();

        expect(find.byType(PremiumPaywallScreen), findsOneWidget);
        // Offerings failed -> no fake premium granted
        expect(rcService.state.isPremiumActive, isFalse);
      },
    );

    test(
      '9. Free export strictly enforces mandatory MEOWOIRS branding even when includeBranding=false is passed',
      () async {
        final env = (await _createEnv());
        addTearDown(env.dispose);

        final photoPath = await env.writeSamplePhoto('brand_cat.png');
        const freeAccess = CollageEditorAccess.freeLimited();
        final created = await env.collageRepo.createCollage(
          templateId: CollageTemplateId.polaroidInspired,
          sourcePhotoUris: [photoPath],
          includeAppBranding: false, // Attempt to bypass at repository level
          editorAccess: freeAccess,
        );
        expect(
          created.includeAppBranding,
          isTrue,
          reason: 'Repository must force includeAppBranding=true for Free users',
        );

        final exportService = CollageExportService(
          collageRepository: env.collageRepo,
          random: math.Random(7),
          brandingRenderer: CollageBrandingRenderer(logoLoader: () async => null),
        );
        final rawPng = await _solidPngBytes();
        final result = await exportService.exportPngBytesForProject(
          project: created.copyWith(includeAppBranding: false),
          pngBytes: rawPng,
          editorAccess: freeAccess,
          includeBranding: false, // Attempt to bypass at export service level
          brandingCornerOverride: CollageBrandingCorner.bottomRight,
        );

        expect(result.isSuccess, isTrue);
        expect(result.brandingApplied, isTrue);
        expect(result.updatedProject!.includeAppBranding, isTrue);
        expect(result.exportedBytes, isNot(equals(rawPng)));
      },
    );

    testWidgets(
      '10 & 11. Premium user has full unlocked tools and can toggle MEOWOIRS branding preference on and off',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.premium,
              ),
              earlyAccessClockProvider.overrideWithValue(
                () => DateTime.utc(2027, 1, 15),
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 10. Zero tab locks for Premium
        expect(find.byKey(const Key('collage_tab_lock_layout')), findsNothing);
        expect(
          find.byKey(const Key('collage_tab_lock_background')),
          findsNothing,
        );
        expect(find.byKey(const Key('collage_tab_lock_border')), findsNothing);
        expect(find.byKey(const Key('collage_tab_lock_stickers')), findsNothing);
        expect(find.byKey(const Key('collage_tab_lock_canvas')), findsNothing);

        // Premium can add text, switch layout, open stickers/bg/border freely
        await tester.tap(find.text('Text'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_locked_add_text_button')),
          findsNothing,
        );
        await tester.tap(find.text('Add Text'));
        await tester.pumpAndSettle();
        expect(find.text('Meowoirs · Vol. 04'), findsWidgets);

        // 11. Premium can toggle branding on/off
        final brandingToggle = find.byKey(
          const Key('collage_editor_branding_toggle'),
        );
        expect(brandingToggle, findsOneWidget);
        expect(
          find.byKey(const Key('collage_editor_branding_locked_button')),
          findsNothing,
        );
        final initialPref = env.prefsRepo.isCollageBrandingEnabled();
        await tester.tap(brandingToggle);
        await tester.pumpAndSettle();
        expect(env.prefsRepo.isCollageBrandingEnabled(), !initialPref);

        // Export service respects Premium toggle off
        const premiumAccess = CollageEditorAccess.full();
        expect(
          premiumAccess.shouldIncludeBranding(
            premiumShowBrandingPreference: false,
          ),
          isFalse,
        );
        expect(
          premiumAccess.shouldIncludeBranding(
            premiumShowBrandingPreference: true,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      '12. Losing Premium entitlement dynamically reverts editor to Free permissions and mandatory branding',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(env.db),
            preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
            collageRepositoryProvider.overrideWithValue(env.collageRepo),
            premiumEntitlementStateProvider.overrideWith(
              (ref) => ref.watch(_liveEntitlementProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CollageScreen(
                initialEditorStateJson: EditorialTemplateCatalog.byId(
                  'linen-monograph',
                ).buildSampleState().serialize(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially Premium: interactive branding toggle, no lock icons
        expect(
          find.byKey(const Key('collage_editor_branding_toggle')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('collage_tab_lock_layout')), findsNothing);

        // Premium expires -> transitions to Free live
        container
            .read(_liveEntitlementProvider.notifier)
            .setEntitlement(PremiumEntitlementState.free);
        await tester.pumpAndSettle();

        // Immediately reverts to Free Limited Mode & locked branding
        expect(
          find.byKey(const Key('collage_editor_branding_toggle')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('collage_editor_branding_locked_button')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('collage_tab_lock_layout')), findsOneWidget);
        expect(
          find.byKey(const Key('collage_free_replace_photo_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '13. Existing saved Drift/SQLite collage projects continue opening cleanly',
      (tester) async {
        final env = (await tester.runAsync(_createEnv))!;
        final photoPath = (await tester.runAsync(
          () => env.writeSamplePhoto('existing_project.png'),
        ))!;
        final existingState = EditorialTemplateCatalog.byId(
          'linen-monograph',
        ).buildSampleState();
        final saved = (await tester.runAsync(
          () => env.collageRepo.createCollage(
            templateId: CollageTemplateId.classicGrid,
            sourcePhotoUris: [photoPath],
            editorStateJson: existingState.serialize(),
            editorAccess: const CollageEditorAccess.full(),
          ),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(env.dispose);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(env.db),
              preferencesRepositoryProvider.overrideWithValue(env.prefsRepo),
              collageRepositoryProvider.overrideWithValue(env.collageRepo),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CollageScreen(collageId: saved.id),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CollageEditor), findsOneWidget);
        expect(find.text('Meowoirs · Autumn Light'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '14. 90 days + 12 hours UTC countdown remains accurate and visible on Collage Studio',
      (tester) async {
        expect(
          CollageReleaseConfig.collageAccessDuration,
          const Duration(days: 90, hours: 12),
        );
        expect(
          CollageReleaseConfig.collageReleaseTimestampUtc,
          DateTime.utc(2026, 12, 22, 9, 0, 0),
        );
        expect(
          CollageReleaseConfig.collageUnlockTimestampUtc,
          DateTime.utc(2027, 3, 22, 21, 0, 0),
        );
        expect(
          CollageCountdownCalculator.remainingFromUtc(
            DateTime.utc(2026, 12, 22, 9, 0, 0),
          ),
          const Duration(days: 90, hours: 12),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageStudioShowcaseScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('collage_gallery_countdown')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_gallery_countdown')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('collage_gallery_access_hint')),
          findsOneWidget,
        );
      },
    );
  });
}

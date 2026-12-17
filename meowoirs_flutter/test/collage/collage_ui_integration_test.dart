import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/route_ui_policy.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:path/path.dart' as p;

class _FakeImagePicker extends ImagePicker {
  List<XFile> files = const <XFile>[];
  bool throwPermissionError = false;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    if (throwPermissionError) throw Exception('permission denied');
    return files;
  }
}

class _Harness {
  _Harness(this.root, this.db, this.repo);

  final Directory root;
  final MeowoirsDatabase db;
  final CollageRepository repo;
  Directory get docs => Directory(p.join(root.path, 'docs'));
  Directory get managedPhotos =>
      Directory(p.join(docs.path, 'meowoirs_photos'));

  Widget app({
    required Widget home,
    required FeatureAccessEvaluation evaluation,
    ImagePicker? picker,
    CollageExportService? exportService,
  }) => ProviderScope(
    overrides: [
      collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
      collageRepositoryProvider.overrideWithValue(repo),
      if (exportService != null)
        collageExportServiceProvider.overrideWithValue(exportService),
    ],
    child: MaterialApp(
      theme: MeowoirsTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home is CollageScreen && picker != null
          ? CollageScreen(imagePicker: picker, useLegacyEditor: true)
          : home,
    ),
  );

  Future<void> dispose() async {
    await db.close();
    if (root.existsSync()) await root.delete(recursive: true);
  }
}

Future<_Harness> _createHarness() async {
  final root = await Directory.systemTemp.createTemp('meowoirs_collage_ui_');
  final docs = Directory(p.join(root.path, 'docs'));
  final picker = Directory(p.join(root.path, 'picker'));
  await Directory(p.join(docs.path, 'meowoirs_photos')).create(recursive: true);
  await Directory(p.join(docs.path, 'collages')).create(recursive: true);
  await picker.create(recursive: true);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final repo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'ui-collage',
  );
  return _Harness(root, db, repo);
}

void _registerHarnessTearDown(WidgetTester tester, _Harness harness) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(harness.dispose);
  });
}

FeatureAccessEvaluation _premiumEarlyAccess() =>
    EarlyAccessEngine(clock: () => DateTime.utc(2026, 1, 15)).evaluate(
      feature: MeowoirsFeatureRegistry.collageFeature(
        launchDateUtc: DateTime.utc(2026, 1, 1),
        isActivatedInRelease: true,
      ),
      entitlementState: PremiumEntitlementState.premium,
      atTime: DateTime.utc(2026, 1, 15),
    );

Future<String> _writePickerPhoto(_Harness harness, String name) async {
  final file = File(p.join(harness.managedPhotos.path, name));
  await file.writeAsBytes(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a1h8AAAAASUVORK5CYII=',
    ),
  );
  return file.path;
}

void main() {
  group('collage UI integration contracts', () {
    test('all nine templates have a non-empty thumbnail layout', () {
      expect(CollageTemplateDefinition.all, hasLength(9));
      for (final template in CollageTemplateDefinition.all) {
        expect(
          template.computeSlots(template.minPhotos),
          isNotEmpty,
          reason: template.id.storageKey,
        );
      }
    });

    testWidgets('collage screen loads and lists nine template choices', (
      tester,
    ) async {
      final evaluation =
          EarlyAccessEngine(clock: () => DateTime.utc(2026, 1, 1)).evaluate(
            feature: MeowoirsFeatureRegistry.collageFeature(),
            entitlementState: PremiumEntitlementState.unknown,
          );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
          ],
          child: MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CollageScreen(useLegacyEditor: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Collage'), findsOneWidget);
      expect(
        find.byKey(const Key('collage_template_classic_grid')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_two_photo')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_three_photo')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_four_photo_grid')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_five_photo')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_six_photo')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_vertical_story')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_polaroid_inspired')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_template_memory_board')),
        findsOneWidget,
      );
    });

    testWidgets(
      'template selection preserves photos and names unplaced slots',
      (tester) async {
        final harness = (await tester.runAsync(_createHarness))!;
        _registerHarnessTearDown(tester, harness);
        final picker = _FakeImagePicker();
        picker.files = [
          XFile(
            (await tester.runAsync(
              () => _writePickerPhoto(harness, 'one.png'),
            ))!,
          ),
          XFile(
            (await tester.runAsync(
              () => _writePickerPhoto(harness, 'two.png'),
            ))!,
          ),
          XFile(
            (await tester.runAsync(
              () => _writePickerPhoto(harness, 'three.png'),
            ))!,
          ),
          XFile(
            (await tester.runAsync(
              () => _writePickerPhoto(harness, 'four.png'),
            ))!,
          ),
        ];
        await tester.pumpWidget(
          harness.app(
            home: const CollageScreen(useLegacyEditor: true),
            evaluation: _premiumEarlyAccess(),
            picker: picker,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('collage_template_six_photo')));
        await tester.pumpAndSettle();
        final selectedSemantic = tester.widget<Semantics>(
          find
              .ancestor(
                of: find.byKey(const Key('collage_template_six_photo')),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(selectedSemantic.properties.selected, isTrue);

        await tester.tap(find.text('Choose photos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Device gallery'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('collage_photo_3')), findsOneWidget);

        await tester.tap(find.byKey(const Key('collage_template_two_photo')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('collage_photo_3')), findsOneWidget);
        expect(
          find.byKey(const Key('collage_unplaced_photo_indices')),
          findsOneWidget,
        );
        expect(find.textContaining('3'), findsWidgets);
        expect(find.textContaining('4'), findsWidgets);
      },
    );

    testWidgets('gallery picker error and photo removal are handled safely', (
      tester,
    ) async {
      final harness = (await tester.runAsync(_createHarness))!;
      _registerHarnessTearDown(tester, harness);
      final picker = _FakeImagePicker()..throwPermissionError = true;
      await tester.pumpWidget(
        harness.app(
          home: const CollageScreen(),
          evaluation: _premiumEarlyAccess(),
          picker: picker,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Device gallery'));
      await tester.pumpAndSettle();
      expect(find.text('Permission denied'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('photo replacement, ordering, and removal update slot order', (
      tester,
    ) async {
      final harness = (await tester.runAsync(_createHarness))!;
      _registerHarnessTearDown(tester, harness);
      final picker = _FakeImagePicker();
      final first = (await tester.runAsync(
        () => _writePickerPhoto(harness, 'first.png'),
      ))!;
      final second = (await tester.runAsync(
        () => _writePickerPhoto(harness, 'second.png'),
      ))!;
      final replacement = (await tester.runAsync(
        () => _writePickerPhoto(harness, 'replacement.png'),
      ))!;
      picker.files = [XFile(first), XFile(second)];
      await tester.pumpWidget(
        harness.app(
          home: const CollageScreen(),
          evaluation: _premiumEarlyAccess(),
          picker: picker,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collage_template_two_photo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Device gallery'));
      await tester.pumpAndSettle();

      String firstRowPath() =>
          ((tester
                              .widget<ListTile>(
                                find.byKey(const Key('collage_photo_0')),
                              )
                              .leading
                          as CircleAvatar)
                      .backgroundImage
                  as FileImage)
              .file
              .path;

      final originalFirstPath = firstRowPath();
      final secondPath =
          ((tester
                              .widget<ListTile>(
                                find.byKey(const Key('collage_photo_1')),
                              )
                              .leading
                          as CircleAvatar)
                      .backgroundImage
                  as FileImage)
              .file
              .path;
      await tester.tap(find.byTooltip('Move earlier').last);
      await tester.pumpAndSettle();
      expect(firstRowPath(), secondPath);
      expect(firstRowPath(), isNot(originalFirstPath));

      await tester.tap(find.byTooltip('Replace photo').first);
      await tester.pumpAndSettle();
      picker.files = [XFile(replacement)];
      await tester.tap(find.text('Device gallery'));
      await tester.pumpAndSettle();
      expect(firstRowPath(), isNot(secondPath));

      await tester.tap(find.byTooltip('Remove photo').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('collage_photo_0')), findsOneWidget);
      expect(find.byKey(const Key('collage_photo_1')), findsNothing);
    });

    testWidgets('unsaved template changes ask before leaving', (tester) async {
      final harness = (await tester.runAsync(_createHarness))!;
      _registerHarnessTearDown(tester, harness);
      await tester.pumpWidget(
        harness.app(
          home: const CollageScreen(useLegacyEditor: true),
          evaluation: _premiumEarlyAccess(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collage_template_two_photo')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Unsaved changes'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Unsaved changes'), findsNothing);
      expect(find.byType(CollageScreen), findsOneWidget);
    });

    test('collage editor and archive routes never display banner ads', () {
      for (final path in [
        '/collage',
        '/collage/archive',
        '/collage/archive/demo',
      ]) {
        expect(RouteUiPolicy.shouldShowBannerAd(path), isFalse, reason: path);
      }
    });

    test('all ten ARB files contain every required collage label', () {
      final localizationDirectory = Directory('lib/core/localization');
      final arbFiles = localizationDirectory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.arb'))
          .toList();
      expect(arbFiles, hasLength(10));
      const requiredKeys = <String>[
        'collageTitle',
        'collageCreate',
        'collageMyCollages',
        'collageChooseTemplate',
        'collageChoosePhotos',
        'collageSelectFromMemories',
        'collageSelectedPhotos',
        'collageReplacePhoto',
        'collageRemovePhoto',
        'collageReorderPhotos',
        'collagePreview',
        'collageSave',
        'collageExportPng',
        'collageShare',
        'collageSaveToGallery',
        'collageDelete',
        'collageEmptyArchive',
        'collagePremiumEarlyAccess',
        'collageComingSoon',
        'collagePermissionDenied',
        'collageExportFailed',
        'collageSharingFailed',
        'collageGallerySaveFailed',
        'collageRetry',
        'collageUnsavedChanges',
        'collageDiscardChanges',
      ];
      for (final file in arbFiles) {
        final values =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        for (final key in requiredKeys) {
          expect(values[key], isA<String>(), reason: '${file.path}: $key');
          expect(
            (values[key] as String).trim(),
            isNotEmpty,
            reason: '${file.path}: $key',
          );
        }
      }
    });
  });
}

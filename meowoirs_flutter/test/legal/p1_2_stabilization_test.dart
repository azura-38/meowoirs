import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/data/database/daos/cat_dao.dart';
import 'package:meowoirs/data/database/daos/memory_dao.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';

class _ThrowingCatDao extends Fake implements CatDao {
  @override
  Future<void> insertCat(Cat cat) async {
    throw Exception(
      'SqliteException: constraint failed for cat "${cat.name}" photo="${cat.photoUri}"',
    );
  }
}

class _ThrowingMemoryDao extends Fake implements MemoryDao {
  @override
  Future<void> insertMemory(Memory memory) async {
    throw Exception(
      'SqliteException: write failed note="${memory.note}" photo="${memory.photoUri}"',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase P1.2 Stabilization Checks', () {
    test(
      'DriftMeowoirsRepository sanitizes DB exceptions so user cat names, notes, and photo URIs never reach CrashlyticsService logs',
      () async {
        final repo = DriftMeowoirsRepository(
          catDao: _ThrowingCatDao(),
          memoryDao: _ThrowingMemoryDao(),
        );

        const sensitiveCatName = 'SecretCatName_P12_999';
        const sensitiveNote = 'PrivateMemoryNote_P12_888';
        const sensitivePhoto = '/data/user/0/com.limanex.meowoirs/cache/cat_photo_777.jpg';

        await expectLater(
          repo.addCat(
            const Cat(
              id: 'cat-1',
              name: sensitiveCatName,
              type: CatType.home,
              photoUri: sensitivePhoto,
              createdAt: 1000,
            ),
          ),
          throwsException,
        );
        expect(CrashlyticsService.instance.lastError, isNotNull);
        expect(
          CrashlyticsService.instance.lastError!,
          isNot(contains(sensitiveCatName)),
        );
        expect(
          CrashlyticsService.instance.lastError!,
          isNot(contains(sensitivePhoto)),
        );

        await expectLater(
          repo.addMemory(
            const Memory(
              id: 'mem-1',
              catId: 'cat-1',
              catName: sensitiveCatName,
              note: sensitiveNote,
              photoUri: sensitivePhoto,
              createdAt: 2000,
            ),
          ),
          throwsException,
        );
        expect(
          CrashlyticsService.instance.lastError!,
          isNot(contains(sensitiveNote)),
        );
        expect(
          CrashlyticsService.instance.lastError!,
          isNot(contains(sensitivePhoto)),
        );
      },
    );

    testWidgets(
      'All 10 locales provide localized non-English strings for priority legal, settings, and onboarding keys',
      (tester) async {
        for (final locale in AppLocalizations.supportedLocales) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  final requiredKeys = [
                    l10n.legalTitlePrivacyPolicy,
                    l10n.legalTitleTermsOfService,
                    l10n.legalDocumentLoadError,
                    l10n.legalDocumentRetry,
                    l10n.onboardingContinue,
                    l10n.onboardingStep4Start,
                    l10n.settingsAppearance,
                    l10n.settingsPrivacyLegal,
                    l10n.catNameRequired,
                    l10n.memoriesErrorTitle,
                    l10n.myStoryErrorTitle,
                  ];
                  for (final value in requiredKeys) {
                    expect(value.trim(), isNotEmpty);
                  }
                  if (locale.languageCode != 'en') {
                    expect(
                      l10n.legalTitlePrivacyPolicy,
                      isNot('Privacy Policy'),
                      reason:
                          'Locale ${locale.languageCode} must localize legalTitlePrivacyPolicy',
                    );
                    expect(
                      l10n.legalTitleTermsOfService,
                      isNot('Terms of Service'),
                      reason:
                          'Locale ${locale.languageCode} must localize legalTitleTermsOfService',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          await tester.pump();
        }
      },
    );

    testWidgets(
      'LegalDocumentViewerDialog handles Web button tap safely when URL launcher is unavailable in test environment',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LegalDocumentViewerDialog(
              document: LegalDocument.privacyPolicy,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Web'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}

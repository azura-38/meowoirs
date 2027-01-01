import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Localization Completeness (10 Supported Languages)', () {
    const arbDir = 'lib/core/localization';
    const nonTemplateLocales = [
      'tr',
      'de',
      'es',
      'fr',
      'it',
      'ja',
      'nl',
      'pl',
      'pt',
    ];

    Set<String> extractPlaceholders(String templateMessage) {
      final matches = <String>{};
      final simpleArgPattern = RegExp(r'\{([a-zA-Z0-9_]+)(?:,|\})');
      for (final match in simpleArgPattern.allMatches(templateMessage)) {
        final token = match.group(1);
        if (token != null && token != 'plural' && token != 'select') {
          matches.add(token);
        }
      }
      return matches;
    }

    test('untranslated_messages.json is empty', () {
      final raw = File('untranslated_messages.json').readAsStringSync().trim();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(
        decoded,
        isEmpty,
        reason: 'All 10 ARB files must have 0 untranslated keys',
      );
    });

    test(
      'Every non-template ARB covers 100% of app_en.arb keys, non-empty values, and matching placeholders',
      () {
        final enMap =
            jsonDecode(File('$arbDir/app_en.arb').readAsStringSync())
                as Map<String, dynamic>;

        final messageKeys = enMap.keys.where((k) => !k.startsWith('@')).toList()
          ..sort();
        expect(messageKeys, isNotEmpty);

        for (final locale in nonTemplateLocales) {
          final targetFile = File('$arbDir/app_$locale.arb');
          expect(
            targetFile.existsSync(),
            isTrue,
            reason: 'Missing app_$locale.arb',
          );
          final targetMap =
              jsonDecode(targetFile.readAsStringSync()) as Map<String, dynamic>;

          for (final key in messageKeys) {
            expect(
              targetMap.containsKey(key),
              isTrue,
              reason: 'Locale $locale is missing key "$key"',
            );
            final value = targetMap[key];
            expect(
              value,
              isA<String>(),
              reason: 'Locale $locale key "$key" must be a String',
            );
            expect(
              (value as String).trim(),
              isNotEmpty,
              reason: 'Locale $locale key "$key" must not be empty',
            );

            final expectedPlaceholders = extractPlaceholders(
              enMap[key] as String,
            );
            for (final placeholder in expectedPlaceholders) {
              expect(
                value,
                contains('{$placeholder'),
                reason:
                    'Locale $locale key "$key" dropped placeholder "$placeholder"',
              );
            }
          }
        }
      },
    );
  });
}

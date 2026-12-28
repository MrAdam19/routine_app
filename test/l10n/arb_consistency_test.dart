import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';

/// Toutes les langues doivent définir exactement les mêmes messages : une
/// clé oubliée dans une traduction ne casse pas la compilation (gen-l10n se
/// rabat sur le texte du gabarit), elle afficherait juste du français au
/// milieu d'un écran traduit.
void main() {
  Map<String, Object?> readArb(String code) =>
      jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
          as Map<String, Object?>;

  Set<String> messageKeys(Map<String, Object?> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  // `{count, plural, …}` → count ; `{name}` → name. Les mots à l'intérieur
  // d'une forme plurielle (`{Aucune étape}`) ne sont pas des paramètres :
  // ils contiennent un espace ou une majuscule initiale suivie de texte.
  final placeholder = RegExp(r'\{([a-z][A-Za-z0-9]*)(?:,|\})');
  Set<String> params(String message) =>
      placeholder.allMatches(message).map((m) => m.group(1)!).toSet();

  final fr = readArb('fr');

  test('les langues proposées sont exactement celles qui sont traduites', () {
    expect(
      kSupportedLocales.toSet(),
      AppLocalizations.supportedLocales.toSet(),
    );
    // Le repli des langues non prises en charge.
    expect(kSupportedLocales.first, const Locale('fr'));
  });

  test('Android connaît les mêmes langues', () {
    final config =
        File('android/app/src/main/res/xml/locales_config.xml')
            .readAsStringSync();
    final declared = RegExp('android:name="([a-z]+)')
        .allMatches(config)
        .map((m) => m.group(1)!)
        .toSet();
    expect(declared, kLanguageNames.keys.toSet());
  });

  for (final code in kLanguageNames.keys) {
    group(code, () {
      final arb = readArb(code);

      test('a les mêmes clés que le français', () {
        expect(messageKeys(arb).difference(messageKeys(fr)), isEmpty,
            reason: 'clés inconnues du français');
        expect(messageKeys(fr).difference(messageKeys(arb)), isEmpty,
            reason: 'clés oubliées');
        expect(arb['@@locale'], code);
      });

      test('aucun message vide', () {
        for (final key in messageKeys(arb)) {
          expect((arb[key] as String).trim(), isNotEmpty, reason: key);
        }
      });

      test('chaque message utilise les mêmes paramètres qu\'en français', () {
        for (final key in messageKeys(fr)) {
          expect(params(arb[key] as String), params(fr[key] as String),
              reason: 'paramètres différents pour "$key"');
        }
      });

      test('le nom sous l\'icône est celui de l\'app', () {
        // Le français est le nom par défaut, sans dossier dédié.
        final dir = code == 'fr' ? 'values' : 'values-$code';
        final strings =
            File('android/app/src/main/res/$dir/strings.xml')
                .readAsStringSync();
        expect(strings, contains('>${arb['appTitle']}</string>'));
      });

      test('ne parle jamais de retard', () {
        // Principe de l'app : rien n'est présenté comme un manquement.
        final words = RegExp(
          'retard|delay|overdue|retras|verspät|verzöger|ritard|atrasa|'
          'atraso|vertrag|te laat',
          caseSensitive: false,
        );
        for (final key in messageKeys(arb)) {
          expect(arb[key], isNot(matches(words)), reason: key);
        }
      });
    });
  }
}

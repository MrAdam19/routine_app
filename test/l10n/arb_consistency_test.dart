import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Les deux langues doivent définir exactement les mêmes messages : une clé
/// oubliée dans une traduction ne casse pas la compilation (gen-l10n se
/// rabat sur le texte du gabarit), elle afficherait juste du français au
/// milieu d'un écran anglais.
void main() {
  Map<String, Object?> readArb(String name) =>
      jsonDecode(File('lib/l10n/$name').readAsStringSync())
          as Map<String, Object?>;

  Set<String> messageKeys(Map<String, Object?> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  final fr = readArb('app_fr.arb');
  final en = readArb('app_en.arb');

  test('français et anglais ont les mêmes clés', () {
    final frKeys = messageKeys(fr);
    final enKeys = messageKeys(en);

    expect(enKeys.difference(frKeys), isEmpty,
        reason: 'clés présentes seulement en anglais');
    expect(frKeys.difference(enKeys), isEmpty,
        reason: 'clés présentes seulement en français');
  });

  test('aucun message vide', () {
    for (final arb in [fr, en]) {
      for (final key in messageKeys(arb)) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('chaque message utilise les mêmes paramètres dans les deux langues',
      () {
    // `{count, plural, …}` → count ; `{name}` → name. Les mots à l'intérieur
    // d'une forme plurielle (`{Aucune étape}`) ne sont pas des paramètres :
    // ils contiennent un espace ou une majuscule initiale suivie de texte.
    final placeholder = RegExp(r'\{([a-z][A-Za-z0-9]*)(?:,|\})');
    Set<String> params(String message) =>
        placeholder.allMatches(message).map((m) => m.group(1)!).toSet();

    for (final key in messageKeys(fr)) {
      expect(params(en[key] as String), params(fr[key] as String),
          reason: 'paramètres différents pour "$key"');
    }
  });
}

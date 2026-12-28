import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/widgets.dart' show Locale;

import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/models/badge.dart';

void main() {
  group('kBadgeCatalog', () {
    test('n\'est pas vide', () {
      expect(kBadgeCatalog, isNotEmpty);
    });

    test('a des clés uniques', () {
      final keys = kBadgeCatalog.map((b) => b.key).toSet();
      expect(keys, hasLength(kBadgeCatalog.length));
    });

    test('a des seuils strictement croissants', () {
      for (var i = 1; i < kBadgeCatalog.length; i++) {
        expect(
          kBadgeCatalog[i].threshold,
          greaterThan(kBadgeCatalog[i - 1].threshold),
          reason: 'seuils désordonnés autour de l\'index $i',
        );
      }
    });

    test('n\'a que des seuils positifs', () {
      for (final badge in kBadgeCatalog) {
        expect(badge.threshold, greaterThan(0));
      }
    });
  });

  group('textes des badges', () {
    for (final languageCode in kLanguageNames.keys) {
      test('chaque badge a un titre propre et une description ($languageCode)',
          () {
        final l = lookupAppLocalizations(Locale(languageCode));
        final generic = {
          for (final badge in kBadgeCatalog) l.badgeTitleGeneric(badge.threshold),
        };

        final titles = <String>{};
        for (final badge in kBadgeCatalog) {
          final title = badge.title(l);
          expect(title, isNotEmpty);
          // Un badge du catalogue ne doit jamais retomber sur le titre
          // générique : ce serait un seuil ajouté sans son texte.
          expect(generic.contains(title), isFalse,
              reason: 'badge ${badge.key} sans titre dédié');
          titles.add(title);
          expect(
            badge.description(l),
            contains(RegExp('routine|rutina|rotina', caseSensitive: false)),
          );
        }
        expect(titles, hasLength(kBadgeCatalog.length));
      });
    }

    test('la description du premier badge est au singulier', () {
      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(kBadgeCatalog.first.description(fr), 'Une routine complétée.');
      expect(kBadgeCatalog[1].description(fr), '3 routines complétées.');
    });
  });
}

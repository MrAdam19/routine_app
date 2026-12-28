import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/data/routine_templates.dart';
import 'package:routine_app/data/seed_data.dart';
import 'package:routine_app/data/template_translations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/theme/routine_icons.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('kRoutineIconChoices', () {
    test('ne contient aucun doublon', () {
      final codePoints = kRoutineIconChoices.map((i) => i.codePoint).toSet();
      expect(codePoints, hasLength(kRoutineIconChoices.length));
    });

    test('contient les icônes par défaut', () {
      expect(kRoutineIconChoices, contains(kDefaultStepIcon));
      expect(kRoutineIconChoices, contains(kDefaultRoutineIcon));
    });

    test('iconForCodePoint retrouve une icône connue, sinon le repli', () {
      final known = kRoutineIconChoices[5];
      expect(iconForCodePoint(known.codePoint), known);
      expect(iconForCodePoint(null), kDefaultStepIcon);
      expect(iconForCodePoint(0x1), kDefaultStepIcon);
      expect(
        iconForCodePoint(null, fallback: kDefaultRoutineIcon),
        kDefaultRoutineIcon,
      );
    });
  });

  group('kRoutineTemplates', () {
    test('a des clés uniques', () {
      final keys = kRoutineTemplates.map((t) => t.key).toSet();
      expect(keys, hasLength(kRoutineTemplates.length));
    });

    test('chaque modèle a un nom et des étapes', () {
      for (final template in kRoutineTemplates) {
        expect(template.fr.trim(), isNotEmpty);
        expect(template.en.trim(), isNotEmpty);
        expect(template.steps, isNotEmpty, reason: template.key);
        for (final step in template.steps) {
          expect(step.fr.trim(), isNotEmpty, reason: template.key);
          expect(step.en.trim(), isNotEmpty, reason: template.key);
          final duration = step.seconds;
          if (duration != null) expect(duration, greaterThan(0));
        }
      }
    });

    test('chaque langue traduit tous les textes des modèles, et rien d\'autre',
        () {
      final texts = {
        for (final template in kRoutineTemplates) ...[
          template.fr,
          for (final step in template.steps) step.fr,
        ],
      };
      expect(
        kTemplateTranslations.keys.toSet(),
        kLanguageNames.keys.toSet().difference({'fr', 'en'}),
      );
      kTemplateTranslations.forEach((code, translations) {
        expect(texts.difference(translations.keys.toSet()), isEmpty,
            reason: 'textes oubliés en "$code"');
        expect(translations.keys.toSet().difference(texts), isEmpty,
            reason: 'textes qui n\'existent plus, en "$code"');
        for (final text in translations.values) {
          expect(text.trim(), isNotEmpty, reason: code);
        }
      });
    });

    test('toutes les icônes utilisées figurent dans le catalogue', () {
      // Sinon l'icône s'afficherait dans le modèle, mais retomberait sur
      // l'icône par défaut une fois la routine enregistrée puis relue.
      for (final template in kRoutineTemplates) {
        expect(kRoutineIconChoices, contains(template.icon),
            reason: 'icône du modèle ${template.key}');
        for (final step in template.steps) {
          expect(kRoutineIconChoices, contains(step.icon),
              reason: 'icône de "${step.fr}" (${template.key})');
        }
      }
    });

    test('seize modèles, dont la version courte est utile là où elle existe',
        () {
      expect(kRoutineTemplates, hasLength(16));
      for (final key in ['morning', 'evening', 'shower', 'quick_tidy']) {
        expect(templateByKey(key).toRoutine('fr').hasShortVersion, isTrue,
            reason: key);
      }
      // Oublier son portefeuille n'aide personne : cette liste-là n'a pas
      // de version courte.
      expect(
        templateByKey('leaving_home').toRoutine('fr').hasShortVersion,
        isFalse,
      );
    });

    test('les routines de démo désignent des modèles existants', () {
      for (final key in kDemoTemplateKeys) {
        expect(() => templateByKey(key), returnsNormally);
      }
    });

    test('toRoutine suit la langue demandée et numérote les étapes', () {
      final template = templateByKey('morning');

      final fr = template.toRoutine('fr', isDemo: true);
      final en = template.toRoutine('en');
      final de = template.toRoutine('de');
      final other = template.toRoutine('pl');

      expect(fr.name, 'Routine du matin');
      expect(fr.isDemo, isTrue);
      expect(fr.steps.first.label, 'Se lever');
      expect(en.name, 'Morning routine');
      expect(en.isDemo, isFalse);
      expect(en.steps.first.label, 'Get up');
      expect(de.name, 'Morgenroutine');
      expect(de.steps.first.label, 'Aufstehen');
      // Toute autre langue retombe sur le français, langue par défaut.
      expect(other.name, 'Routine du matin');
      expect(fr.steps.map((s) => s.orderIndex),
          List.generate(template.steps.length, (i) => i));
      expect(fr.iconCodePoint, template.icon.codePoint);
    });
  });

  group('seedDemoRoutinesIfNeeded', () {
    late RoutineRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = RoutineRepository(helper: DatabaseHelper.forTesting());
    });

    test('insère les routines de démo une seule fois', () async {
      await seedDemoRoutinesIfNeeded(repository);
      await seedDemoRoutinesIfNeeded(repository);

      final routines = await repository.getAllRoutines();
      expect(routines, hasLength(kDemoTemplateKeys.length));
      expect(routines.every((r) => r.isDemo), isTrue);
      expect(routines.first.name, 'Routine du matin');
    });

    test('écrit les routines dans la langue demandée', () async {
      await seedDemoRoutinesIfNeeded(repository, languageCode: 'en');

      final routines = await repository.getAllRoutines();
      expect(routines.map((r) => r.name),
          ['Morning routine', 'Evening routine', 'Leaving home']);
    });

    test('ne réinsère pas les démos supprimées par l\'utilisateur', () async {
      await seedDemoRoutinesIfNeeded(repository);
      for (final routine in await repository.getAllRoutines()) {
        await repository.deleteRoutine(routine.id!);
      }

      await seedDemoRoutinesIfNeeded(repository);

      expect(await repository.countRoutines(), 0);
    });

    test('insertDemoRoutines les remet à la demande, même après le premier lancement',
        () async {
      await seedDemoRoutinesIfNeeded(repository);

      await insertDemoRoutines(repository);

      expect(await repository.countRoutines(), 2 * kDemoTemplateKeys.length);
    });
  });
}

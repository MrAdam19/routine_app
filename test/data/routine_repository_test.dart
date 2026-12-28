import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';

RoutineRun _completedRun({int routineId = 1}) => RoutineRun(
      routineId: routineId,
      routineName: 'Routine du matin',
      startedAt: DateTime(2026, 1, 1, 8, 0),
      endedAt: DateTime(2026, 1, 1, 8, 5),
      status: RunStatus.completed,
    );

RoutineRun _interruptedRun({int routineId = 1}) => RoutineRun(
      routineId: routineId,
      routineName: 'Routine du matin',
      startedAt: DateTime(2026, 1, 1, 8, 0),
      endedAt: DateTime(2026, 1, 1, 8, 3),
      status: RunStatus.interrupted,
    );

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Une base en mémoire fraîche par test : DatabaseHelper.forTesting() crée
  // une nouvelle connexion ":memory:", isolée des autres tests.
  late RoutineRepository repository;
  setUp(() {
    repository = RoutineRepository(helper: DatabaseHelper.forTesting());
  });

  group('RoutineRepository', () {
    test(
        'createRoutine puis getAllRoutines renvoie la routine avec ses étapes dans l\'ordre',
        () async {
      const routine = Routine(
        name: 'Routine du matin',
        steps: [
          RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0),
          RoutineStep(
            routineId: 0,
            label: 'Boire un verre d\'eau',
            orderIndex: 1,
            durationSeconds: 60,
          ),
        ],
      );

      final id = await repository.createRoutine(routine);
      final all = await repository.getAllRoutines();

      expect(all, hasLength(1));
      expect(all.first.id, id);
      expect(all.first.name, 'Routine du matin');
      expect(all.first.steps.map((s) => s.label),
          ['Se lever', 'Boire un verre d\'eau']);
      expect(all.first.steps[1].durationSeconds, 60);
    });

    test('getRoutine renvoie null pour un id inexistant', () async {
      expect(await repository.getRoutine(999), isNull);
    });

    test('countRoutines reflète le nombre de routines créées', () async {
      expect(await repository.countRoutines(), 0);
      await repository.createRoutine(const Routine(name: 'A'));
      await repository.createRoutine(const Routine(name: 'B'));
      expect(await repository.countRoutines(), 2);
    });

    test('updateRoutine remplace le nom et l\'intégralité des étapes',
        () async {
      final id = await repository.createRoutine(const Routine(
        name: 'Brouillon',
        steps: [
          RoutineStep(routineId: 0, label: 'Étape 1', orderIndex: 0),
        ],
      ));

      final original = await repository.getRoutine(id);
      await repository.updateRoutine(original!.copyWith(
        name: 'Routine finale',
        steps: [
          const RoutineStep(routineId: 0, label: 'Nouvelle étape', orderIndex: 0),
        ],
      ));

      final updated = await repository.getRoutine(id);
      expect(updated!.name, 'Routine finale');
      expect(updated.steps, hasLength(1));
      expect(updated.steps.single.label, 'Nouvelle étape');
    });

    test('updateRoutine sans id lève une erreur', () async {
      expect(
        () => repository.updateRoutine(const Routine(name: 'Sans id')),
        throwsArgumentError,
      );
    });

    test('deleteRoutine supprime aussi ses étapes (cascade)', () async {
      final id = await repository.createRoutine(const Routine(
        name: 'À supprimer',
        steps: [RoutineStep(routineId: 0, label: 'Étape', orderIndex: 0)],
      ));

      await repository.deleteRoutine(id);

      expect(await repository.getRoutine(id), isNull);
    });

    test(
        'insertRun puis getHistory renvoie les runs du plus récent au plus ancien',
        () async {
      await repository.insertRun(RoutineRun(
        routineId: 1,
        routineName: 'Routine du matin',
        startedAt: DateTime(2026, 1, 1, 8, 0),
        endedAt: DateTime(2026, 1, 1, 8, 5),
        status: RunStatus.completed,
      ));
      await repository.insertRun(RoutineRun(
        routineId: 1,
        routineName: 'Routine du matin',
        startedAt: DateTime(2026, 1, 2, 8, 0),
        endedAt: DateTime(2026, 1, 2, 8, 3),
        status: RunStatus.interrupted,
      ));

      final history = await repository.getHistory();

      expect(history, hasLength(2));
      expect(history.first.status, RunStatus.interrupted); // le plus récent
      expect(history.last.status, RunStatus.completed);
    });

    test('countCompletedRuns ne compte que les routines complétées',
        () async {
      await repository.insertRun(_completedRun());
      await repository.insertRun(_interruptedRun());
      await repository.insertRun(_completedRun());

      expect(await repository.countCompletedRuns(), 2);
    });

    test(
        'insertRunAndCheckBadge débloque le badge du premier seuil franchi (1 routine complétée)',
        () async {
      final badge = await repository.insertRunAndCheckBadge(_completedRun());

      expect(badge, isNotNull);
      expect(badge!.threshold, 1);
      expect(await repository.getUnlockedBadgeKeys(), {badge.key});
    });

    test('insertRunAndCheckBadge renvoie null entre deux seuils', () async {
      await repository.insertRunAndCheckBadge(_completedRun()); // seuil 1
      final second = await repository.insertRunAndCheckBadge(_completedRun());

      expect(second, isNull); // le seuil suivant est à 3
    });

    test('insertRunAndCheckBadge renvoie null pour une routine interrompue',
        () async {
      final badge =
          await repository.insertRunAndCheckBadge(_interruptedRun());

      expect(badge, isNull);
      expect(await repository.countCompletedRuns(), 0);
      expect(await repository.getUnlockedBadgeKeys(), isEmpty);
    });

    test('insertRunAndCheckBadge débloque le badge du 3ᵉ seuil à la 3ᵉ routine complétée',
        () async {
      await repository.insertRunAndCheckBadge(_completedRun()); // 1
      await repository.insertRunAndCheckBadge(_completedRun()); // 2
      final third = await repository.insertRunAndCheckBadge(_completedRun()); // 3

      expect(third, isNotNull);
      expect(third!.threshold, 3);
      expect(await repository.getUnlockedBadgeKeys(), hasLength(2));
    });

    test('getUnlockedBadges associe chaque clé débloquée à sa date',
        () async {
      await repository.insertRunAndCheckBadge(_completedRun());

      final unlocked = await repository.getUnlockedBadges();

      expect(unlocked, hasLength(1));
      // La date de déblocage est la fin du passage qui l'a débloqué.
      expect(unlocked.values.single, DateTime(2026, 1, 1, 8, 5));
    });
    test('une nouvelle routine se place en fin de liste', () async {
      final a = await repository.createRoutine(const Routine(name: 'A'));
      final b = await repository.createRoutine(const Routine(name: 'B'));
      // Même avec un orderIndex d'entrée fantaisiste, elle va à la fin.
      final c = await repository.createRoutine(
        const Routine(name: 'C', orderIndex: -5),
      );

      final all = await repository.getAllRoutines();

      expect(all.map((r) => r.id), [a, b, c]);
      expect(all.map((r) => r.orderIndex), [0, 1, 2]);
    });

    test('reorderRoutines change l\'ordre renvoyé par getAllRoutines',
        () async {
      final a = await repository.createRoutine(const Routine(name: 'A'));
      final b = await repository.createRoutine(const Routine(name: 'B'));
      final c = await repository.createRoutine(const Routine(name: 'C'));

      await repository.reorderRoutines([c, a, b]);

      final all = await repository.getAllRoutines();
      expect(all.map((r) => r.name), ['C', 'A', 'B']);
    });

    test('updateRoutine ne déplace pas la routine dans la liste', () async {
      await repository.createRoutine(const Routine(name: 'A'));
      final b = await repository.createRoutine(const Routine(name: 'B'));
      await repository.createRoutine(const Routine(name: 'C'));

      final routine = await repository.getRoutine(b);
      // orderIndex volontairement faux : updateRoutine doit l'ignorer.
      await repository.updateRoutine(
        routine!.copyWith(name: 'B renommée', orderIndex: 99),
      );

      final all = await repository.getAllRoutines();
      expect(all.map((r) => r.name), ['A', 'B renommée', 'C']);
    });

    test('icône et rappels d\'une routine survivent à l\'enregistrement',
        () async {
      final id = await repository.createRoutine(Routine(
        name: 'Matin',
        iconCodePoint: 0xe123,
        reminders: [
          RoutineReminder(
            minutesOfDay: 20 * 60,
            weekdays: const {DateTime.sunday},
          ),
          RoutineReminder(
            minutesOfDay: 7 * 60 + 30,
            weekdays: const {DateTime.monday, DateTime.friday},
          ),
        ],
        steps: const [
          RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0),
        ],
      ));

      final loaded = await repository.getRoutine(id);

      expect(loaded!.iconCodePoint, 0xe123);
      // Dans l'ordre où ils ont été ajoutés, pas triés par heure.
      expect(loaded.reminders, hasLength(2));
      expect(loaded.reminders.first.hour, 20);
      expect(loaded.reminders.last.hour, 7);
      expect(loaded.reminders.last.minute, 30);
      expect(
        loaded.reminders.last.weekdays,
        {DateTime.monday, DateTime.friday},
      );
      expect((await repository.getAllRoutines()).single.reminders,
          loaded.reminders);
    });

    test('au plus cinq rappels, et jamais un rappel sans jour', () async {
      final id = await repository.createRoutine(Routine(
        name: 'Trop',
        reminders: [
          RoutineReminder(minutesOfDay: 0, weekdays: const {}),
          for (var hour = 8; hour < 15; hour++)
            RoutineReminder.everyDay(hour: hour),
        ],
      ));

      final reminders = (await repository.getRoutine(id))!.reminders;
      expect(reminders.map((r) => r.hour), [8, 9, 10, 11, 12]);
    });

    test('étape essentielle et photo survivent à l\'enregistrement', () async {
      final id = await repository.createRoutine(const Routine(
        name: 'Matin',
        steps: [
          RoutineStep(
            routineId: 0,
            label: 'Dents',
            orderIndex: 0,
            isEssential: true,
            photoName: 'photo_a.jpg',
          ),
          RoutineStep(routineId: 0, label: 'Lit', orderIndex: 1),
        ],
      ));

      final loaded = (await repository.getRoutine(id))!;
      expect(loaded.steps.map((s) => s.isEssential), [true, false]);
      expect(loaded.steps.map((s) => s.photoName), ['photo_a.jpg', null]);
      expect(loaded.hasShortVersion, isTrue);
      expect(await repository.getUsedPhotoNames(), {'photo_a.jpg'});

      // Une copie partage la photo ; elle reste donc utilisée quand
      // l'original disparaît.
      await repository.duplicateRoutine(id, newName: 'Copie');
      await repository.deleteRoutine(id);
      expect(await repository.getUsedPhotoNames(), {'photo_a.jpg'});
      final copy = (await repository.getAllRoutines()).single;
      expect(copy.steps.first.isEssential, isTrue);
    });

    test('supprimer une routine supprime aussi ses rappels', () async {
      final helper = DatabaseHelper.forTesting();
      final repository = RoutineRepository(helper: helper);
      final id = await repository.createRoutine(Routine(
        name: 'Matin',
        reminders: [RoutineReminder.everyDay(hour: 8)],
      ));
      await repository.deleteRoutine(id);

      expect(await (await helper.database).query('routine_reminders'), isEmpty);
    });

    test('getRunsSince ne renvoie que les passages récents', () async {
      RoutineRun run(int day) => RoutineRun(
            routineId: 1,
            routineName: 'Matin',
            startedAt: DateTime(2026, 1, day, 8),
            endedAt: DateTime(2026, 1, day, 8, 5),
            status: RunStatus.completed,
          );
      await repository.insertRun(run(1));
      await repository.insertRun(run(20));

      final recent = await repository.getRunsSince(DateTime(2026, 1, 10));
      expect(recent.single.endedAt.day, 20);
    });

    test('updateRoutine peut retirer un rappel existant', () async {
      final id = await repository.createRoutine(Routine(
        name: 'Matin',
        reminders: [RoutineReminder.everyDay(hour: 8)],
      ));

      final routine = await repository.getRoutine(id);
      await repository.updateRoutine(routine!.copyWith(reminders: const []));

      expect((await repository.getRoutine(id))!.reminders, isEmpty);
    });

    test('les étapes sont renumérotées sans trou ni doublon', () async {
      final id = await repository.createRoutine(const Routine(
        name: 'Désordre',
        steps: [
          RoutineStep(routineId: 0, label: 'Troisième', orderIndex: 9),
          RoutineStep(routineId: 0, label: 'Première', orderIndex: 2),
          RoutineStep(routineId: 0, label: 'Deuxième', orderIndex: 2),
        ],
      ));

      final steps = (await repository.getRoutine(id))!.steps;

      expect(steps.map((s) => s.label), ['Première', 'Deuxième', 'Troisième']);
      expect(steps.map((s) => s.orderIndex), [0, 1, 2]);
    });

    test('getAllRoutines rattache chaque étape à la bonne routine', () async {
      await repository.createRoutine(const Routine(
        name: 'A',
        steps: [
          RoutineStep(routineId: 0, label: 'A1', orderIndex: 0),
          RoutineStep(routineId: 0, label: 'A2', orderIndex: 1),
        ],
      ));
      await repository.createRoutine(const Routine(name: 'Vide'));
      await repository.createRoutine(const Routine(
        name: 'B',
        steps: [RoutineStep(routineId: 0, label: 'B1', orderIndex: 0)],
      ));

      final all = await repository.getAllRoutines();

      expect(all[0].steps.map((s) => s.label), ['A1', 'A2']);
      expect(all[1].steps, isEmpty);
      expect(all[2].steps.map((s) => s.label), ['B1']);
    });

    test('duplicateRoutine copie nom, icône et étapes, mais pas le rappel',
        () async {
      final id = await repository.createRoutine(Routine(
        name: 'Matin',
        iconCodePoint: 0xe123,
        reminders: [RoutineReminder.everyDay(hour: 7)],
        steps: const [
          RoutineStep(
            routineId: 0,
            label: 'Se lever',
            orderIndex: 0,
            durationSeconds: 30,
          ),
          RoutineStep(routineId: 0, label: 'Boire', orderIndex: 1),
        ],
      ));

      final copyId =
          await repository.duplicateRoutine(id, newName: 'Matin (copie)');

      final copy = await repository.getRoutine(copyId);
      expect(copyId, isNot(id));
      expect(copy!.name, 'Matin (copie)');
      expect(copy.iconCodePoint, 0xe123);
      expect(copy.reminders, isEmpty);
      expect(copy.isDemo, isFalse);
      expect(copy.steps.map((s) => s.label), ['Se lever', 'Boire']);
      expect(copy.steps.first.durationSeconds, 30);
      // L'original est intact.
      expect((await repository.getRoutine(id))!.steps, hasLength(2));
      expect(await repository.countRoutines(), 2);
    });

    test('duplicateRoutine sur un id inconnu lève une erreur', () async {
      expect(
        () => repository.duplicateRoutine(404, newName: 'X'),
        throwsArgumentError,
      );
    });

    test('activeSeconds d\'un passage survit à l\'enregistrement', () async {
      await repository.insertRun(RoutineRun(
        routineId: 1,
        routineName: 'Matin',
        startedAt: DateTime(2026, 1, 1, 8, 0),
        endedAt: DateTime(2026, 1, 1, 8, 5),
        status: RunStatus.completed,
        activeSeconds: 245,
      ));

      expect((await repository.getHistory()).single.activeSeconds, 245);
    });

    test('getStats sur une base vide renvoie des zéros', () async {
      final stats = await repository.getStats(now: DateTime(2026, 3, 10));

      expect(stats.completedTotal, 0);
      expect(stats.completedLast7Days, 0);
      expect(stats.activeSecondsTotal, 0);
    });

    test('getStats ne compte que les routines complétées, sur les bonnes périodes',
        () async {
      final now = DateTime(2026, 3, 10, 12);
      RoutineRun run(DateTime end, RunStatus status, int? active) => RoutineRun(
            routineId: 1,
            routineName: 'Matin',
            startedAt: end.subtract(const Duration(minutes: 5)),
            endedAt: end,
            status: status,
            activeSeconds: active,
          );

      await repository.insertRun(
          run(DateTime(2026, 3, 10, 8), RunStatus.completed, 300)); // récent
      await repository.insertRun(
          run(DateTime(2026, 3, 5, 8), RunStatus.completed, 120)); // récent
      await repository.insertRun(
          run(DateTime(2026, 2, 1, 8), RunStatus.completed, null)); // ancien
      await repository.insertRun(
          run(DateTime(2026, 3, 9, 8), RunStatus.interrupted, 999)); // ignoré

      final stats = await repository.getStats(now: now);

      expect(stats.completedTotal, 3);
      expect(stats.completedLast7Days, 2);
      expect(stats.activeSecondsTotal, 420);
    });
  });
}

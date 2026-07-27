import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';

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
  });
}

import 'package:flutter/material.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/util/routine_suggestion.dart';

const _steps = [RoutineStep(routineId: 0, label: 'Étape', orderIndex: 0)];

Routine _routine(
  int id, {
  List<RoutineReminder> reminders = const [],
  List<RoutineStep> steps = _steps,
  int? icon,
}) =>
    Routine(
      id: id,
      name: 'R$id',
      steps: steps,
      reminders: reminders,
      iconCodePoint: icon,
    );

RoutineRun _done(int routineId, DateTime at,
        {RunStatus status = RunStatus.completed}) =>
    RoutineRun(
      routineId: routineId,
      routineName: 'R$routineId',
      startedAt: at,
      endedAt: at,
      status: status,
    );

void main() {
  // Un mardi.
  DateTime at(int hour, [int minute = 0, int day = 10]) =>
      DateTime(2026, 3, day, hour, minute);

  int? suggest(
    List<Routine> routines,
    DateTime now, [
    List<RoutineRun> runs = const [],
  ]) =>
      suggestRoutine(routines: routines, recentRuns: runs, now: now)?.id;

  test('rien à proposer sans routine, ni pour une routine sans étape', () {
    expect(suggest([], at(9)), isNull);
    expect(suggest([_routine(1, steps: const [])], at(9)), isNull);
  });

  group('rappel proche', () {
    final morning = _routine(
      2,
      reminders: [RoutineReminder.everyDay(hour: 8)],
    );

    test('passe devant la première de la liste', () {
      expect(suggest([_routine(1), morning], at(8, 30)), 2);
    });

    test('de une heure avant à trois heures après, pas au-delà', () {
      final list = [_routine(1), morning];
      expect(suggest(list, at(6, 59)), 1);
      expect(suggest(list, at(7)), 2);
      expect(suggest(list, at(11)), 2);
      expect(suggest(list, at(11, 1)), 1);
    });

    test('le plus proche de l\'heure actuelle l\'emporte', () {
      final later = _routine(3, reminders: [RoutineReminder.everyDay(hour: 10)]);
      expect(suggest([morning, later], at(9, 30)), 3);
    });

    test('un autre jour de la semaine ne compte pas', () {
      final monday = _routine(
        2,
        reminders: [RoutineReminder(minutesOfDay: 8 * 60, weekdays: {1})],
      );
      expect(suggest([_routine(1), monday], at(8)), 1);
    });

    test('après minuit, le rappel de la veille au soir compte encore', () {
      final lateNight = _routine(
        2,
        // Mardi seulement ; il est mercredi 0 h 15.
        reminders: [RoutineReminder(minutesOfDay: 23 * 60 + 45, weekdays: {2})],
      );
      expect(suggest([_routine(1), lateNight], at(0, 15, 11)), 2);
    });

    test('déjà faite pour ce rappel : on passe à autre chose', () {
      final runs = [_done(2, at(7, 40))];
      expect(suggest([_routine(1), morning], at(8, 30), runs), 1);
    });

    test('faite le matin, elle revient pour son rappel du soir', () {
      final twice = _routine(2, reminders: [
        RoutineReminder.everyDay(hour: 8),
        RoutineReminder.everyDay(hour: 20),
      ]);
      expect(suggest([_routine(1), twice], at(20), [_done(2, at(8, 5))]), 2);
    });

    test('interrompue n\'est pas "faite" : elle reste proposée', () {
      final runs = [_done(2, at(8, 5), status: RunStatus.interrupted)];
      expect(suggest([_routine(1), morning], at(8, 30), runs), 2);
    });
  });

  group('habitude', () {
    test('deux passages à cette heure-ci suffisent', () {
      final runs = [_done(2, at(18, 0, 8)), _done(2, at(18, 40, 9))];
      expect(suggest([_routine(1), _routine(2)], at(18, 20), runs), 2);
    });

    test('un seul passage ne fait pas une habitude', () {
      expect(
        suggest([_routine(1), _routine(2)], at(18), [_done(2, at(18, 0, 9))]),
        1,
      );
    });

    test('à une autre heure, ou il y a plus de 30 jours, ne compte pas', () {
      final otherTime = [_done(2, at(9, 0, 8)), _done(2, at(9, 0, 9))];
      expect(suggest([_routine(1), _routine(2)], at(18), otherTime), 1);
      final old = [
        _done(2, DateTime(2026, 1, 5, 18)),
        _done(2, DateTime(2026, 1, 6, 18)),
      ];
      expect(suggest([_routine(1), _routine(2)], at(18), old), 1);
    });

    test('23 h 30 et 0 h 30 sont proches', () {
      final runs = [_done(2, at(23, 30, 7)), _done(2, at(23, 30, 8))];
      expect(suggest([_routine(1), _routine(2)], at(0, 30), runs), 2);
    });

    test('déjà faite aujourd\'hui : plus proposée', () {
      final runs = [
        _done(2, at(18, 0, 8)),
        _done(2, at(18, 0, 9)),
        _done(2, at(17, 50)),
      ];
      expect(suggest([_routine(1), _routine(2)], at(18), runs), 1);
    });
  });

  group('sinon, l\'ordre de la liste', () {
    test('la première pas encore faite aujourd\'hui', () {
      final list = [_routine(1), _routine(2)];
      expect(suggest(list, at(9)), 1);
      expect(suggest(list, at(9), [_done(1, at(8))]), 2);
    });

    test('tout est fait : rien à proposer', () {
      final runs = [_done(1, at(8)), _done(2, at(8, 30))];
      expect(suggest([_routine(1), _routine(2)], at(9), runs), isNull);
    });

    test('faite juste avant minuit, elle n\'est pas reproposée juste après', () {
      expect(
        suggest([_routine(1)], at(0, 30, 11), [_done(1, at(23, 50))]),
        isNull,
      );
    });

    test('une routine qui a son rappel à une autre heure n\'est pas proposée',
        () {
      final evening =
          _routine(1, reminders: [RoutineReminder.everyDay(hour: 21)]);
      expect(suggest([evening, _routine(2)], at(9)), 2);
      expect(suggest([evening], at(9)), isNull);
    });

    test('soleil le matin, lune le soir', () {
      final sun = _routine(1, icon: Icons.wb_sunny_outlined.codePoint);
      final moon = _routine(2, icon: Icons.nightlight_outlined.codePoint);
      final keys = _routine(3, icon: Icons.key_outlined.codePoint);
      expect(suggest([sun, moon, keys], at(8)), 1);
      expect(suggest([sun, moon, keys], at(15)), 3);
      expect(suggest([sun, moon, keys], at(21)), 2);
    });
  });
}

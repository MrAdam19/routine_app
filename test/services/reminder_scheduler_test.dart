import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/services/reminder_scheduler.dart';

const _oneStep = [RoutineStep(routineId: 0, label: 'Étape', orderIndex: 0)];

void main() {
  group('planReminders', () {
    test('une routine sans rappel ne programme rien', () {
      expect(
        planReminders(const [Routine(id: 1, name: 'A', steps: _oneStep)]),
        isEmpty,
      );
    });

    test('un rappel donne une notification par jour choisi', () {
      final plan = planReminders([
        Routine(
          id: 4,
          name: 'Matin',
          steps: _oneStep,
          reminders: [RoutineReminder(
            minutesOfDay: 7 * 60 + 30,
            weekdays: const {DateTime.friday, DateTime.monday},
          )],
        ),
      ]);

      expect(plan, hasLength(2));
      expect(plan.map((p) => p.weekday), [DateTime.monday, DateTime.friday]);
      expect(plan.every((p) => p.routineId == 4), isTrue);
      expect(plan.every((p) => p.routineName == 'Matin'), isTrue);
      expect(plan.first.hour, 7);
      expect(plan.first.minute, 30);
    });

    test('une routine non enregistrée ou sans étape est ignorée', () {
      final reminder = RoutineReminder.everyDay(hour: 8);
      final plan = planReminders([
        Routine(name: 'Sans id', steps: _oneStep, reminders: [reminder]),
        Routine(id: 2, name: 'Sans étape', reminders: [reminder]),
      ]);

      expect(plan, isEmpty);
    });

    test('les identifiants sont uniques entre routines et entre jours', () {
      final plan = planReminders([
        for (var id = 1; id <= 40; id++)
          Routine(
            id: id,
            name: 'R$id',
            steps: _oneStep,
            reminders: [RoutineReminder.everyDay(hour: 8)],
          ),
      ]);

      expect(plan, hasLength(40 * 7));
      expect(plan.map((p) => p.notificationId).toSet(), hasLength(40 * 7));
    });

    test('l\'identifiant de notification permet de retrouver la routine', () {
      for (final routineId in [1, 7, 8, 123]) {
        for (var weekday = 1; weekday <= 7; weekday++) {
          for (var index = 0; index < kMaxRemindersPerRoutine; index++) {
            expect(
              routineIdFromNotificationId(
                reminderNotificationId(routineId, index, weekday),
              ),
              routineId,
            );
          }
        }
        expect(
          routineIdFromNotificationId(snoozeNotificationId(routineId)),
          routineId,
        );
      }
    });

    test('plusieurs rappels : un identifiant chacun, jamais celui du report '
        'ni du minuteur', () {
      final plan = planReminders([
        for (var id = 1; id <= 20; id++)
          Routine(
            id: id,
            name: 'R$id',
            steps: _oneStep,
            reminders: [
              for (var hour = 8; hour < 8 + kMaxRemindersPerRoutine; hour++)
                RoutineReminder.everyDay(hour: hour),
            ],
          ),
      ]);

      final ids = plan.map((p) => p.notificationId).toSet();
      expect(ids, hasLength(20 * kMaxRemindersPerRoutine * 7));
      expect(ids, isNot(contains(kTimerNotificationId)));
      for (var id = 1; id <= 20; id++) {
        expect(ids, isNot(contains(snoozeNotificationId(id))));
      }
    });

    test('deux rappels à la même heure le même jour n\'en font qu\'un', () {
      final plan = planReminders([
        Routine(
          id: 1,
          name: 'A',
          steps: _oneStep,
          reminders: [
            RoutineReminder.everyDay(hour: 8),
            RoutineReminder(
              minutesOfDay: 8 * 60,
              weekdays: const {DateTime.monday},
            ),
          ],
        ),
      ]);

      expect(plan, hasLength(7));
    });

    test('la synchronisation retire l\'ancien, garde un report et le minuteur',
        () {
      final planned = {reminderNotificationId(3, 0, 1)};
      bool stale(int id) => isStaleNotification(id, planned, {3});

      expect(stale(reminderNotificationId(3, 0, 1)), isFalse);
      expect(stale(reminderNotificationId(3, 1, 1)), isTrue);
      expect(stale(kTimerNotificationId), isFalse);
      expect(stale(snoozeNotificationId(3)), isFalse);
      // Routine supprimée : son report n'a plus de sens.
      expect(stale(snoozeNotificationId(4)), isTrue);
      // Identifiants de la version 0.2.1 (routine × 8 + jour).
      for (var routineId = 1; routineId <= 60; routineId++) {
        for (var day = 1; day <= 7; day++) {
          final old = routineId * 8 + day;
          expect(stale(old), !planned.contains(old), reason: 'id $old');
        }
      }
    });

    test('même plan pour les mêmes routines (comparable par égalité)', () {
      List<Routine> routines() => [
            Routine(
              id: 1,
              name: 'A',
              steps: _oneStep,
              reminders: [RoutineReminder.everyDay(hour: 9)],
            ),
          ];

      expect(planReminders(routines()), planReminders(routines()));
    });
  });

  test('un rappel reste intouchable 90 minutes après son heure', () {
    // Le 10 mars 2026 est un mardi.
    bool at(int hour, int minute) => mayStillBeDelivered(
          now: DateTime(2026, 3, 10, hour, minute),
          weekday: DateTime.tuesday,
          minutesOfDay: 8 * 60,
        );
    expect(at(7, 59), isFalse);
    expect(at(8, 0), isTrue);
    expect(at(9, 29), isTrue);
    expect(at(9, 30), isFalse);
  });

  group('nextReminderOccurrence', () {
    // Le mardi 10 mars 2026.
    final tuesdayMorning = DateTime(2026, 3, 10, 9, 0);

    test('plus tard le même jour : aujourd\'hui', () {
      final next = nextReminderOccurrence(
        now: tuesdayMorning,
        weekday: DateTime.tuesday,
        minutesOfDay: 18 * 60,
      );

      expect(next, DateTime(2026, 3, 10, 18, 0));
    });

    test('heure déjà passée le même jour : la semaine suivante', () {
      final next = nextReminderOccurrence(
        now: tuesdayMorning,
        weekday: DateTime.tuesday,
        minutesOfDay: 7 * 60,
      );

      expect(next, DateTime(2026, 3, 17, 7, 0));
    });

    test('exactement maintenant : la semaine suivante (strictement après)', () {
      final next = nextReminderOccurrence(
        now: tuesdayMorning,
        weekday: DateTime.tuesday,
        minutesOfDay: 9 * 60,
      );

      expect(next, DateTime(2026, 3, 17, 9, 0));
    });

    test('un jour plus tard dans la semaine', () {
      final next = nextReminderOccurrence(
        now: tuesdayMorning,
        weekday: DateTime.friday,
        minutesOfDay: 7 * 60 + 30,
      );

      expect(next, DateTime(2026, 3, 13, 7, 30));
      expect(next.weekday, DateTime.friday);
    });

    test('un jour déjà passé cette semaine : la semaine suivante', () {
      final next = nextReminderOccurrence(
        now: tuesdayMorning,
        weekday: DateTime.monday,
        minutesOfDay: 7 * 60 + 30,
      );

      expect(next, DateTime(2026, 3, 16, 7, 30));
      expect(next.weekday, DateTime.monday);
    });

    test('franchit correctement une fin de mois et d\'année', () {
      final next = nextReminderOccurrence(
        now: DateTime(2026, 12, 30, 12), // mercredi
        weekday: DateTime.saturday,
        minutesOfDay: 8 * 60,
      );

      expect(next, DateTime(2027, 1, 2, 8, 0));
    });

    test('le résultat tombe toujours le bon jour, à la bonne heure, dans les 7 jours',
        () {
      for (var day = 1; day <= 14; day++) {
        final now = DateTime(2026, 3, day, 13, 17);
        for (var weekday = 1; weekday <= 7; weekday++) {
          final next = nextReminderOccurrence(
            now: now,
            weekday: weekday,
            minutesOfDay: 6 * 60 + 5,
          );
          expect(next.weekday, weekday);
          expect(next.hour, 6);
          expect(next.minute, 5);
          expect(next.isAfter(now), isTrue);
          expect(next.difference(now).inDays, lessThanOrEqualTo(7));
        }
      }
    });
  });

  group('FakeReminderScheduler', () {
    test('retient le plan synchronisé et les demandes de permission',
        () async {
      final scheduler = FakeReminderScheduler(permissionGranted: false);

      expect(await scheduler.requestPermission(), isFalse);
      expect(scheduler.permissionRequests, 1);

      await scheduler.sync(
        [
          Routine(
            id: 1,
            name: 'A',
            steps: _oneStep,
            reminders: [RoutineReminder.everyDay(hour: 9)],
          ),
        ],
        const ReminderTexts(
          body: 'b',
          startLabel: 's',
          snoozeLabel: 'z',
          channelName: 'c',
          channelDescription: 'd',
        ),
      );

      expect(scheduler.syncCount, 1);
      expect(scheduler.lastPlan, hasLength(7));
    });

    test('un appui simulé sur une notification se lit puis s\'efface', () {
      final scheduler = FakeReminderScheduler();

      scheduler.simulateNotificationTap(12);
      expect(scheduler.launchRequest.value, 12);

      scheduler.clearLaunchRequest();
      expect(scheduler.launchRequest.value, isNull);
    });
  });
}

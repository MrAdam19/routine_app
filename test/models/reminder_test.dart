import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';

void main() {
  group('RoutineReminder', () {
    test('heure et minute se déduisent des minutes depuis minuit', () {
      final reminder = RoutineReminder(
        minutesOfDay: 7 * 60 + 45,
        weekdays: const {DateTime.monday},
      );

      expect(reminder.hour, 7);
      expect(reminder.minute, 45);
    });

    test('le masque de jours fait un aller-retour fidèle', () {
      for (final days in [
        {DateTime.monday},
        {DateTime.sunday},
        {DateTime.monday, DateTime.wednesday, DateTime.friday},
        RoutineReminder.allWeekdays,
      ]) {
        final reminder = RoutineReminder(minutesOfDay: 0, weekdays: days);
        expect(RoutineReminder.weekdaysFromMask(reminder.weekdaysMask), days);
      }
    });

    test('lundi est le bit 0, dimanche le bit 6', () {
      expect(
        RoutineReminder(minutesOfDay: 0, weekdays: const {DateTime.monday})
            .weekdaysMask,
        1,
      );
      expect(
        RoutineReminder(minutesOfDay: 0, weekdays: const {DateTime.sunday})
            .weekdaysMask,
        64,
      );
    });

    test('everyDay couvre les sept jours', () {
      final reminder = RoutineReminder.everyDay(hour: 21, minute: 30);

      expect(reminder.isEveryDay, isTrue);
      expect(reminder.minutesOfDay, 21 * 60 + 30);
      expect(reminder.weekdaysMask, 127);
    });

    test('les jours hors de 1..7 sont ignorés', () {
      final reminder =
          RoutineReminder(minutesOfDay: 0, weekdays: const {0, 3, 8, -1});

      expect(reminder.weekdays, {3});
    });

    test('fromColumns renvoie null sans heure, sans jour, ou hors bornes', () {
      expect(RoutineReminder.fromColumns(null, 127), isNull);
      expect(RoutineReminder.fromColumns(480, 0), isNull);
      expect(RoutineReminder.fromColumns(480, null), isNull);
      expect(RoutineReminder.fromColumns(-1, 127), isNull);
      expect(RoutineReminder.fromColumns(24 * 60, 127), isNull);
    });

    test('fromColumns reconstruit un rappel valide', () {
      final reminder = RoutineReminder.fromColumns(8 * 60, 0x05);

      expect(reminder, isNotNull);
      expect(reminder!.hour, 8);
      expect(reminder.weekdays, {DateTime.monday, DateTime.wednesday});
    });

    test('deux rappels identiques sont égaux, deux différents non', () {
      final a = RoutineReminder(minutesOfDay: 480, weekdays: const {1, 2});
      final b = RoutineReminder(minutesOfDay: 480, weekdays: const {2, 1});
      final c = RoutineReminder(minutesOfDay: 481, weekdays: const {1, 2});

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.copyWith(minutesOfDay: 481), c);
    });
  });
}

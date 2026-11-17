import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/models/reminder.dart';

import 'package:routine_app/util/formatters.dart';

void main() {
  group('formatDurationShort', () {
    test('moins d\'une minute : en secondes', () {
      expect(formatDurationShort(5), '5 s');
      expect(formatDurationShort(45), '45 s');
    });

    test('minutes rondes', () {
      expect(formatDurationShort(60), '1 min');
      expect(formatDurationShort(600), '10 min');
    });

    test('minutes et secondes', () {
      expect(formatDurationShort(150), '2 min 30 s');
    });

    test('heures', () {
      expect(formatDurationShort(3600), '1 h');
      expect(formatDurationShort(3900), '1 h 05');
      expect(formatDurationShort(2 * 3600 + 30 * 60), '2 h 30');
    });
  });

  group('formatCountdown', () {
    test('minutes:secondes, secondes sur deux chiffres', () {
      expect(formatCountdown(0), '0:00');
      expect(formatCountdown(9), '0:09');
      expect(formatCountdown(92), '1:32');
      expect(formatCountdown(600), '10:00');
    });

    test('au-delà d\'une heure', () {
      expect(formatCountdown(3723), '1:02:03');
    });

    test('une valeur négative s\'affiche comme zéro', () {
      expect(formatCountdown(-4), '0:00');
    });
  });

  group('formatReminderSummary', () {
    Future<String> summarize(
      WidgetTester tester,
      RoutineReminder reminder, {
      Locale locale = const Locale('fr'),
    }) async {
      late String result;
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          result = formatReminderSummary(context, reminder);
          return const SizedBox();
        }),
      ));
      return result;
    }

    testWidgets('tous les jours', (tester) async {
      expect(
        await summarize(tester, RoutineReminder.everyDay(hour: 7, minute: 30)),
        '07:30 · tous les jours',
      );
    });

    testWidgets('du lundi au vendredi : "en semaine"', (tester) async {
      expect(
        await summarize(
          tester,
          RoutineReminder(minutesOfDay: 8 * 60, weekdays: const {1, 2, 3, 4, 5}),
        ),
        '08:00 · en semaine',
      );
    });

    testWidgets('samedi et dimanche : "le week-end"', (tester) async {
      expect(
        await summarize(
          tester,
          RoutineReminder(minutesOfDay: 10 * 60, weekdays: const {7, 6}),
        ),
        '10:00 · le week-end',
      );
    });

    testWidgets('autres combinaisons : la liste des jours, dans l\'ordre',
        (tester) async {
      expect(
        await summarize(
          tester,
          RoutineReminder(minutesOfDay: 18 * 60, weekdays: const {5, 1, 3}),
        ),
        '18:00 · lun., mer., ven.',
      );
    });

    testWidgets('en anglais', (tester) async {
      expect(
        await summarize(
          tester,
          RoutineReminder(minutesOfDay: 8 * 60, weekdays: const {1, 2, 3, 4, 5}),
          locale: const Locale('en'),
        ),
        '8:00 AM · weekdays',
      );
    });
  });
}

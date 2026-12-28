import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder.dart';

/// Durée courte, lisible d'un coup d'œil : "45 s", "2 min", "2 min 30 s",
/// "1 h", "1 h 05". "s", "min" et "h" sont les symboles internationaux,
/// compris dans toutes les langues de l'app : pas besoin de traduction.
String formatDurationShort(int seconds) {
  if (seconds < 60) return '$seconds s';
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final rest = seconds % 60;
  if (hours > 0) {
    if (minutes == 0) return '$hours h';
    return '$hours h ${minutes.toString().padLeft(2, '0')}';
  }
  if (rest == 0) return '$minutes min';
  return '$minutes min $rest s';
}

/// Résumé d'une routine (carte de l'accueil, en-tête de l'éditeur).
///
/// - aucune étape minutée : "4 étapes" ;
/// - toutes les étapes minutées : "4 étapes · 5 min", la durée prévue de la
///   routine ;
/// - seulement certaines : "4 étapes · minuteur : 1 min". Un "1 min" nu
///   laisserait croire que toute la routine tient en une minute, alors que
///   les étapes sans limite prennent le temps qu'elles prennent.
String formatRoutineSummary(
  AppLocalizations l, {
  required int stepCount,
  required int timedStepCount,
  required int timedSeconds,
}) {
  final steps = l.stepCount(stepCount);
  if (timedStepCount <= 0 || timedSeconds <= 0) return steps;
  final duration = formatDurationShort(timedSeconds);
  if (timedStepCount >= stepCount) return '$steps · $duration';
  return '$steps · ${l.routineTimersTotal(timedStepCount, duration)}';
}

/// Décompte d'un minuteur : "0:45", "12:03", "1:02:03".
String formatCountdown(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final hours = safe ~/ 3600;
  final minutes = (safe % 3600) ~/ 60;
  final rest = (safe % 60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$rest';
  }
  return '$minutes:$rest';
}

/// Heure d'un instant, au format de l'appareil (12 h / 24 h).
String formatTimeOfDay(BuildContext context, DateTime date) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(date),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// Heure d'un rappel, au format de l'appareil.
String formatReminderTime(BuildContext context, RoutineReminder reminder) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Titre d'un jour dans l'historique : "Aujourd'hui", "Hier", sinon la date
/// en toutes lettres ("lundi 3 novembre", avec l'année si ce n'est pas
/// l'année en cours).
String formatDayHeader(BuildContext context, DateTime day, {DateTime? now}) {
  final l = AppLocalizations.of(context);
  final today = now ?? DateTime.now();
  if (_sameDay(day, today)) return l.dayToday;
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  if (_sameDay(day, yesterday)) return l.dayYesterday;

  final locale = Localizations.localeOf(context).toLanguageTag();
  final format = day.year == today.year
      ? DateFormat.MMMMEEEEd(locale)
      : DateFormat.yMMMMEEEEd(locale);
  return format.format(day);
}

/// Date courte ("3 nov." / "Nov 3"), avec l'année si elle diffère.
String formatShortDate(BuildContext context, DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final locale = Localizations.localeOf(context).toLanguageTag();
  final format =
      date.year == today.year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale);
  return format.format(date);
}

/// Nom abrégé d'un jour de la semaine (1 = lundi … 7 = dimanche) dans la
/// langue courante : "lun.", "Mon"…
String weekdayShortName(BuildContext context, int weekday) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  // Le 1er janvier 2024 est un lundi.
  return DateFormat.E(locale).format(DateTime(2024, 1, weekday));
}

/// Nom complet d'un jour de la semaine, pour les lecteurs d'écran.
String weekdayFullName(BuildContext context, int weekday) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.EEEE(locale).format(DateTime(2024, 1, weekday));
}

bool _sameDays(Set<int> a, Set<int> b) =>
    a.length == b.length && a.containsAll(b);

/// Résumé d'un rappel : "07:30 · tous les jours", "07:30 · lun., mer.".
String formatReminderSummary(BuildContext context, RoutineReminder reminder) {
  final l = AppLocalizations.of(context);
  final time = formatReminderTime(context, reminder);
  final String days;
  if (reminder.isEveryDay) {
    days = l.reminderEveryDay;
  } else if (_sameDays(reminder.weekdays, const {1, 2, 3, 4, 5})) {
    days = l.reminderWeekdays;
  } else if (_sameDays(reminder.weekdays, const {6, 7})) {
    days = l.reminderWeekends;
  } else {
    final sorted = reminder.weekdays.toList()..sort();
    days = sorted.map((d) => weekdayShortName(context, d)).join(', ');
  }
  return '$time · $days';
}

import 'package:flutter/material.dart' show Icons;

import '../models/routine.dart';
import '../models/routine_run.dart';

/// Fenêtre autour de l'heure d'un rappel pendant laquelle sa routine est
/// proposée : un peu avant, et assez longtemps après pour ne pas disparaître
/// dès que l'heure est passée.
const Duration kSuggestBeforeReminder = Duration(hours: 1);
const Duration kSuggestAfterReminder = Duration(hours: 3);

/// Une routine "se fait d'habitude à cette heure-ci" quand elle a été
/// complétée au moins [kHabitMinRuns] fois à [kHabitWindow] près, au cours
/// des [kHabitDays] derniers jours.
const Duration kHabitWindow = Duration(minutes: 90);
const int kHabitMinRuns = 2;
const int kHabitDays = 30;

/// Après minuit, une routine terminée la veille au soir compte encore comme
/// faite : sinon, à 0 h 30, l'accueil reproposerait la routine du soir
/// bouclée à 23 h 50.
const Duration _justDone = Duration(hours: 6);

/// La routine à proposer en haut de l'accueil ("Maintenant"), ou `null`
/// quand il n'y a rien d'utile à proposer (tout est fait, ou rien ne
/// correspond à ce moment de la journée).
///
/// Une seule proposition, jamais un classement : le but est de retirer un
/// choix, pas d'en ajouter un. Et jamais de notion de retard : une routine
/// dont l'heure est passée depuis longtemps cesse simplement d'être
/// proposée.
///
/// Dans l'ordre :
/// 1. une routine dont un rappel tombe autour de maintenant ;
/// 2. une routine faite d'habitude à cette heure-ci ;
/// 3. la première de la liste (l'ordre choisi par la personne) qui n'est pas
///    déjà faite et dont ni le rappel ni l'icône n'évoquent un autre moment.
///
/// À égalité, l'ordre de la liste tranche. Fonction pure : [now] et
/// [recentRuns] sont fournis par l'appelant.
Routine? suggestRoutine({
  required List<Routine> routines,
  required List<RoutineRun> recentRuns,
  required DateTime now,
}) {
  final candidates = [
    for (final routine in routines)
      if (routine.id != null && routine.steps.isNotEmpty) routine,
  ];
  if (candidates.isEmpty) return null;

  final completions = <int, List<DateTime>>{};
  for (final run in recentRuns) {
    if (run.status != RunStatus.completed) continue;
    completions.putIfAbsent(run.routineId, () => []).add(run.endedAt);
  }
  List<DateTime> completionsOf(Routine r) => completions[r.id] ?? const [];

  return _nearReminder(candidates, completionsOf, now) ??
      _usualAtThisTime(candidates, completionsOf, now) ??
      _firstFitting(candidates, completionsOf, now);
}

Routine? _nearReminder(
  List<Routine> candidates,
  List<DateTime> Function(Routine) completionsOf,
  DateTime now,
) {
  Routine? best;
  Duration? bestDistance;
  for (final routine in candidates) {
    for (final reminder in routine.reminders) {
      // La veille et le lendemain aussi : à 0 h 15, le rappel de 23 h 45
      // d'hier est encore "maintenant".
      for (var dayOffset = -1; dayOffset <= 1; dayOffset++) {
        final at = DateTime(
          now.year,
          now.month,
          now.day + dayOffset,
          reminder.hour,
          reminder.minute,
        );
        if (!reminder.weekdays.contains(at.weekday)) continue;
        final sinceReminder = now.difference(at);
        if (sinceReminder > kSuggestAfterReminder ||
            sinceReminder < -kSuggestBeforeReminder) {
          continue;
        }
        // Déjà faite pour ce rappel-ci (éventuellement un peu en avance).
        // Un autre rappel plus tard dans la journée la reproposera.
        final windowStart = at.subtract(kSuggestBeforeReminder);
        if (completionsOf(routine).any((d) => !d.isBefore(windowStart))) {
          continue;
        }
        final distance = sinceReminder.abs();
        if (bestDistance == null || distance < bestDistance) {
          best = routine;
          bestDistance = distance;
        }
      }
    }
  }
  return best;
}

Routine? _usualAtThisTime(
  List<Routine> candidates,
  List<DateTime> Function(Routine) completionsOf,
  DateTime now,
) {
  final oldest = now.subtract(const Duration(days: kHabitDays));
  Routine? best;
  var bestCount = 0;
  for (final routine in candidates) {
    final done = completionsOf(routine);
    if (_isDoneForNow(done, now)) continue;
    final count = done
        .where((d) => d.isAfter(oldest) && _clockDistance(d, now) <= kHabitWindow)
        .length;
    if (count >= kHabitMinRuns && count > bestCount) {
      best = routine;
      bestCount = count;
    }
  }
  return best;
}

Routine? _firstFitting(
  List<Routine> candidates,
  List<DateTime> Function(Routine) completionsOf,
  DateTime now,
) {
  for (final routine in candidates) {
    if (_isDoneForNow(completionsOf(routine), now)) continue;
    // Un rappel existe mais pas autour de maintenant (sinon la règle 1
    // l'aurait trouvé) : cette routine a son moment à elle.
    if (routine.reminders.isNotEmpty) continue;
    if (!_iconFitsHour(routine.iconCodePoint, now.hour)) continue;
    return routine;
  }
  return null;
}

bool _isDoneForNow(List<DateTime> completions, DateTime now) =>
    completions.any(
      (d) =>
          (d.year == now.year && d.month == now.month && d.day == now.day) ||
          now.difference(d) < _justDone,
    );

/// Écart entre deux heures de la journée, sans tenir compte de la date :
/// 23 h 30 et 0 h 30 sont à une heure l'une de l'autre.
Duration _clockDistance(DateTime a, DateTime b) {
  const day = 24 * 60;
  final diff = ((a.hour * 60 + a.minute) - (b.hour * 60 + b.minute)).abs();
  return Duration(minutes: diff <= day - diff ? diff : day - diff);
}

/// Un soleil évoque le matin, une lune le soir : au tout premier lancement,
/// sans rappel ni historique, c'est le seul indice pour ne pas proposer la
/// "Routine du matin" à 21 h. Toute autre icône convient à toute heure.
bool _iconFitsHour(int? iconCodePoint, int hour) {
  if (iconCodePoint == Icons.wb_sunny_outlined.codePoint) {
    return hour >= 4 && hour < 12;
  }
  if (iconCodePoint == Icons.nightlight_outlined.codePoint ||
      iconCodePoint == Icons.bedtime_outlined.codePoint) {
    return hour >= 18 || hour < 4;
  }
  return true;
}

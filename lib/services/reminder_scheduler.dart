import 'package:flutter/foundation.dart';

import '../models/routine.dart';

/// Une notification hebdomadaire à programmer : un jour, une heure, pour
/// une routine. Un rappel "lundi, mercredi, vendredi à 7h30" donne trois
/// [PlannedReminder].
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.notificationId,
    required this.routineId,
    required this.routineName,
    required this.weekday,
    required this.minutesOfDay,
  });

  /// Identifiant stable de la notification côté système : reprogrammer avec
  /// le même id remplace l'ancienne au lieu d'en créer une seconde.
  final int notificationId;
  final int routineId;
  final String routineName;

  /// 1 = lundi … 7 = dimanche (convention `DateTime`).
  final int weekday;
  final int minutesOfDay;

  int get hour => minutesOfDay ~/ 60;
  int get minute => minutesOfDay % 60;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.notificationId == notificationId &&
      other.routineId == routineId &&
      other.routineName == routineName &&
      other.weekday == weekday &&
      other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode =>
      Object.hash(notificationId, routineId, routineName, weekday, minutesOfDay);

  @override
  String toString() =>
      'PlannedReminder(#$notificationId « $routineName », jour $weekday, $hour:$minute)';
}

/// Chaque routine dispose de 64 identifiants de notification : 8 par rappel
/// (les jours valent 1 à 7), pour un maximum de 5 rappels, et le tout
/// premier pour un rappel reporté. Rien ne se chevauche d'une routine à
/// l'autre, et les identifiants < 64 restent libres (aucune routine n'a
/// l'id 0).
const int _idsPerRoutine = 64;
const int _idsPerReminder = 8;

/// Identifiant de notification pour (routine, rang du rappel, jour).
int reminderNotificationId(int routineId, int reminderIndex, int weekday) =>
    routineId * _idsPerRoutine + reminderIndex * _idsPerReminder + weekday;

/// Identifiant du rappel reporté ("Dans 10 min") d'une routine : un seul à
/// la fois, reporter de nouveau remplace le précédent.
int snoozeNotificationId(int routineId) => routineId * _idsPerRoutine;

/// Identifiant de l'alerte de fin de minuteur (une seule routine à la fois).
const int kTimerNotificationId = 1;

/// Retrouve la routine visée à partir d'un identifiant de rappel.
int routineIdFromNotificationId(int notificationId) =>
    notificationId ~/ _idsPerRoutine;

/// Une notification en attente doit-elle être retirée ? Oui si elle ne
/// figure plus dans le plan ([plannedIds]), sauf un rappel que la personne
/// vient de reporter — tant que sa routine existe ([routineIds]) — et
/// l'alerte du minuteur en cours, qui ne sont pas des rappels planifiés.
bool isStaleNotification(int id, Set<int> plannedIds, Set<int> routineIds) {
  if (plannedIds.contains(id) || id == kTimerNotificationId) return false;
  final isSnooze = id % _idsPerRoutine == 0;
  return !(isSnooze && routineIds.contains(routineIdFromNotificationId(id)));
}

/// La liste complète des notifications qui devraient exister pour ces
/// routines. Fonction pure : c'est elle que les tests vérifient, la couche
/// plateforme se contente d'aligner le système sur ce plan.
List<PlannedReminder> planReminders(Iterable<Routine> routines) {
  final plan = <PlannedReminder>[];
  for (final routine in routines) {
    final id = routine.id;
    if (id == null || routine.steps.isEmpty) continue;
    final reminders = routine.reminders.take(kMaxRemindersPerRoutine).toList();
    // Deux rappels identiques ne feraient que deux notifications
    // superposées à la même minute.
    final seen = <(int, int)>{};
    for (var index = 0; index < reminders.length; index++) {
      final reminder = reminders[index];
      final weekdays = reminder.weekdays.toList()..sort();
      for (final weekday in weekdays) {
        if (!seen.add((weekday, reminder.minutesOfDay))) continue;
        plan.add(
          PlannedReminder(
            notificationId: reminderNotificationId(id, index, weekday),
            routineId: id,
            routineName: routine.name,
            weekday: weekday,
            minutesOfDay: reminder.minutesOfDay,
          ),
        );
      }
    }
  }
  return plan;
}

/// Prochaine occurrence de [weekday] à [minutesOfDay], strictement après
/// [now]. Travaille sur les composantes "calendrier" (année, mois, jour,
/// heure, minute) : l'appelant les réinterprète dans le fuseau de son choix,
/// ce qui évite toute arithmétique d'heures à travers un changement d'heure.
DateTime nextReminderOccurrence({
  required DateTime now,
  required int weekday,
  required int minutesOfDay,
}) {
  var candidate = DateTime(
    now.year,
    now.month,
    now.day,
    minutesOfDay ~/ 60,
    minutesOfDay % 60,
  );
  var daysAhead = (weekday - candidate.weekday) % 7;
  if (daysAhead == 0 && !candidate.isAfter(now)) daysAhead = 7;
  if (daysAhead > 0) {
    // Via le constructeur (et non `add(Duration(days: …))`) : ajouter 24 h
    // décalerait l'heure d'une heure les jours de changement d'heure.
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day + daysAhead,
      candidate.hour,
      candidate.minute,
    );
  }
  return candidate;
}

/// Un rappel dont l'heure vient de passer a pu ne pas encore être livré :
/// sans alarme précise, Android se laisse jusqu'à une heure. Le reprogrammer
/// à ce moment-là (à l'ouverture de l'app) l'effacerait pour aujourd'hui.
bool mayStillBeDelivered({
  required DateTime now,
  required int weekday,
  required int minutesOfDay,
}) {
  final next = nextReminderOccurrence(
    now: now,
    weekday: weekday,
    minutesOfDay: minutesOfDay,
  );
  final last = DateTime(
    next.year,
    next.month,
    next.day - 7,
    next.hour,
    next.minute,
  );
  return now.difference(last) < _deliveryMargin;
}

/// Une heure, plus de quoi absorber un appareil en veille profonde.
const _deliveryMargin = Duration(minutes: 90);

/// Textes fixes d'une notification de rappel, déjà traduits par l'appelant
/// (le planificateur n'a pas accès au `BuildContext`).
@immutable
class ReminderTexts {
  const ReminderTexts({
    required this.body,
    required this.startLabel,
    required this.snoozeLabel,
    required this.channelName,
    required this.channelDescription,
  });

  final String body;

  /// Boutons de la notification : "Commencer" et "Dans 10 min".
  final String startLabel;
  final String snoozeLabel;
  final String channelName;
  final String channelDescription;
}

/// Programme les rappels de routines sous forme de notifications locales.
abstract class ReminderScheduler {
  /// À appeler une fois au démarrage, avant tout autre appel.
  Future<void> init();

  /// Les notifications sont-elles autorisées pour l'app ?
  Future<bool> hasPermission();

  /// Demande l'autorisation à l'utilisateur si nécessaire. Renvoie `true`
  /// si les notifications sont autorisées à l'issue de l'appel.
  Future<bool> requestPermission();

  /// Aligne les notifications programmées sur les rappels de [routines] :
  /// programme ce qui manque, retire ce qui n'a plus lieu d'être.
  Future<void> sync(List<Routine> routines, ReminderTexts texts);

  /// Identifiant de la routine dont l'utilisateur vient de toucher la
  /// notification (ou son bouton "Commencer"), à ouvrir dès que possible ; `null` sinon. L'accueil
  /// l'écoute puis le remet à `null` via [clearLaunchRequest].
  ValueListenable<int?> get launchRequest;

  void clearLaunchRequest();
}

/// Planificateur inerte qui retient le dernier plan demandé — pour les
/// tests, les captures d'écran, et les plateformes sans notifications.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permissionGranted = true});

  bool permissionGranted;
  int initCount = 0;
  int permissionRequests = 0;
  int syncCount = 0;
  List<PlannedReminder> lastPlan = const [];

  final ValueNotifier<int?> _launchRequest = ValueNotifier<int?>(null);

  @override
  Future<void> init() async {
    initCount++;
  }

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> sync(List<Routine> routines, ReminderTexts texts) async {
    syncCount++;
    lastPlan = planReminders(routines);
  }

  @override
  ValueListenable<int?> get launchRequest => _launchRequest;

  @override
  void clearLaunchRequest() => _launchRequest.value = null;

  /// Simule un appui sur la notification de la routine [routineId].
  void simulateNotificationTap(int routineId) =>
      _launchRequest.value = routineId;
}

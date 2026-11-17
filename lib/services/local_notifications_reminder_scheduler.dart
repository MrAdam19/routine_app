import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/routine.dart';
import 'reminder_scheduler.dart';

/// Rappels réels, via des notifications locales Android. Tout se passe sur
/// l'appareil : aucun serveur de push, aucune donnée transmise.
///
/// Chaque appel plateforme est protégé : si les notifications sont
/// indisponibles (permission refusée, plateforme non prise en charge,
/// erreur du système), l'app continue de fonctionner normalement, sans
/// rappels.
class LocalNotificationsReminderScheduler implements ReminderScheduler {
  LocalNotificationsReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'routine_reminders';
  static const _payloadPrefix = 'routine:';

  /// Nom de la ressource `res/drawable/ic_stat_routine.xml` (silhouette
  /// monochrome, protégée du rétrécissement R8 par `res/raw/keep.xml`).
  static const _smallIcon = 'ic_stat_routine';

  final FlutterLocalNotificationsPlugin _plugin;
  final ValueNotifier<int?> _launchRequest = ValueNotifier<int?>(null);
  bool _ready = false;

  @override
  ValueListenable<int?> get launchRequest => _launchRequest;

  @override
  void clearLaunchRequest() => _launchRequest.value = null;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> init() async {
    if (!_supported || _ready) return;
    try {
      await _configureLocalTimeZone();

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_smallIcon),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _handlePayload(response.payload),
      );

      // L'app a-t-elle été lancée (à froid) par un appui sur un rappel ?
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        _handlePayload(launchDetails?.notificationResponse?.payload);
      }

      _ready = true;
    } catch (error) {
      debugPrint('Rappels indisponibles : $error');
    }
  }

  /// Les rappels se programment en heure locale "murale" : il faut donc
  /// connaître le fuseau de l'appareil, pour qu'un rappel de 7h30 reste à
  /// 7h30 après un changement d'heure.
  Future<void> _configureLocalTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (error) {
      // Fuseau inconnu de la base embarquée : on reste en UTC. Les rappels
      // sonnent quand même au bon instant (voir [_toZoned]), au prix d'un
      // décalage d'une heure au prochain changement d'heure, corrigé à la
      // synchronisation suivante (chaque ouverture de l'app).
      debugPrint('Fuseau horaire local introuvable : $error');
    }
  }

  void _handlePayload(String? payload) {
    if (payload == null || !payload.startsWith(_payloadPrefix)) return;
    final routineId = int.tryParse(payload.substring(_payloadPrefix.length));
    if (routineId != null) _launchRequest.value = routineId;
  }

  @override
  Future<bool> hasPermission() async {
    if (!_supported) return false;
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (error) {
      debugPrint('État des notifications illisible : $error');
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    try {
      final granted = await _android?.requestNotificationsPermission();
      return granted ?? await hasPermission();
    } catch (error) {
      debugPrint('Demande de permission impossible : $error');
      return false;
    }
  }

  @override
  Future<void> sync(List<Routine> routines, ReminderTexts texts) async {
    if (!_supported || !_ready) return;
    try {
      final plan = planReminders(routines);
      final plannedIds = {for (final item in plan) item.notificationId};

      // Retire d'abord ce qui n'est plus voulu (routine supprimée, jour
      // décoché, rappel désactivé)…
      final pending = await _plugin.pendingNotificationRequests();
      for (final request in pending) {
        if (!plannedIds.contains(request.id)) {
          await _plugin.cancel(id: request.id);
        }
      }

      // … puis (re)programme tout le plan : même identifiant = remplacement,
      // ce qui met aussi à jour un nom de routine ou une heure modifiés.
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          texts.channelName,
          channelDescription: texts.channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          category: AndroidNotificationCategory.reminder,
        ),
      );
      final now = DateTime.now();
      for (final item in plan) {
        final next = nextReminderOccurrence(
          now: now,
          weekday: item.weekday,
          minutesOfDay: item.minutesOfDay,
        );
        await _plugin.zonedSchedule(
          id: item.notificationId,
          title: item.routineName,
          body: texts.body,
          scheduledDate: _toZoned(next),
          notificationDetails: details,
          // Inexact par choix : pas de permission "alarme exacte" à
          // demander, et un rappel doux tolère quelques minutes d'écart.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: '$_payloadPrefix${item.routineId}',
        );
      }
    } catch (error) {
      debugPrint('Synchronisation des rappels impossible : $error');
    }
  }

  /// Convertit une date "murale" locale en date du fuseau configuré. Si le
  /// fuseau de l'appareil n'a pas pu être déterminé (`tz.local` resté en
  /// UTC), on passe par l'instant absolu pour que le rappel sonne au bon
  /// moment malgré tout.
  tz.TZDateTime _toZoned(DateTime local) {
    if (tz.local.name == 'UTC') {
      return tz.TZDateTime.from(local, tz.UTC);
    }
    return tz.TZDateTime(
      tz.local,
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    );
  }
}

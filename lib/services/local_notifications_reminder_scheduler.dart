import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/routine.dart';
import 'notification_payload.dart';
import 'reminder_scheduler.dart';

const _reminderChannelId = 'routine_reminders';
const _startActionId = 'start';
const _snoozeActionId = 'snooze';
const _snoozeDelay = Duration(minutes: 10);

/// Apparence d'un rappel, partagée par la programmation normale et par le
/// report, qui s'exécute sans l'app.
NotificationDetails _reminderDetails(NotificationPayload payload) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      _reminderChannelId,
      payload.channelName,
      channelDescription: payload.channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      category: AndroidNotificationCategory.reminder,
      actions: [
        AndroidNotificationAction(
          _startActionId,
          payload.startLabel,
          showsUserInterface: true,
        ),
        AndroidNotificationAction(_snoozeActionId, payload.snoozeLabel),
      ],
    ),
  );
}

/// "Dans 10 min" : Android appelle cette fonction en arrière-plan, sans
/// ouvrir l'app ni disposer de son état. Tout ce dont elle a besoin est
/// dans la notification elle-même.
///
/// `vm:entry-point` : appelée depuis le code natif, elle serait sinon
/// retirée du build release.
@pragma('vm:entry-point')
Future<void> handleBackgroundNotificationAction(
  NotificationResponse response,
) async {
  if (response.actionId != _snoozeActionId) return;
  final payload = NotificationPayload.fromString(response.payload);
  if (payload == null || !payload.canSnooze) return;
  try {
    // Hors de l'app, rien n'a encore relié les plugins à leur code Android.
    DartPluginRegistrant.ensureInitialized();
    final plugin = FlutterLocalNotificationsPlugin();
    final exact = await plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.canScheduleExactNotifications() ??
        false;
    await plugin.zonedSchedule(
      id: snoozeNotificationId(payload.routineId),
      title: payload.title,
      body: payload.body,
      // Un instant absolu : inutile de connaître le fuseau de l'appareil.
      scheduledDate: tz.TZDateTime.from(
        DateTime.now().add(_snoozeDelay),
        tz.UTC,
      ),
      notificationDetails: _reminderDetails(payload),
      // Précis si Android le permet déjà, comme les autres rappels.
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload.toString(),
    );
  } catch (error) {
    debugPrint('Report du rappel impossible : $error');
  }
}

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
        onDidReceiveBackgroundNotificationResponse:
            handleBackgroundNotificationAction,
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

  void _handlePayload(String? raw) {
    final payload = NotificationPayload.fromString(raw);
    if (payload != null) _launchRequest.value = payload.routineId;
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
      final routineIds = {
        for (final routine in routines)
          if (routine.id != null && routine.steps.isNotEmpty) routine.id!,
      };

      // Retire d'abord ce qui n'est plus voulu (routine supprimée, jour
      // décoché, rappel désactivé)…
      final pending = await _plugin.pendingNotificationRequests();
      for (final request in pending) {
        if (isStaleNotification(request.id, plannedIds, routineIds)) {
          await _plugin.cancel(id: request.id);
        }
      }

      // … puis (re)programme tout le plan : même identifiant = remplacement,
      // ce qui met aussi à jour un nom de routine ou une heure modifiés.
      final payloads = {for (final r in pending) r.id: r.payload};
      final now = DateTime.now();
      var exact = await _canScheduleExact();
      for (final item in plan) {
        final next = nextReminderOccurrence(
          now: now,
          weekday: item.weekday,
          minutesOfDay: item.minutesOfDay,
        );
        final payload = NotificationPayload(
          routineId: item.routineId,
          minutesOfDay: item.minutesOfDay,
          title: item.routineName,
          body: texts.body,
          startLabel: texts.startLabel,
          snoozeLabel: texts.snoozeLabel,
          channelName: texts.channelName,
          channelDescription: texts.channelDescription,
        );
        if (payloads[item.notificationId] == payload.toString() &&
            mayStillBeDelivered(
              now: now,
              weekday: item.weekday,
              minutesOfDay: item.minutesOfDay,
            )) {
          continue;
        }

        Future<void> schedule(AndroidScheduleMode mode) {
          return _plugin.zonedSchedule(
            id: item.notificationId,
            title: item.routineName,
            body: texts.body,
            scheduledDate: _toZoned(next),
            notificationDetails: _reminderDetails(payload),
            androidScheduleMode: mode,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            payload: payload.toString(),
          );
        }

        if (exact) {
          try {
            await schedule(AndroidScheduleMode.exactAllowWhileIdle);
            continue;
          } on PlatformException catch (error) {
            // Autorisation retirée à l'instant : mieux vaut un rappel
            // approximatif que pas de rappel.
            debugPrint('Alarme précise refusée : $error');
            exact = false;
          }
        }
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      }
    } catch (error) {
      debugPrint('Synchronisation des rappels impossible : $error');
    }
  }

  /// Sans alarme précise, Android peut livrer un rappel jusqu'à une heure
  /// après celle qui a été choisie. On s'en sert donc quand elle est déjà
  /// permise (d'office jusqu'à Android 13), sans jamais la demander pour un
  /// simple rappel.
  Future<bool> _canScheduleExact() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (error) {
      debugPrint('État des alarmes illisible : $error');
      return false;
    }
  }

  /// Convertit une date "murale" locale en date du fuseau configuré. Si le
  /// fuseau de l'appareil n'a pas pu être déterminé (`tz.local` resté en
  /// UTC), on passe par l'instant absolu pour que le rappel sonne au bon
  /// moment malgré tout.
  tz.TZDateTime _toZoned(DateTime local) {
    if (identical(tz.local, tz.UTC)) {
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

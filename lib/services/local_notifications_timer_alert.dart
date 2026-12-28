import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'notification_payload.dart';
import 'reminder_scheduler.dart' show kTimerNotificationId;
import 'timer_alert.dart';

/// Alerte de fin de minuteur réelle : une notification Android programmée à
/// l'heure exacte. Suppose que `LocalNotificationsReminderScheduler.init` a
/// déjà préparé les notifications.
///
/// Comme pour les rappels, une erreur du système n'interrompt jamais la
/// routine : il n'y a simplement pas d'alerte.
class LocalNotificationsTimerAlert implements TimerAlert {
  LocalNotificationsTimerAlert({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Le carillon de l'app, copié dans `res/raw/` : une notification ne peut
  /// pas lire un fichier de `assets/`.
  static const _sound = RawResourceAndroidNotificationSound('timer_end');

  final FlutterLocalNotificationsPlugin _plugin;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> isAllowed() async {
    if (!_supported) return false;
    try {
      return (await _android?.areNotificationsEnabled() ?? false) &&
          (await _android?.canScheduleExactNotifications() ?? false);
    } catch (error) {
      debugPrint('État des alarmes illisible : $error');
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    try {
      // Les notifications d'abord : sans elles, inutile d'envoyer la
      // personne dans les réglages d'Android pour les alarmes.
      await _android?.requestNotificationsPermission();
      if (!(await _android?.areNotificationsEnabled() ?? false)) return false;
      await _android?.requestExactAlarmsPermission();
      return await isAllowed();
    } catch (error) {
      debugPrint('Demande d\'alarme impossible : $error');
      return false;
    }
  }

  @override
  Future<bool> schedule({
    required DateTime at,
    required int routineId,
    required TimerAlertTexts texts,
    required bool sound,
    required bool vibrate,
  }) async {
    if (!await isAllowed()) return false;
    try {
      await _plugin.zonedSchedule(
        id: kTimerNotificationId,
        title: texts.title,
        body: texts.body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            // Android fige le son et la vibration d'un canal à sa
            // création : un canal par combinaison des réglages de l'app.
            'timer_end_${sound ? 1 : 0}${vibrate ? 1 : 0}',
            texts.channelName,
            channelDescription: texts.channelDescription,
            importance: sound || vibrate
                ? Importance.high
                : Importance.low,
            priority: sound || vibrate ? Priority.high : Priority.low,
            category: AndroidNotificationCategory.alarm,
            playSound: sound,
            sound: sound ? _sound : null,
            enableVibration: vibrate,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: NotificationPayload(routineId: routineId).toString(),
      );
      return true;
    } catch (error) {
      debugPrint('Alerte de minuteur impossible : $error');
      return false;
    }
  }

  @override
  Future<void> cancel() async {
    if (!_supported) return;
    try {
      await _plugin.cancel(id: kTimerNotificationId);
    } catch (error) {
      debugPrint('Retrait de l\'alerte impossible : $error');
    }
  }
}

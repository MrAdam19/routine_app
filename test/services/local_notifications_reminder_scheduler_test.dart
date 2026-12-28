import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/services/local_notifications_reminder_scheduler.dart';
import 'package:routine_app/services/reminder_scheduler.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

const _texts = ReminderTexts(
  body: 'corps',
  startLabel: 'Commencer',
  snoozeLabel: 'Dans 10 min',
  channelName: 'Rappels',
  channelDescription: 'Rappels de routines',
);

/// Ce que l'app demande vraiment à Android, vu depuis le canal du plugin.
void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized()
      .defaultBinaryMessenger;

  /// Précision demandée pour chaque rappel accepté par Android.
  late List<String> modes;

  /// Ce qu'Android garde en attente, comme sur un vrai appareil.
  late Map<int, Map<String, Object?>> pending;
  late bool? alarmsAllowed;
  late bool refuseExact;

  setUp(() {
    modes = [];
    pending = {};
    alarmsAllowed = true;
    refuseExact = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case 'initialize':
          return true;
        case 'pendingNotificationRequests':
          return pending.values.toList();
        case 'canScheduleExactNotifications':
          return alarmsAllowed;
        case 'zonedSchedule':
          final args = call.arguments as Map;
          final android = args['platformSpecifics'] as Map;
          final mode = android['scheduleMode'] as String;
          if (refuseExact && mode.startsWith('exact')) {
            throw PlatformException(code: 'exact_alarms_not_permitted');
          }
          modes.add(mode);
          pending[args['id'] as int] = {
            for (final key in ['id', 'title', 'body', 'payload'])
              key: args[key],
          };
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  Future<void> sync([RoutineReminder? reminder]) async {
    final scheduler = LocalNotificationsReminderScheduler();
    await scheduler.init();
    await scheduler.sync(
      [
        Routine(
          id: 3,
          name: 'Matin',
          reminders: [
            reminder ??
                RoutineReminder(minutesOfDay: 480, weekdays: const {1, 2}),
          ],
          steps: const [RoutineStep(routineId: 3, label: 'Un', orderIndex: 0)],
        ),
      ],
      _texts,
    );
  }

  test('alarmes permises : les rappels sonnent à l\'heure pile', () async {
    await sync();
    expect(modes, ['exactAllowWhileIdle', 'exactAllowWhileIdle']);
  });

  test('alarmes refusées ou état inconnu : à peu près à l\'heure', () async {
    for (final answer in [false, null]) {
      modes = [];
      alarmsAllowed = answer;
      await sync();
      expect(modes, ['inexactAllowWhileIdle', 'inexactAllowWhileIdle']);
    }
  });

  test('permission retirée entre-temps : aucun rappel n\'est perdu', () async {
    refuseExact = true;
    await sync();
    expect(modes, ['inexactAllowWhileIdle', 'inexactAllowWhileIdle']);
  });

  group('app rouverte juste après l\'heure d\'un rappel', () {
    /// Un rappel dont l'heure est passée depuis [ago], pour ce seul jour.
    RoutineReminder due(Duration ago) {
      final at = DateTime.now().subtract(ago);
      return RoutineReminder(
        minutesOfDay: at.hour * 60 + at.minute,
        weekdays: {at.weekday},
      );
    }

    test('Android ne l\'a peut-être pas encore livré : on n\'y touche pas',
        () async {
      final reminder = due(const Duration(minutes: 10));
      await sync(reminder);
      expect(modes, hasLength(1));

      await sync(reminder);
      expect(modes, hasLength(1));
    });

    test('heure changée entre-temps : reprogrammé', () async {
      await sync(due(const Duration(minutes: 20)));
      await sync(due(const Duration(minutes: 10)));
      expect(modes, hasLength(2));
    });

    test('heure passée depuis longtemps : reprogrammé comme d\'habitude',
        () async {
      final reminder = due(const Duration(hours: 3));
      await sync(reminder);
      await sync(reminder);
      expect(modes, hasLength(2));
    });
  });
}

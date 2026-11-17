import 'package:flutter/material.dart';

import 'app.dart';
import 'data/active_run_store.dart';
import 'data/routine_repository.dart';
import 'data/settings_controller.dart';
import 'services/app_services.dart';
import 'services/feedback_player.dart';
import 'services/local_notifications_reminder_scheduler.dart';
import 'services/screen_awake.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Chargés avant le premier affichage : le thème et la langue choisis
  // s'appliquent dès la première image, sans flash du thème par défaut.
  final settings = await SettingsController.load();

  runApp(
    RoutineApp(
      services: AppServices(
        repository: RoutineRepository(),
        activeRunStore: ActiveRunStore(),
        settings: settings,
        reminders: LocalNotificationsReminderScheduler(),
        screenAwake: const WakelockScreenAwake(),
        feedback: DeviceFeedbackPlayer(settings),
      ),
    ),
  );
}

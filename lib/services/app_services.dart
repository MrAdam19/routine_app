import '../data/active_run_store.dart';
import '../data/routine_repository.dart';
import '../data/settings_controller.dart';
import 'backup_files.dart';
import 'feedback_player.dart';
import 'photo_store.dart';
import 'reminder_scheduler.dart';
import 'screen_awake.dart';
import 'step_speaker.dart';
import 'timer_alert.dart';

/// Tout ce dont les écrans ont besoin en dehors de leur propre état :
/// stockage, réglages, et les quelques services qui touchent à la
/// plateforme (notifications, son, voix, photos, fichiers, veille de
/// l'écran). Passé explicitement
/// de l'app aux écrans — pas de singleton global — pour que chaque test
/// puisse fournir ses propres doublures.
class AppServices {
  const AppServices({
    required this.repository,
    required this.activeRunStore,
    required this.settings,
    required this.reminders,
    required this.screenAwake,
    required this.feedback,
    required this.timerAlert,
    required this.speaker,
    required this.photos,
    required this.backupFiles,
    this.clock = DateTime.now,
  });

  final RoutineRepository repository;
  final ActiveRunStore activeRunStore;
  final SettingsController settings;
  final ReminderScheduler reminders;
  final ScreenAwake screenAwake;
  final FeedbackPlayer feedback;
  final TimerAlert timerAlert;
  final StepSpeaker speaker;
  final PhotoStore photos;
  final BackupFiles backupFiles;

  /// Source de l'heure courante. Injectable pour que les tests du minuteur
  /// avancent le temps sans attendre réellement.
  final DateTime Function() clock;
}

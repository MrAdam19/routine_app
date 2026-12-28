import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/data/settings_controller.dart';
import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/services/app_services.dart';
import 'package:routine_app/services/backup_files.dart';
import 'package:routine_app/services/feedback_player.dart';
import 'package:routine_app/services/photo_store.dart';
import 'package:routine_app/services/reminder_scheduler.dart';
import 'package:routine_app/services/screen_awake.dart';
import 'package:routine_app/services/step_speaker.dart';
import 'package:routine_app/services/timer_alert.dart';
import 'package:routine_app/theme/app_theme.dart';

/// À appeler une fois par fichier de test (dans `setUpAll`) : bascule
/// sqflite sur son implémentation FFI en mémoire, seule à fonctionner sous
/// `flutter test` sans émulateur.
void initSqfliteFfi() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Un dépôt adossé à une base ":memory:" fraîche et isolée. Ne jamais
/// utiliser `DatabaseHelper.instance` (le singleton de prod) dans les
/// tests : il partagerait un état entre eux.
RoutineRepository newTestRepository() =>
    RoutineRepository(helper: DatabaseHelper.forTesting());

/// À appeler dans `setUp` avant tout écran qui touche `ActiveRunStore`
/// (via `shared_preferences`) : sans ça, le plugin réel n'a pas
/// d'implémentation sous `flutter test`.
void resetMockSharedPreferences([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
}

/// Horloge que le test fait avancer à la main — le minuteur du lecteur lit
/// l'heure à travers `AppServices.clock`, jamais `DateTime.now()` en direct.
class FakeClock {
  FakeClock([DateTime? start]) : now = start ?? DateTime(2026, 3, 10, 9, 0);

  DateTime now;

  DateTime call() => now;

  void advance(Duration duration) => now = now.add(duration);
}

/// Les services de l'app avec leurs doublures de test, plus un accès direct
/// à chacune pour les vérifications.
class TestServices {
  TestServices({RoutineRepository? repository, FakeClock? clock})
      : repository = repository ?? newTestRepository(),
        clock = clock ?? FakeClock();

  final RoutineRepository repository;
  final FakeClock clock;
  final ActiveRunStore activeRunStore = ActiveRunStore();
  final SettingsController settings = SettingsController.inMemory();
  final FakeReminderScheduler reminders = FakeReminderScheduler();
  final FakeScreenAwake screenAwake = FakeScreenAwake();
  final FakeFeedbackPlayer feedback = FakeFeedbackPlayer();
  final FakeTimerAlert timerAlert = FakeTimerAlert();
  final FakeStepSpeaker speaker = FakeStepSpeaker();
  final FakePhotoStore photos = FakePhotoStore();
  final FakeBackupFiles backupFiles = FakeBackupFiles();

  late final AppServices app = AppServices(
    repository: repository,
    activeRunStore: activeRunStore,
    settings: settings,
    reminders: reminders,
    screenAwake: screenAwake,
    feedback: feedback,
    timerAlert: timerAlert,
    speaker: speaker,
    photos: photos,
    backupFiles: backupFiles,
    clock: clock.call,
  );
}

/// Emballe un écran dans un `MaterialApp` minimal (thème, Navigator,
/// traductions) — condition nécessaire pour que `Scaffold`, `showDialog`,
/// `AppLocalizations.of`, etc. fonctionnent en test. En français par
/// défaut, comme les textes attendus par la plupart des tests.
Widget wrapForTest(
  Widget child, {
  Locale locale = const Locale('fr'),
  ThemeData? theme,
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  return MaterialApp(
    navigatorKey: navigatorKey,
    locale: locale,
    theme: theme ?? AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

/// À appeler après toute action qui déclenche une requête `sqflite`
/// (chargement initial, sauvegarde, suppression, historique…) : attend
/// qu'elle se termine réellement, puis rejoue une frame.
///
/// Deux pièges se cumulent ici, chacun suffisant à bloquer un test :
/// - `sqflite_common_ffi` exécute ses requêtes sur un isolate
///   d'arrière-plan ; l'horloge synthétique de `tester.pump(duration)`
///   n'avance jamais le temps réel, donc les messages inter-isolate
///   n'arrivent jamais tant qu'on reste dans cette horloge simulée — d'où
///   `tester.runAsync`, qui laisse s'exécuter du vrai code asynchrone.
/// - tant que cette requête est en vol, les écrans affichent un
///   `CircularProgressIndicator` indéterminé, dont l'animation tourne en
///   boucle par conception : `tester.pumpAndSettle()` ne s'en remet
///   jamais et échoue par timeout. Ne jamais appeler `pumpAndSettle()`
///   avant d'être passé par ici.
///
/// Plusieurs tours courts plutôt qu'une seule longue attente : une action
/// qui alterne base de données et `shared_preferences` (supprimer une
/// routine *puis* effacer sa pause *puis* recharger la liste) a besoin, à
/// chaque passage de l'un à l'autre, d'un `pump()` pour faire avancer les
/// microtâches de l'horloge simulée, puis de nouveau de temps réel pour la
/// requête suivante. Recharger l'accueil enchaîne à lui seul quatre
/// requêtes et une lecture des préférences : le nombre de tours compte plus
/// que leur durée.
///
/// Suppose une base déjà ouverte — voir [warmUpDatabase].
Future<void> settleAfterDb(WidgetTester tester) async {
  for (var round = 0; round < 12; round++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump();
  }
  // Laisse une éventuelle animation de route/dialogue en cours (finie) se
  // terminer avant de rendre la main — sans risque de boucle infinie,
  // contrairement à `pumpAndSettle`.
  await tester.pump(const Duration(milliseconds: 300));
}

/// Ouvre la base avant d'afficher un écran. La toute première ouverture
/// démarre un isolate et crée le schéma : mesuré à ~300 ms réelles, contre
/// ~20 ms pour une requête sur une base déjà ouverte. Sans cet appel, un
/// écran qui toucherait la base pour la première fois *pendant* le test
/// (ex. le lecteur au moment d'enregistrer un passage) dépasserait la
/// fenêtre de [settleAfterDb]. Dans l'app réelle, l'accueil a toujours
/// ouvert la base avant tout autre écran.
Future<void> warmUpDatabase(WidgetTester tester, RoutineRepository repository) =>
    real(tester, repository.countRoutines);

/// Exécute un appel direct au dépôt/aux préférences depuis le *corps* d'un
/// test (préparation de données, avant `pumpWidget`) : nécessaire pour la
/// même raison que [settleAfterDb] — un `await` "nu" dans un `testWidgets`
/// ne laisse jamais l'isolate d'arrière-plan de `sqflite_common_ffi`
/// répondre, faute de passer par `tester.runAsync`.
Future<T> real<T>(WidgetTester tester, Future<T> Function() action) async {
  final result = await tester.runAsync(action);
  return result as T;
}

/// Donne à la surface de test la taille d'un téléphone en portrait
/// (360 × 780 points logiques) au lieu du 800 × 600 par défaut de
/// `flutter_test`, plus proche d'une tablette en paysage : les mises en
/// page se vérifient ainsi à la largeur où elles seront réellement vues.
void usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

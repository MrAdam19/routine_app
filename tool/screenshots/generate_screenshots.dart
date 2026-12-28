// Génère les captures d'écran de la fiche Play Store (voir
// PLAY_STORE_LISTING.md) en rendant les vrais écrans de l'app à travers le
// harnais de test Flutter (même moteur de rendu qu'un appareil réel), faute
// d'émulateur ou d'appareil physique disponible dans cet environnement.
// Volontairement en dehors de test/ : ce n'est pas un test, ça écrit des
// fichiers sur disque.
//
// Lancer avec : flutter test tool/screenshots/generate_screenshots.dart
//
// Sorties (1080 × 1920 px, soit un téléphone de 360 × 640 points à la
// densité 3 — les proportions réelles d'un écran de téléphone) :
//   screenshots/*.png        français, thème clair
//   screenshots/dark/*.png   français, thème sombre
//   screenshots/en/*.png     anglais, thème clair
//   screenshots/chromebook/*.png et screenshots/en/chromebook/*.png
//                            1920 × 1080 px, soit un écran de 1280 × 720
//                            points
//
// Une autre langue de l'app (téléphone et Chromebook, thème clair, dans
// screenshots/de/) :
//   flutter test --dart-define=LANGUAGE=de \
//       tool/screenshots/generate_screenshots.dart
//
// Chemins de polices en dur (_loadRealFonts) : spécifiques à
// l'environnement où ce script a été écrit. Sur une autre machine,
// ajuster vers un Roboto TTF local (ex. `fonts-roboto` sous Debian/Ubuntu)
// et le MaterialIcons-Regular.otf du SDK Flutter installé
// (flutter/bin/cache/artifacts/material_fonts/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/data/seed_data.dart';
import 'package:routine_app/data/settings_controller.dart';
import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/badges_screen.dart';
import 'package:routine_app/screens/history_screen.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/screens/routine_player_screen.dart';
import 'package:routine_app/screens/settings_screen.dart';
import 'package:routine_app/services/app_services.dart';
import 'package:routine_app/services/backup_files.dart';
import 'package:routine_app/services/feedback_player.dart';
import 'package:routine_app/services/photo_store.dart';
import 'package:routine_app/services/reminder_scheduler.dart';
import 'package:routine_app/services/screen_awake.dart';
import 'package:routine_app/services/step_speaker.dart';
import 'package:routine_app/services/timer_alert.dart';
import 'package:routine_app/theme/app_theme.dart';

const _outputDir = 'screenshots';

/// Une seule langue à la demande ; vide = toutes les séries de la fiche.
const _onlyLanguage = String.fromEnvironment('LANGUAGE');
const _logicalSize = Size(360, 640);
const _pixelRatio = 3.0;

/// Écran d'un Chromebook courant.
const _chromebookSize = Size(1280, 720);
const _chromebookPixelRatio = 1.5;

/// "Maintenant" pour toutes les captures : des dates stables d'une
/// génération à l'autre (un mardi matin).
final _now = DateTime(2026, 3, 10, 9, 41);

final _boundaryKey = GlobalKey();

Future<void> _loadRealFonts() async {
  const robotoDir = '/mnt/chromeos/fonts/roboto';
  final robotoLoader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$robotoDir/Roboto-$weight.ttf').readAsBytesSync();
    robotoLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await robotoLoader.load();

  const iconsPath =
      '/home/adampinaud/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final iconBytes = File(iconsPath).readAsBytesSync();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(iconBytes.buffer)));
  await iconLoader.load();
}

/// Un jeu de services autonome par série de captures : base en mémoire,
/// horloge figée (avançable), aucune vraie notification ni vibration.
class _Scene {
  _Scene()
      : repository = RoutineRepository(helper: DatabaseHelper.forTesting()),
        settings = SettingsController.inMemory();

  final RoutineRepository repository;
  final SettingsController settings;
  final ActiveRunStore activeRunStore = ActiveRunStore();
  final FakePhotoStore photos = FakePhotoStore();
  DateTime clock = _now;

  late final AppServices services = AppServices(
    repository: repository,
    activeRunStore: activeRunStore,
    settings: settings,
    reminders: FakeReminderScheduler(),
    screenAwake: FakeScreenAwake(),
    feedback: FakeFeedbackPlayer(),
    timerAlert: FakeTimerAlert(),
    speaker: FakeStepSpeaker(),
    photos: photos,
    backupFiles: FakeBackupFiles(),
    clock: () => clock,
  );
}

class _Shooter {
  _Shooter(this.tester,
      {required this.locale, required this.theme, this.subdir});

  final WidgetTester tester;
  final Locale locale;
  final ThemeData theme;
  final String? subdir;

  /// Attend la fin des requêtes sqflite (voir test/widget/test_helpers.dart
  /// pour le pourquoi de `runAsync` et l'interdiction de `pumpAndSettle`).
  Future<void> settle() async {
    for (var round = 0; round < 6; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
    }
    // Laisse finir transitions de page et ondulations d'appui.
    await tester.pump(const Duration(seconds: 1));
  }

  /// Fait défiler jusqu'à amener [finder] à [top] points du haut de l'écran.
  Future<void> scrollToTop(Finder finder, {double top = 72}) async {
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(finder, 200, scrollable: list);
    await tester.pump();
    final offset = tester.getTopLeft(finder).dy - top;
    final position = tester.state<ScrollableState>(list).position;
    position.jumpTo(
      (position.pixels + offset).clamp(0, position.maxScrollExtent),
    );
    await settle();
  }

  Future<void> show(Widget screen) async {
    // Une clé neuve à chaque écran : sans elle, Flutter réutiliserait l'état
    // de l'écran précédent quand deux captures se suivent sur le même type.
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: MaterialApp(
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await settle();
  }

  Future<void> capture(String name) async {
    final boundary = _boundaryKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final dir = subdir == null ? _outputDir : '$_outputDir/$subdir';
    // Le vrai I/O fichier doit lui aussi rester DANS runAsync : comme pour
    // sqflite_common_ffi, un `await` "nu" en dehors ne se résout jamais sous
    // `flutter test`.
    await tester.runAsync(() async {
      Directory(dir).createSync(recursive: true);
      final image =
          await boundary.toImage(pixelRatio: tester.view.devicePixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$dir/$name.png').writeAsBytes(byteData!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('Écrit $dir/$name.png');
  }
}

/// Remplit une base de démonstration : les routines d'exemple (avec un
/// rappel sur la première), et un historique crédible sur quelques jours.
Future<List<Routine>> _populate(
  WidgetTester tester,
  _Scene scene,
  String languageCode,
) async {
  final repository = scene.repository;
  await tester.runAsync(() async {
    await insertDemoRoutines(repository, languageCode: languageCode);
    final routines = await repository.getAllRoutines();
    await repository.updateRoutine(
      routines[0].copyWith(
        reminders: [
          RoutineReminder(
            minutesOfDay: 7 * 60 + 30,
            weekdays: const {1, 2, 3, 4, 5},
          ),
          RoutineReminder(
            minutesOfDay: 9 * 60 + 30,
            weekdays: const {6, 7},
          ),
        ],
      ),
    );
    await repository.updateRoutine(
      routines[1].copyWith(
        reminders: [RoutineReminder.everyDay(hour: 21, minute: 30)],
      ),
    );
  });
  return (await tester.runAsync(repository.getAllRoutines))!;
}

Future<void> _addHistory(
  WidgetTester tester,
  _Scene scene,
  List<Routine> routines,
) async {
  final morning = routines[0];
  final evening = routines[1];
  final leaving = routines[2];

  // (jours avant "maintenant", heure, minute, routine, statut, secondes actives)
  final entries = <(int, int, int, Routine, RunStatus, int)>[
    (6, 7, 42, morning, RunStatus.completed, 11 * 60),
    (5, 7, 38, morning, RunStatus.completed, 9 * 60),
    (5, 21, 50, evening, RunStatus.completed, 16 * 60),
    (3, 8, 5, leaving, RunStatus.completed, 3 * 60),
    (2, 7, 40, morning, RunStatus.completed, 10 * 60),
    (1, 7, 51, morning, RunStatus.completed, 12 * 60),
    (1, 22, 10, evening, RunStatus.interrupted, 6 * 60),
    (0, 7, 44, morning, RunStatus.completed, 10 * 60),
    (0, 8, 12, leaving, RunStatus.completed, 2 * 60),
  ];

  await tester.runAsync(() async {
    for (final (daysAgo, hour, minute, routine, status, active) in entries) {
      final end =
          DateTime(_now.year, _now.month, _now.day - daysAgo, hour, minute);
      await scene.repository.insertRunAndCheckBadge(RoutineRun(
        routineId: routine.id!,
        routineName: routine.name,
        startedAt: end.subtract(Duration(seconds: active)),
        endedAt: end,
        status: status,
        activeSeconds: active,
      ));
    }
  });
}

Future<void> _shootSeries(
  WidgetTester tester, {
  required Locale locale,
  required ThemeData theme,
  String? subdir,
  bool phone = true,
}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  final l = lookupAppLocalizations(locale);
  final shooter =
      _Shooter(tester, locale: locale, theme: theme, subdir: subdir);
  final scene = _Scene();
  final routines = await _populate(tester, scene, locale.languageCode);
  final morning = routines[0];
  final evening = routines[1];

  // 1. Accueil : la carte « Maintenant », les autres routines dessous.
  await shooter.show(HomeScreen(services: scene.services));
  await shooter.capture('home_screen');

  // 2. Lecture d'une routine : étape 2/4, minuteur en cours.
  await shooter.show(
    RoutinePlayerScreen(routine: morning, services: scene.services),
  );
  await tester.tap(find.text(l.playerNext));
  await tester.pump();
  scene.clock = scene.clock.add(const Duration(seconds: 22));
  await shooter.settle();
  // L'anneau glisse vers sa nouvelle valeur en une seconde.
  await tester.pump(const Duration(seconds: 2));
  await shooter.capture('player_screen');

  // 3. Version courte de la routine du soir, minuteur en cours.
  await shooter.show(
    RoutinePlayerScreen(
      routine: evening,
      services: scene.services,
      shortVersion: true,
    ),
  );
  scene.clock = scene.clock.add(const Duration(seconds: 47));
  await shooter.settle();
  await tester.pump(const Duration(seconds: 2));
  await shooter.capture('short_version');

  // Accueil avec la bannière "En pause".
  await tester.runAsync(
    () => scene.activeRunStore.save(ActiveRunState(
      routineId: evening.id!,
      routineName: evening.name,
      stepIndex: 1,
      startedAt: _now,
    )),
  );
  await shooter.show(HomeScreen(services: scene.services));
  await shooter.capture('paused_banner');
  await tester.runAsync(scene.activeRunStore.clear);

  // 4. Éditeur : étapes, durées, photos, étapes essentielles.
  await shooter.show(
    RoutineEditorScreen(services: scene.services, existingRoutine: evening),
  );
  await shooter.capture('editor_screen');

  if (!phone) return;

  // 5. Éditeur : plusieurs rappels pour une même routine.
  await shooter.show(
    RoutineEditorScreen(services: scene.services, existingRoutine: morning),
  );
  await shooter.scrollToTop(find.text(l.editorReminderTitle));
  await shooter.capture('reminders_screen');

  // 6. Historique, mélange complété/interrompu — même style neutre pour
  // les deux, aucune couleur de jugement.
  await _addHistory(tester, scene, routines);
  await shooter.show(
    HistoryScreen(repository: scene.repository, clock: () => _now),
  );
  await shooter.capture('history_screen');

  // Badges — mélange débloqué/à venir.
  await shooter.show(BadgesScreen(repository: scene.repository));
  await shooter.capture('badges_screen');

  // 7. Réglages : ceux du déroulé d'une routine, puis la sauvegarde.
  await scene.settings.setSpeakSteps(true);
  await scene.settings.setTimerAlertEnabled(true);
  await shooter.show(SettingsScreen(services: scene.services));
  await shooter.scrollToTop(find.text(l.settingsSectionPlayer));
  await shooter.capture('settings_screen');
  await shooter.scrollToTop(find.text(l.settingsSectionBackup));
  await shooter.capture('backup_screen');

  // 8. Fin de routine avec un badge débloqué : une base neuve, pour que ce
  // passage soit le tout premier complété.
  final fresh = _Scene();
  final freshRoutines = await _populate(tester, fresh, locale.languageCode);
  final leaving = freshRoutines[2];
  await shooter.show(
    RoutinePlayerScreen(routine: leaving, services: fresh.services),
  );
  for (var i = 0; i < leaving.steps.length - 1; i++) {
    await tester.tap(find.text(l.playerNext));
    await tester.pump();
    fresh.clock = fresh.clock.add(const Duration(seconds: 35));
    await shooter.settle();
  }
  await tester.tap(find.text(l.playerFinish));
  await tester.pump();
  for (var round = 0; round < 6; round++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
  }
  // Confettis en plein vol, avant qu'ils ne retombent sur le texte.
  for (var frame = 0; frame < 50; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await shooter.capture('finished_screen');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('génère les captures d\'écran Play Store', (tester) async {
    await _loadRealFonts();

    // flutter_test remplace par défaut les ombres par un trait noir plein
    // (rendu déterministe pour les tests golden) : le bouton "Nouvelle
    // routine" apparaissait cerclé de noir, ce qui n'existe pas sur un vrai
    // appareil. On rétablit les vraies ombres le temps des captures ;
    // flutter_test vérifie que la valeur d'origine est revenue à la fin du
    // corps du test (avant les tearDown), d'où le try/finally.
    debugDisableShadows = false;

    tester.view.physicalSize = _logicalSize * _pixelRatio;
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    try {
      if (_onlyLanguage.isNotEmpty) {
        final locale = kSupportedLocales
            .firstWhere((locale) => locale.languageCode == _onlyLanguage);
        await _shootSeries(
          tester,
          locale: locale,
          theme: AppTheme.light,
          subdir: _onlyLanguage,
        );
        tester.view.physicalSize = _chromebookSize * _chromebookPixelRatio;
        tester.view.devicePixelRatio = _chromebookPixelRatio;
        await _shootSeries(
          tester,
          locale: locale,
          theme: AppTheme.light,
          subdir: '$_onlyLanguage/chromebook',
          phone: false,
        );
        return;
      }
      await _shootSeries(
        tester,
        locale: const Locale('fr'),
        theme: AppTheme.light,
      );
      await _shootSeries(
        tester,
        locale: const Locale('fr'),
        theme: AppTheme.dark,
        subdir: 'dark',
      );
      await _shootSeries(
        tester,
        locale: const Locale('en'),
        theme: AppTheme.light,
        subdir: 'en',
      );

      tester.view.physicalSize = _chromebookSize * _chromebookPixelRatio;
      tester.view.devicePixelRatio = _chromebookPixelRatio;
      await _shootSeries(
        tester,
        locale: const Locale('fr'),
        theme: AppTheme.light,
        subdir: 'chromebook',
        phone: false,
      );
      await _shootSeries(
        tester,
        locale: const Locale('en'),
        theme: AppTheme.light,
        subdir: 'en/chromebook',
        phone: false,
      );
    } finally {
      debugDisableShadows = true;
    }
  });
}

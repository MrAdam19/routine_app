// Génère les captures d'écran pour la fiche Play Store (voir
// PLAY_STORE_LISTING.md) en rendant les vrais écrans de l'app à travers le
// harnais de test Flutter (même moteur Skia/widgets qu'un appareil réel),
// faute d'émulateur ou d'appareil physique disponible dans cet
// environnement. Volontairement en dehors de test/ : ce n'est pas un test,
// ça écrit des fichiers sur disque.
//
// Lancer avec : flutter test tool/screenshots/generate_screenshots.dart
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
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/badges_screen.dart';
import 'package:routine_app/screens/history_screen.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_player_screen.dart';
import 'package:routine_app/theme/app_theme.dart';

// AppTheme.theme.elevatedButtonTheme fixe un TextStyle sans fontFamily
// explicite. Sur un vrai appareil, ça hérite silencieusement de Roboto
// (police système) — mais sous `flutter test` en rendu logiciel, avec les
// polices d'asset désactivées, une famille non précisée retombe sur la
// police de test générique (glyphes en blocs). On la resurcharge donc ici,
// uniquement pour ces captures, sans toucher au thème de production (qui
// n'a pas ce problème sur un vrai appareil).
final _screenshotTheme = AppTheme.theme.copyWith(
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.sageDark,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
      ),
    ),
  ),
);

const _outputDir = 'screenshots';
const _size = Size(1080, 1920); // format portrait standard Play Store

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

Future<void> _pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(RepaintBoundary(
    key: _boundaryKey,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _screenshotTheme,
      home: screen,
    ),
  ));
  // `pumpAndSettle` ne se termine jamais tant qu'un CircularProgressIndicator
  // indéterminé est affiché (écran en cours de chargement asynchrone) — voir
  // test/widget/test_helpers.dart pour la même astuce dans les tests.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  // Le vrai I/O fichier doit lui aussi rester DANS runAsync : comme pour
  // sqflite_common_ffi, un `await` "nu" en dehors ne se résout jamais sous
  // `flutter test` (voir test/widget/test_helpers.dart).
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$_outputDir/$name.png').writeAsBytes(byteData!.buffer.asUint8List());
  });
  // ignore: avoid_print
  print('Écrit $_outputDir/$name.png');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('génère les captures d\'écran Play Store', (tester) async {
    await _loadRealFonts();

    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Directory(_outputDir).createSync(recursive: true);

    final repository = RoutineRepository(helper: DatabaseHelper.forTesting());
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() => seedDemoRoutinesIfNeeded(repository));
    final routines = (await tester.runAsync(() => repository.getAllRoutines()))!;

    // 1. Accueil avec les 3 routines de démo.
    await _pumpScreen(
      tester,
      HomeScreen(
        repository: repository,
        activeRunStore: ActiveRunStore(),
      ),
    );
    await _capture(tester, 'home_screen');

    // 2. Lecture d'une routine, en cours (étape 2/4, avec minuteur).
    final morningRoutine = routines.firstWhere((r) => r.name == 'Routine du matin');
    await _pumpScreen(
      tester,
      RoutinePlayerScreen(
        routine: morningRoutine,
        repository: repository,
        activeRunStore: ActiveRunStore(),
      ),
    );
    await tester.tap(find.text('Étape suivante'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await tester.pump();
    // Attend la fin complète de l'animation de ripple Material du tap
    // précédent (sinon elle apparaît encore, mi-fondue, sur la capture).
    await tester.pump(const Duration(seconds: 1));
    await _capture(tester, 'player_screen');

    // 3. Accueil avec la bannière "En pause".
    final eveningRoutine = routines.firstWhere((r) => r.name == 'Routine du soir');
    final pausedStore = ActiveRunStore();
    await tester.runAsync(() => pausedStore.save(ActiveRunState(
          routineId: eveningRoutine.id!,
          routineName: eveningRoutine.name,
          stepIndex: 1,
          startedAt: DateTime.now(),
        )));
    await _pumpScreen(
      tester,
      HomeScreen(
        repository: repository,
        activeRunStore: pausedStore,
      ),
    );
    await _capture(tester, 'paused_banner');

    // 4. Historique, mélange complété/interrompu — même style neutre pour
    // les deux, aucune couleur de jugement.
    final now = DateTime.now();
    await tester.runAsync(() async {
      await repository.insertRun(RoutineRun(
        routineId: morningRoutine.id!,
        routineName: 'Routine du matin',
        startedAt: now.subtract(const Duration(days: 2, hours: 1)),
        endedAt: now.subtract(const Duration(days: 2)),
        status: RunStatus.completed,
      ));
      await repository.insertRun(RoutineRun(
        routineId: eveningRoutine.id!,
        routineName: 'Routine du soir',
        startedAt: now.subtract(const Duration(days: 1, hours: 1)),
        endedAt: now.subtract(const Duration(days: 1)),
        status: RunStatus.interrupted,
      ));
      await repository.insertRun(RoutineRun(
        routineId: morningRoutine.id!,
        routineName: 'Routine du matin',
        startedAt: now.subtract(const Duration(hours: 2)),
        endedAt: now.subtract(const Duration(hours: 1, minutes: 55)),
        status: RunStatus.completed,
      ));
    });
    await _pumpScreen(tester, HistoryScreen(repository: repository));
    await _capture(tester, 'history_screen');

    // 5. Badges — mélange débloqué/à débloquer, pour montrer la collection
    // qui grandit sans spoiler tout le catalogue.
    await tester.runAsync(() async {
      for (var i = 0; i < 5; i++) {
        await repository.insertRunAndCheckBadge(RoutineRun(
          routineId: morningRoutine.id!,
          routineName: 'Routine du matin',
          startedAt: now.subtract(Duration(days: 5 - i)),
          endedAt: now.subtract(Duration(days: 5 - i)).add(const Duration(minutes: 5)),
          status: RunStatus.completed,
        ));
      }
    });
    await _pumpScreen(tester, BadgesScreen(repository: repository));
    await _capture(tester, 'badges_screen');
  });
}

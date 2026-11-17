import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/models/badge.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_player_screen.dart';
import 'package:routine_app/widgets/countdown_ring.dart';

import 'test_helpers.dart';

/// Sans minuteur : la plupart des tests n'ont pas besoin du temps.
const _routine = Routine(
  id: 1,
  name: 'Routine du matin',
  steps: [
    RoutineStep(id: 1, routineId: 1, label: 'Se lever', orderIndex: 0),
    RoutineStep(id: 2, routineId: 1, label: 'Boire de l\'eau', orderIndex: 1),
  ],
);

/// Première étape minutée (60 s), seconde libre.
const _timedRoutine = Routine(
  id: 2,
  name: 'Routine du soir',
  steps: [
    RoutineStep(
      id: 3,
      routineId: 2,
      label: 'Se brosser les dents',
      orderIndex: 0,
      durationSeconds: 60,
    ),
    RoutineStep(id: 4, routineId: 2, label: 'Pyjama', orderIndex: 1),
  ],
);

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;
  late GlobalKey<NavigatorState> navigatorKey;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
    navigatorKey = GlobalKey<NavigatorState>();
  });

  /// Ouvre le lecteur par-dessus une page d'accueil factice, comme dans
  /// l'app : on peut ainsi vérifier qu'il se referme vraiment.
  Future<void> pumpPlayer(
    WidgetTester tester, {
    Routine routine = _routine,
    bool resumeFromPause = false,
    Locale locale = const Locale('fr'),
    MediaQueryData? mediaQuery,
  }) async {
    await warmUpDatabase(tester, services.repository);
    Widget app = wrapForTest(
      const Scaffold(body: Center(child: Text('accueil-factice'))),
      locale: locale,
      navigatorKey: navigatorKey,
    );
    if (mediaQuery != null) app = MediaQuery(data: mediaQuery, child: app);
    await tester.pumpWidget(app);
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => RoutinePlayerScreen(
          routine: routine,
          services: services.app,
          resumeFromPause: resumeFromPause,
        ),
      ),
    );
    await tester.pump();
    await settleAfterDb(tester);
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await settleAfterDb(tester);
  }

  /// Avance l'horloge de l'app ET laisse tourner le tic du minuteur.
  Future<void> elapse(WidgetTester tester, Duration duration) async {
    services.clock.advance(duration);
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<List<RoutineRun>> history(WidgetTester tester) =>
      real(tester, services.repository.getHistory);

  bool playerIsOpen() => find.byType(RoutinePlayerScreen).evaluate().isNotEmpty;

  /// Appuie sur un bouton qui referme le lecteur, puis laisse la transition
  /// de fermeture aller à son terme (plus aucun minuteur ne tourne alors :
  /// `pumpAndSettle` est sans risque).
  Future<void> tapAndClose(WidgetTester tester, Finder finder) async {
    await tapAndSettle(tester, finder);
    await tester.pumpAndSettle();
  }

  group('déroulé', () {
    testWidgets('affiche la première étape au démarrage', (tester) async {
      await pumpPlayer(tester);

      expect(find.text('Étape 1 sur 2'), findsOneWidget);
      expect(find.text('Se lever'), findsOneWidget);
      expect(find.text('Étape suivante'), findsOneWidget);
    });

    testWidgets('"Étape suivante" avance à l\'étape suivante', (tester) async {
      await pumpPlayer(tester);

      await tapAndSettle(tester, find.text('Étape suivante'));

      expect(find.text('Étape 2 sur 2'), findsOneWidget);
      expect(find.text('Boire de l\'eau'), findsOneWidget);
      expect(find.text('Terminer'), findsOneWidget); // dernière étape
      expect(services.feedback.events, ['stepChanged']);
    });

    testWidgets('pas de retour en arrière possible à la première étape',
        (tester) async {
      await pumpPlayer(tester);

      expect(find.byTooltip('Étape précédente'), findsNothing);
    });

    testWidgets('"Étape précédente" revient d\'une étape', (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.byTooltip('Étape précédente'));

      expect(find.text('Étape 1 sur 2'), findsOneWidget);
      expect(find.text('Se lever'), findsOneWidget);
      expect(find.text('Étape suivante'), findsOneWidget);
    });

    testWidgets('une routine sans étape affiche un message, sans planter',
        (tester) async {
      await pumpPlayer(
        tester,
        routine: const Routine(id: 9, name: 'Vide'),
        resumeFromPause: true,
      );

      expect(find.text('Cette routine n\'a pas encore d\'étape.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('s\'affiche en anglais quand la langue est l\'anglais',
        (tester) async {
      await pumpPlayer(tester, locale: const Locale('en'));

      expect(find.text('Step 1 of 2'), findsOneWidget);
      expect(find.text('Next step'), findsOneWidget);
      expect(find.text('Finish later'), findsOneWidget);
    });
  });

  group('fin de routine', () {
    testWidgets('terminer la dernière étape enregistre un passage complété',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.text('Routine terminée'), findsOneWidget);
      expect(find.text('« Routine du matin » est terminée.'), findsOneWidget);

      final runs = await history(tester);
      expect(runs, hasLength(1));
      expect(runs.single.status, RunStatus.completed);
      expect(runs.single.routineName, 'Routine du matin');
      expect(services.feedback.events.last, 'routineCompleted');
      // Plus rien à reprendre une fois la routine terminée.
      expect(await real(tester, services.activeRunStore.load), isNull);
    });

    testWidgets('"Revenir à mes routines" referme le lecteur', (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));
      await tapAndSettle(tester, find.text('Terminer'));

      await tester.tap(find.text('Revenir à mes routines'));
      await tester.pumpAndSettle();

      expect(playerIsOpen(), isFalse);
      expect(find.text('accueil-factice'), findsOneWidget);
    });

    testWidgets('deux appuis rapides sur "Terminer" n\'enregistrent qu\'un passage',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      // Deux appuis sans laisser le premier enregistrement se terminer.
      await tester.tap(find.text('Terminer'));
      await tester.tap(find.text('Terminer'), warnIfMissed: false);
      await tester.pump();
      await settleAfterDb(tester);

      expect(await history(tester), hasLength(1));
    });

    testWidgets('le temps réellement passé est enregistré et affiché',
        (tester) async {
      await pumpPlayer(tester);
      await elapse(tester, const Duration(seconds: 70));
      await tapAndSettle(tester, find.text('Étape suivante'));
      await elapse(tester, const Duration(seconds: 65));

      await tapAndSettle(tester, find.text('Terminer'));

      expect((await history(tester)).single.activeSeconds, 135);
      expect(find.text('En 2 min'), findsOneWidget);
    });

    testWidgets('une routine expédiée en moins d\'une minute n\'affiche pas de durée',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.textContaining('En '), findsNothing);
    });

    testWidgets('la première routine complétée débloque un badge, avec confettis',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.byKey(const ValueKey('badge-unlocked-card')), findsOneWidget);
      expect(find.text('Nouveau badge'), findsOneWidget);
      expect(find.text('Premier passage'), findsOneWidget);
      expect(find.text('Une routine complétée.'), findsOneWidget);
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state, ConfettiControllerState.playing);
      expect(
        await real(tester, services.repository.getUnlockedBadgeKeys),
        {kBadgeCatalog.first.key},
      );
    });

    testWidgets('compléter une routine sans franchir de seuil n\'affiche aucun badge',
        (tester) async {
      // Un passage déjà complété : le prochain (2ᵉ) ne franchit aucun seuil.
      await real(
        tester,
        () => services.repository.insertRunAndCheckBadge(RoutineRun(
          routineId: 1,
          routineName: 'Routine du matin',
          startedAt: DateTime(2026, 1, 1, 8),
          endedAt: DateTime(2026, 1, 1, 8, 5),
          status: RunStatus.completed,
        )),
      );
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.text('Routine terminée'), findsOneWidget);
      expect(find.byKey(const ValueKey('badge-unlocked-card')), findsNothing);
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state,
          isNot(ConfettiControllerState.playing));
    });

    testWidgets('confettis désactivés dans les réglages : badge sans confettis',
        (tester) async {
      await services.settings.setCelebrationsEnabled(false);
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.text('Premier passage'), findsOneWidget);
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state,
          isNot(ConfettiControllerState.playing));
    });

    testWidgets('animations réduites par le système : badge sans confettis',
        (tester) async {
      await pumpPlayer(
        tester,
        mediaQuery: const MediaQueryData(
          size: Size(800, 600),
          disableAnimations: true,
        ),
      );
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.text('Terminer'));

      expect(find.text('Premier passage'), findsOneWidget);
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state,
          isNot(ConfettiControllerState.playing));
    });
  });

  group('pause et interruption', () {
    testWidgets('"Pause" enregistre l\'état en cours sans créer de passage dans l\'historique',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndClose(tester, find.widgetWithText(TextButton, 'Pause'));

      expect(playerIsOpen(), isFalse);
      final saved = await real(tester, services.activeRunStore.load);
      expect(saved, isNotNull);
      expect(saved!.routineId, 1);
      expect(saved.stepIndex, 1);
      expect(await history(tester), isEmpty);
    });

    testWidgets('le bouton retour du système met en pause, comme "Pause"',
        (tester) async {
      await pumpPlayer(tester);
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tester.binding.handlePopRoute();
      await tester.pump();
      await settleAfterDb(tester);
      await tester.pumpAndSettle();

      expect(playerIsOpen(), isFalse);
      expect((await real(tester, services.activeRunStore.load))!.stepIndex, 1);
      expect(await history(tester), isEmpty);
    });

    testWidgets('"Terminer plus tard" enregistre un passage interrompu et garde la reprise',
        (tester) async {
      await pumpPlayer(tester);

      await tapAndClose(tester, find.text('Terminer plus tard'));

      expect(playerIsOpen(), isFalse);
      final runs = await history(tester);
      expect(runs.single.status, RunStatus.interrupted);
      expect(await real(tester, services.activeRunStore.load), isNotNull);
    });

    testWidgets('"Terminer plus tard" ne débloque jamais de badge', (tester) async {
      await pumpPlayer(tester);

      await tapAndSettle(tester, find.text('Terminer plus tard'));

      expect(await real(tester, services.repository.getUnlockedBadgeKeys), isEmpty);
    });

    testWidgets('reprend exactement à l\'étape mise en pause', (tester) async {
      await services.activeRunStore.save(ActiveRunState(
        routineId: 1,
        routineName: 'Routine du matin',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      ));

      await pumpPlayer(tester, resumeFromPause: true);

      expect(find.text('Étape 2 sur 2'), findsOneWidget);
      expect(find.text('Boire de l\'eau'), findsOneWidget);
    });

    testWidgets('ignore la pause d\'une autre routine', (tester) async {
      await services.activeRunStore.save(ActiveRunState(
        routineId: 77,
        routineName: 'Autre',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      ));

      await pumpPlayer(tester, resumeFromPause: true);

      expect(find.text('Étape 1 sur 2'), findsOneWidget);
    });

    testWidgets('une pause au-delà de la dernière étape (routine raccourcie depuis) reprend à la dernière',
        (tester) async {
      await services.activeRunStore.save(ActiveRunState(
        routineId: 1,
        routineName: 'Routine du matin',
        stepIndex: 7,
        startedAt: DateTime(2026, 3, 10, 8),
      ));

      await pumpPlayer(tester, resumeFromPause: true);

      expect(find.text('Étape 2 sur 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('le temps passé avant la pause s\'ajoute à celui d\'après',
        (tester) async {
      await services.activeRunStore.save(ActiveRunState(
        routineId: 1,
        routineName: 'Routine du matin',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 9, 8), // la veille
        elapsedSeconds: 100,
      ));
      await pumpPlayer(tester, resumeFromPause: true);
      await elapse(tester, const Duration(seconds: 30));

      await tapAndSettle(tester, find.text('Terminer'));

      // 100 s avant la pause + 30 s après — pas les 25 h d'horloge.
      expect((await history(tester)).single.activeSeconds, 130);
    });
  });

  group('minuteur', () {
    testWidgets('sans minuteur, ni décompte ni anneau de progression',
        (tester) async {
      await pumpPlayer(tester);

      expect(find.byKey(const ValueKey('timer-text')), findsNothing);
      expect(find.text('+ 1 min'), findsNothing);
      final ring = tester.widget<CountdownRing>(find.byType(CountdownRing));
      expect(ring.fractionRemaining, isNull);
    });

    testWidgets('avec minuteur, le décompte part de la durée de l\'étape',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);

      expect(find.text('1:00'), findsOneWidget);
      final ring = tester.widget<CountdownRing>(find.byType(CountdownRing));
      expect(ring.fractionRemaining, 1.0);
    });

    testWidgets('le décompte suit l\'horloge', (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);

      await elapse(tester, const Duration(seconds: 15));

      expect(find.text('0:45'), findsOneWidget);
      final ring = tester.widget<CountdownRing>(find.byType(CountdownRing));
      expect(ring.fractionRemaining, closeTo(0.75, 0.001));
    });

    testWidgets('à zéro : un seul signal, et l\'étape ne change pas toute seule',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);

      await elapse(tester, const Duration(seconds: 61));
      await elapse(tester, const Duration(seconds: 30));

      expect(find.text('Minuteur terminé'), findsOneWidget);
      expect(find.text('Se brosser les dents'), findsOneWidget);
      expect(find.text('Étape 1 sur 2'), findsOneWidget);
      expect(
        services.feedback.events.where((e) => e == 'timerElapsed'),
        hasLength(1),
      );
    });

    testWidgets('un long passage en arrière-plan est rattrapé d\'un coup',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);

      // 10 minutes d'un coup, comme après un retour d'arrière-plan.
      services.clock.advance(const Duration(minutes: 10));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(find.text('Minuteur terminé'), findsOneWidget);
      expect(
        services.feedback.events.where((e) => e == 'timerElapsed'),
        hasLength(1),
      );
    });

    testWidgets('"+ 1 min" prolonge un minuteur en cours', (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);
      await elapse(tester, const Duration(seconds: 20));

      await tester.tap(find.text('+ 1 min'));
      await tester.pump();

      expect(find.text('1:40'), findsOneWidget);
    });

    testWidgets('"+ 1 min" relance un minuteur terminé, qui re-signale à la fin',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);
      await elapse(tester, const Duration(seconds: 61));
      expect(find.text('Minuteur terminé'), findsOneWidget);

      await tester.tap(find.text('+ 1 min'));
      await tester.pump();
      expect(find.text('1:00'), findsOneWidget);

      await elapse(tester, const Duration(seconds: 61));
      expect(find.text('Minuteur terminé'), findsOneWidget);
      expect(
        services.feedback.events.where((e) => e == 'timerElapsed'),
        hasLength(2),
      );
    });

    testWidgets('passer à une étape sans minuteur retire le décompte',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);

      await tapAndSettle(tester, find.text('Étape suivante'));

      expect(find.byKey(const ValueKey('timer-text')), findsNothing);
      expect(find.text('Pyjama'), findsOneWidget);
    });

    testWidgets('revenir à une étape minutée relance son minuteur en entier',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);
      await elapse(tester, const Duration(seconds: 40));
      await tapAndSettle(tester, find.text('Étape suivante'));

      await tapAndSettle(tester, find.byTooltip('Étape précédente'));

      expect(find.text('1:00'), findsOneWidget);
    });

    testWidgets('réglage "temps restant" désactivé : l\'anneau reste, les chiffres non',
        (tester) async {
      await services.settings.setShowRemainingTime(false);
      await pumpPlayer(tester, routine: _timedRoutine);

      expect(find.text('1:00'), findsNothing);
      expect(find.byKey(const ValueKey('timer-text')), findsNothing);
      final ring = tester.widget<CountdownRing>(find.byType(CountdownRing));
      expect(ring.fractionRemaining, 1.0);

      // La fin du minuteur, elle, reste annoncée en toutes lettres.
      await elapse(tester, const Duration(seconds: 61));
      expect(find.text('Minuteur terminé'), findsOneWidget);
    });

    testWidgets('la pause mémorise le temps restant, la reprise le retrouve',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);
      await elapse(tester, const Duration(seconds: 18));

      await tapAndClose(tester, find.widgetWithText(TextButton, 'Pause'));

      final saved = await real(tester, services.activeRunStore.load);
      expect(saved!.remainingSeconds, 42);

      // Bien plus tard…
      services.clock.advance(const Duration(hours: 3));
      await pumpPlayer(tester, routine: _timedRoutine, resumeFromPause: true);

      expect(find.text('0:42'), findsOneWidget);
    });

    testWidgets('passer en arrière-plan enregistre de quoi reprendre',
        (tester) async {
      await pumpPlayer(tester, routine: _timedRoutine);
      await elapse(tester, const Duration(seconds: 10));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      await settleAfterDb(tester);

      final saved = await real(tester, services.activeRunStore.load);
      expect(saved, isNotNull);
      expect(saved!.stepIndex, 0);
      expect(saved.remainingSeconds, 50);
      expect(saved.elapsedSeconds, 10);
      // Le lecteur, lui, est toujours ouvert.
      expect(playerIsOpen(), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
  });

  group('écran allumé', () {
    testWidgets('gardé allumé pendant la routine, relâché à la fin',
        (tester) async {
      await pumpPlayer(tester);
      expect(services.screenAwake.enabled, isTrue);

      await tapAndSettle(tester, find.text('Étape suivante'));
      await tapAndSettle(tester, find.text('Terminer'));

      expect(services.screenAwake.enabled, isFalse);
    });

    testWidgets('relâché quand on met en pause', (tester) async {
      await pumpPlayer(tester);

      await tapAndClose(tester, find.widgetWithText(TextButton, 'Pause'));

      expect(services.screenAwake.enabled, isFalse);
    });

    testWidgets('jamais activé si le réglage est désactivé', (tester) async {
      await services.settings.setKeepScreenOn(false);

      await pumpPlayer(tester);

      expect(services.screenAwake.enabled, isFalse);
    });
  });

  testWidgets('tient sur un petit téléphone avec une grande police et un libellé long',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPlayer(
      tester,
      routine: const Routine(
        id: 3,
        name: 'Une routine au nom assez long',
        steps: [
          RoutineStep(
            routineId: 3,
            label:
                'Préparer les affaires du lendemain sans rien oublier, sac et clés compris',
            orderIndex: 0,
            durationSeconds: 90,
          ),
          RoutineStep(routineId: 3, label: 'Suite', orderIndex: 1),
        ],
      ),
      mediaQuery: const MediaQueryData(
        size: Size(320, 568),
        textScaler: TextScaler.linear(1.8),
      ),
    );
    expect(tester.takeException(), isNull);

    // Sur un écran aussi petit, les boutons passent sous le pli : l'écran
    // défile au lieu de déborder, et tout reste atteignable.
    await tester.ensureVisible(find.text('Étape suivante'));
    await tapAndSettle(tester, find.text('Étape suivante'));
    expect(tester.takeException(), isNull);
    expect(find.text('Suite'), findsOneWidget);

    // L'écran de fin doit tenir lui aussi.
    await tester.ensureVisible(find.text('Terminer'));
    await tapAndSettle(tester, find.text('Terminer'));

    expect(tester.takeException(), isNull);
    expect(find.text('Routine terminée'), findsOneWidget);
  });
}

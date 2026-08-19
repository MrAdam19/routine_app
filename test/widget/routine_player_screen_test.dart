import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/badge.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_player_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;
  late ActiveRunStore activeRunStore;

  setUp(() {
    repository = newTestRepository();
    activeRunStore = ActiveRunStore();
    resetMockSharedPreferences();
  });

  // Aucune étape ici n'a de `durationSeconds` : ça évite tout Timer.periodic
  // réel pendant les tests (le minuteur ne force de toute façon jamais la
  // transition — seul le bouton "Étape suivante" le fait, ce que ces tests
  // couvrent directement).
  const routine = Routine(
    id: 1,
    name: 'Routine du matin',
    steps: [
      RoutineStep(id: 1, routineId: 1, label: 'Se lever', orderIndex: 0),
      RoutineStep(id: 2, routineId: 1, label: 'Boire de l\'eau', orderIndex: 1),
    ],
  );

  Future<void> pumpPlayer(
    WidgetTester tester, {
    Routine r = routine,
    bool resumeFromPause = false,
  }) async {
    await tester.pumpWidget(MaterialApp(home: RoutinePlayerScreen(
      routine: r,
      repository: repository,
      activeRunStore: activeRunStore,
      resumeFromPause: resumeFromPause,
    )));
    await settleAfterDb(tester);
  }

  testWidgets('affiche la première étape au démarrage', (tester) async {
    await pumpPlayer(tester);

    expect(find.text('Étape 1 sur 2'), findsOneWidget);
    expect(find.text('Se lever'), findsOneWidget);
    expect(find.text('Étape suivante'), findsOneWidget);
  });

  testWidgets('"Étape suivante" avance à l\'étape suivante', (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Étape suivante'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('Étape 2 sur 2'), findsOneWidget);
    expect(find.text('Boire de l\'eau'), findsOneWidget);
    expect(find.text('Terminer'), findsOneWidget); // dernière étape
  });

  testWidgets('terminer la dernière étape enregistre un passage complété et revient en arrière',
      (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Étape suivante')); // -> étape 2
    await tester.pump();
    await settleAfterDb(tester);
    await tester.tap(find.text('Terminer')); // -> complète la routine
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('Routine terminée'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pump();
    await settleAfterDb(tester);

    final history = await real(tester, () => repository.getHistory());
    expect(history, hasLength(1));
    expect(history.single.status, RunStatus.completed);
    expect(await real(tester, () => activeRunStore.load()), isNull);
  });

  testWidgets('"Terminer plus tard" enregistre un passage interrompu et revient en arrière',
      (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Terminer plus tard'));
    await tester.pump();
    await settleAfterDb(tester);

    final history = await real(tester, () => repository.getHistory());
    expect(history, hasLength(1));
    expect(history.single.status, RunStatus.interrupted);
  });

  testWidgets('"Terminer plus tard" ne débloque jamais de badge', (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Terminer plus tard'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(await real(tester, () => repository.getUnlockedBadgeKeys()), isEmpty);
  });

  testWidgets(
      'compléter la première routine franchit le premier seuil et affiche le badge',
      (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Étape suivante')); // -> étape 2
    await tester.pump();
    await settleAfterDb(tester);
    await tester.tap(find.text('Terminer'));
    await tester.pump();
    await settleAfterDb(tester);

    final firstBadge = kBadgeCatalog.first; // seuil 1
    expect(find.text(firstBadge.title), findsOneWidget);
    expect(find.text(firstBadge.description), findsOneWidget);
  });

  testWidgets('compléter une routine sans franchir de nouveau seuil affiche la dialog normale',
      (tester) async {
    // Une routine déjà complétée au préalable : le prochain seuil est à 3.
    await real(
      tester,
      () => repository.insertRunAndCheckBadge(RoutineRun(
        routineId: 1,
        routineName: routine.name,
        startedAt: DateTime(2026, 1, 1),
        endedAt: DateTime(2026, 1, 1),
        status: RunStatus.completed,
      )),
    );

    await pumpPlayer(tester);

    await tester.tap(find.text('Étape suivante')); // -> étape 2
    await tester.pump();
    await settleAfterDb(tester);
    await tester.tap(find.text('Terminer'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('Routine terminée'), findsOneWidget);
    for (final badge in kBadgeCatalog) {
      expect(find.text(badge.title), findsNothing);
    }
  });

  testWidgets('"Pause" enregistre l\'état en cours sans créer de passage dans l\'historique',
      (tester) async {
    await pumpPlayer(tester);

    await tester.tap(find.text('Étape suivante')); // -> étape 2
    await tester.pump();
    await settleAfterDb(tester);
    await tester.tap(find.text('Pause'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(await real(tester, () => repository.getHistory()), isEmpty);
    final paused = await real(tester, () => activeRunStore.load());
    expect(paused, isNotNull);
    expect(paused!.stepIndex, 1);
  });

  testWidgets('reprend exactement à l\'étape mise en pause', (tester) async {
    await real(tester, () => activeRunStore.save(ActiveRunState(
          routineId: 1,
          routineName: routine.name,
          stepIndex: 1,
          startedAt: DateTime(2026, 1, 1),
        )));

    await pumpPlayer(tester, resumeFromPause: true);

    expect(find.text('Étape 2 sur 2'), findsOneWidget);
    expect(find.text('Boire de l\'eau'), findsOneWidget);
  });

  testWidgets('sans minuteur, aucune barre de progression n\'est affichée', (tester) async {
    await pumpPlayer(tester);

    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('avec minuteur, la barre de progression est affichée', (tester) async {
    const withTimer = Routine(
      id: 2,
      name: 'Routine minutée',
      steps: [
        RoutineStep(id: 1, routineId: 2, label: 'Respirer', orderIndex: 0, durationSeconds: 60),
      ],
    );

    await pumpPlayer(tester, r: withTimer);

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}

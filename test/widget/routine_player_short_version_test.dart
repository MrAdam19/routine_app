import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_player_screen.dart';

import 'test_helpers.dart';

/// Essentielles : B (minutée) et D.
const _routine = Routine(
  id: 1,
  name: 'Matin',
  steps: [
    RoutineStep(routineId: 1, label: 'A', orderIndex: 0),
    RoutineStep(
      routineId: 1,
      label: 'B',
      orderIndex: 1,
      durationSeconds: 60,
      isEssential: true,
    ),
    RoutineStep(routineId: 1, label: 'C', orderIndex: 2),
    RoutineStep(routineId: 1, label: 'D', orderIndex: 3, isEssential: true),
    RoutineStep(routineId: 1, label: 'E', orderIndex: 4),
  ],
);

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpPlayer(
    WidgetTester tester, {
    Routine routine = _routine,
    bool shortVersion = false,
    bool resume = false,
  }) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      wrapForTest(
        RoutinePlayerScreen(
          key: UniqueKey(),
          routine: routine,
          services: services.app,
          shortVersion: shortVersion,
          resumeFromPause: resume,
        ),
      ),
    );
    await settleAfterDb(tester);
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settleAfterDb(tester);
  }

  final next = find.byKey(const ValueKey('player-next'));
  final shorten = find.byKey(const ValueKey('player-shorten'));

  test('shortVersionIndexFrom', () {
    final steps = _routine.steps;
    expect(shortVersionIndexFrom(steps, 0), 0); // A -> B
    expect(shortVersionIndexFrom(steps, 1), 0); // B reste B
    expect(shortVersionIndexFrom(steps, 2), 1); // C -> D
    expect(shortVersionIndexFrom(steps, 3), 1); // D reste D
    expect(shortVersionIndexFrom(steps, 4), isNull); // plus rien après E
    // Tout ce qui reste est essentiel : rien à raccourcir.
    expect(shortVersionIndexFrom(steps.sublist(0, 4), 3), isNull);
  });

  testWidgets('ne montre que les étapes essentielles et compte comme complétée',
      (tester) async {
    await pumpPlayer(tester, shortVersion: true);

    expect(find.text('B'), findsOneWidget);
    expect(find.text('Étape 1 sur 2 · Version courte'), findsOneWidget);
    expect(shorten, findsNothing);

    await tapAndSettle(tester, next);
    expect(find.text('D'), findsOneWidget);
    await tapAndSettle(tester, next);

    expect(find.text('Routine terminée'), findsOneWidget);
    final run = (await real(tester, services.repository.getHistory)).single;
    expect(run.status, RunStatus.completed);
  });

  testWidgets('demandée pour une routine qui n\'en a pas : en entier',
      (tester) async {
    await pumpPlayer(
      tester,
      shortVersion: true,
      routine: const Routine(
        id: 1,
        name: 'Simple',
        steps: [
          RoutineStep(routineId: 1, label: 'A', orderIndex: 0),
          RoutineStep(routineId: 1, label: 'B', orderIndex: 1),
        ],
      ),
    );

    expect(find.text('Étape 1 sur 2'), findsOneWidget);
    expect(shorten, findsNothing);
  });

  testWidgets('en cours de route, passe à la prochaine étape essentielle',
      (tester) async {
    await pumpPlayer(tester);

    await tapAndSettle(tester, shorten);

    expect(find.text('B'), findsOneWidget);
    expect(find.text('Étape 1 sur 2 · Version courte'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);
    expect(shorten, findsNothing);
  });

  testWidgets('sur une étape essentielle, elle et son minuteur restent',
      (tester) async {
    await pumpPlayer(tester);
    await tapAndSettle(tester, next);
    services.clock.advance(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('0:40'), findsOneWidget);

    await tapAndSettle(tester, shorten);

    expect(find.text('B'), findsOneWidget);
    expect(find.text('0:40'), findsOneWidget);
    expect(find.text('Étape 1 sur 2 · Version courte'), findsOneWidget);
  });

  testWidgets('pause puis reprise en version courte', (tester) async {
    await pumpPlayer(tester, shortVersion: true);
    await tapAndSettle(tester, next);

    final state = (await real(tester, services.activeRunStore.load))!;
    expect(state.shortVersion, isTrue);
    expect(state.stepIndex, 1);

    await pumpPlayer(tester, resume: true);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('Étape 2 sur 2 · Version courte'), findsOneWidget);
  });

  testWidgets('reprise quand les étapes essentielles ont changé entre-temps',
      (tester) async {
    Future<void> pauseAtShortStep(int index) => real(
          tester,
          () => services.activeRunStore.save(
            ActiveRunState(
              routineId: 1,
              routineName: 'Matin',
              stepIndex: index,
              startedAt: services.clock.now,
              shortVersion: true,
            ),
          ),
        );

    // Une seule essentielle désormais : on reste dans les bornes.
    await pauseAtShortStep(1);
    await pumpPlayer(
      tester,
      resume: true,
      routine: _routine.copyWith(steps: [
        for (final s in _routine.steps) s.copyWith(isEssential: s.label == 'B'),
      ]),
    );
    expect(find.text('B'), findsOneWidget);

    // Plus aucune : la routine se fait en entier.
    await pauseAtShortStep(1);
    await pumpPlayer(
      tester,
      resume: true,
      routine: _routine.copyWith(steps: [
        for (final s in _routine.steps) s.copyWith(isEssential: false),
      ]),
    );
    expect(find.text('Étape 2 sur 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_player_screen.dart';

import 'test_helpers.dart';

const _steps = [
  RoutineStep(routineId: 0, label: 'Un', orderIndex: 0),
  RoutineStep(routineId: 0, label: 'Deux', orderIndex: 1, isEssential: true),
];

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices(); // il est 9 h
  });

  Future<void> pumpHome(WidgetTester tester) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(wrapForTest(HomeScreen(services: services.app)));
    await settleAfterDb(tester);
  }

  Future<int> create(
    WidgetTester tester,
    String name, {
    List<RoutineReminder> reminders = const [],
  }) =>
      real(
        tester,
        () => services.repository.createRoutine(
          Routine(name: name, steps: _steps, reminders: reminders),
        ),
      );

  final card = find.byKey(const ValueKey('now-card'));
  Finder inCard(String text) =>
      find.descendant(of: card, matching: find.text(text));

  testWidgets('propose une routine, les autres dessous, sans la répéter',
      (tester) async {
    await create(tester, 'A');
    await create(tester, 'B', reminders: [RoutineReminder.everyDay(hour: 9)]);
    await create(tester, 'C');
    await pumpHome(tester);

    expect(inCard('Maintenant'), findsOneWidget);
    expect(inCard('B'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('Autres routines'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('A')).dy,
      greaterThan(tester.getBottomLeft(card).dy),
    );
  });

  testWidgets('"Commencer" lance la version entière', (tester) async {
    await create(tester, 'A');
    await pumpHome(tester);
    // Seule routine : pas de titre au-dessus d'une liste vide.
    expect(find.text('Autres routines'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('now-start')));
    await settleAfterDb(tester);

    expect(find.byType(RoutinePlayerScreen), findsOneWidget);
    expect(find.text('Étape 1 sur 2'), findsOneWidget);
  });

  testWidgets('"Version courte", depuis la carte et depuis la liste',
      (tester) async {
    await create(tester, 'A');
    final b = await create(tester, 'B');
    await pumpHome(tester);

    await tester.tap(find.byKey(const ValueKey('now-start-short')));
    await settleAfterDb(tester);
    expect(find.text('Étape 1 sur 1 · Version courte'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('player-next')));
    await settleAfterDb(tester);
    await tester.tap(find.byKey(const ValueKey('player-done')));
    await settleAfterDb(tester);
    await tester.pumpAndSettle();

    // A est faite : B prend sa place.
    expect(inCard('B'), findsOneWidget);
    expect(find.byKey(ValueKey('short-$b')), findsNothing);
    final a = find.byKey(const ValueKey('short-1'));
    await tester.tap(a);
    await settleAfterDb(tester);
    expect(find.text('Étape 1 sur 1 · Version courte'), findsOneWidget);
  });

  testWidgets('tout est fait : pas de carte', (tester) async {
    final id = await create(tester, 'A');
    await real(
      tester,
      () => services.repository.insertRun(RoutineRun(
        routineId: id,
        routineName: 'A',
        startedAt: DateTime(2026, 3, 10, 8),
        endedAt: DateTime(2026, 3, 10, 8, 10),
        status: RunStatus.completed,
      )),
    );
    await pumpHome(tester);

    expect(card, findsNothing);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('une routine en pause passe avant', (tester) async {
    final id = await create(tester, 'A');
    await create(tester, 'B');
    await real(
      tester,
      () => services.activeRunStore.save(ActiveRunState(
        routineId: id,
        routineName: 'A',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      )),
    );
    await pumpHome(tester);

    expect(find.text('En pause : A'), findsOneWidget);
    expect(card, findsNothing);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('désactivée dans les réglages : la liste seule', (tester) async {
    await services.settings.setShowSuggestion(false);
    await create(tester, 'A');
    await create(tester, 'B');
    await pumpHome(tester);

    expect(card, findsNothing);
    expect(find.text('Autres routines'), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('revenir dans l\'app plus tard met la proposition à jour',
      (tester) async {
    await create(tester, 'A', reminders: [RoutineReminder.everyDay(hour: 9)]);
    await create(tester, 'B', reminders: [RoutineReminder.everyDay(hour: 21)]);
    await pumpHome(tester);
    expect(inCard('A'), findsOneWidget);

    services.clock.now = DateTime(2026, 3, 10, 21, 5);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(inCard('B'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('réordonner les autres ne déplace pas la routine proposée',
      (tester) async {
    await create(tester, 'A');
    await create(tester, 'B', reminders: [RoutineReminder.everyDay(hour: 9)]);
    await create(tester, 'C');
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Options de « A »'));
    await tester.pumpAndSettle();
    expect(find.text('Monter'), findsNothing);
    await tester.tap(find.text('Descendre'));
    await settleAfterDb(tester);

    final saved = await real(tester, services.repository.getAllRoutines);
    expect(saved.map((r) => r.name), ['C', 'B', 'A']);
  });

  group('tailles d\'écran', () {
    void useSurface(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('en deux zones sur un Chromebook', (tester) async {
      useSurface(tester, const Size(1280, 800));
      await create(tester, 'A');
      await create(tester, 'B');
      await pumpHome(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('B')).dx,
        greaterThan(tester.getTopRight(card).dx),
      );
    });

    testWidgets('liste centrée à largeur lisible sans proposition',
        (tester) async {
      useSurface(tester, const Size(1280, 800));
      await services.settings.setShowSuggestion(false);
      final id = await create(tester, 'A');
      await pumpHome(tester);

      final rect = tester.getRect(find.byKey(ValueKey('routine-$id')));
      expect(rect.width, lessThanOrEqualTo(720));
      expect(rect.center.dx, moreOrLessEquals(640, epsilon: 1));
    });

    testWidgets('téléphone, grande police, nom long', (tester) async {
      usePhoneSurface(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await create(
        tester,
        'Une routine au nom vraiment assez long pour passer à la ligne',
        reminders: [
          for (var h = 8; h < 13; h++) RoutineReminder.everyDay(hour: h),
        ],
      );
      await create(tester, 'B');
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      expect(card, findsOneWidget);
    });
  });
}

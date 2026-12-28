import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_player_screen.dart';

import 'test_helpers.dart';

const _routine = Routine(
  id: 5,
  name: 'Soir',
  steps: [
    RoutineStep(
      routineId: 5,
      label: 'Dents',
      orderIndex: 0,
      durationSeconds: 60,
    ),
    RoutineStep(routineId: 5, label: 'Pyjama', orderIndex: 1),
  ],
);

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpPlayer(WidgetTester tester, {bool resume = false}) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      wrapForTest(
        RoutinePlayerScreen(
          key: UniqueKey(),
          routine: _routine,
          services: services.app,
          resumeFromPause: resume,
        ),
      ),
    );
    await settleAfterDb(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleAfterDb(tester);
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleAfterDb(tester);
  }

  final offer = find.text('Vous prévenir la prochaine fois ?');

  group('réglage activé', () {
    setUp(() => services.settings.setTimerAlertEnabled(true));

    testWidgets('programmée en quittant l\'écran, retirée au retour',
        (tester) async {
      await pumpPlayer(tester);
      expect(services.timerAlert.scheduledAt, isNull);
      services.clock.advance(const Duration(seconds: 10));

      await leave(tester);
      expect(services.timerAlert.scheduledAt, DateTime(2026, 3, 10, 9, 1));
      expect(services.timerAlert.lastRoutineId, 5);
      expect(services.timerAlert.lastTexts!.title, 'Minuteur terminé');
      expect(services.timerAlert.lastTexts!.body, 'Étape en cours : Dents');

      services.clock.advance(const Duration(seconds: 20));
      await comeBack(tester);
      expect(services.timerAlert.scheduledAt, isNull);
      expect(find.text('0:30'), findsOneWidget);
      expect(offer, findsNothing);
    });

    testWidgets('la notification a sonné : pas de second carillon',
        (tester) async {
      await pumpPlayer(tester);
      await leave(tester);

      services.clock.advance(const Duration(minutes: 3));
      await tester.pump(const Duration(milliseconds: 300));
      await comeBack(tester);

      expect(services.feedback.events, isNot(contains('timerElapsed')));
      expect(find.text('Minuteur terminé'), findsOneWidget);
      expect(find.text('Dents'), findsOneWidget);
    });

    testWidgets('app fermée par Android : la reprise tient compte du temps',
        (tester) async {
      await pumpPlayer(tester);
      await leave(tester);
      final saved = (await real(tester, services.activeRunStore.load))!;
      expect(saved.timerEndsAt, DateTime(2026, 3, 10, 9, 1));

      services.clock.advance(const Duration(seconds: 45));
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpPlayer(tester, resume: true);
      expect(find.text('0:15'), findsOneWidget);
    });

    testWidgets('étape sans minuteur ou minuteur déjà fini : rien à programmer',
        (tester) async {
      await pumpPlayer(tester);
      await tester.tap(find.byKey(const ValueKey('player-next')));
      await settleAfterDb(tester);
      await leave(tester);
      expect(services.timerAlert.lastRoutineId, isNull);
      await comeBack(tester);
    });

    testWidgets('autorisation retirée entre-temps : comme sans le réglage',
        (tester) async {
      services.timerAlert.allowed = false;
      await pumpPlayer(tester);
      await leave(tester);
      expect(services.timerAlert.scheduledAt, isNull);

      services.clock.advance(const Duration(minutes: 2));
      await comeBack(tester);
      expect(services.feedback.events, ['timerElapsed']);
      final saved = (await real(tester, services.activeRunStore.load))!;
      expect(saved.timerEndsAt, isNull);
    });
  });

  group('proposition', () {
    Future<void> missTimer(WidgetTester tester) async {
      await leave(tester);
      services.clock.advance(const Duration(minutes: 2));
      await comeBack(tester);
      await tester.pumpAndSettle();
    }

    testWidgets('au retour d\'un minuteur manqué, une seule fois',
        (tester) async {
      await pumpPlayer(tester);
      await missTimer(tester);
      expect(offer, findsOneWidget);

      await tester.tap(find.text('Non merci'));
      await tester.pumpAndSettle();
      expect(services.settings.timerAlertEnabled, isFalse);
      expect(services.timerAlert.permissionRequests, 0);

      await tester.tap(find.text('+ 1 min'));
      await tester.pump();
      await missTimer(tester);
      expect(offer, findsNothing);
    });

    testWidgets('acceptée et autorisée : activée', (tester) async {
      services.timerAlert.allowed = false;
      await pumpPlayer(tester);
      await missTimer(tester);
      await tester.tap(find.text('Activer'));
      await tester.pumpAndSettle();

      expect(services.timerAlert.permissionRequests, 1);
      expect(services.settings.timerAlertEnabled, isTrue);
    });

    testWidgets('acceptée mais refusée par Android : rien ne change',
        (tester) async {
      services.timerAlert
        ..allowed = false
        ..grantsOnRequest = false;
      await pumpPlayer(tester);
      await missTimer(tester);
      await tester.tap(find.text('Activer'));
      await tester.pumpAndSettle();

      expect(services.settings.timerAlertEnabled, isFalse);
      expect(find.textContaining('rien ne change'), findsOneWidget);
    });

    testWidgets('pas proposée si le minuteur tourne encore', (tester) async {
      await pumpPlayer(tester);
      await leave(tester);
      services.clock.advance(const Duration(seconds: 5));
      await comeBack(tester);
      expect(offer, findsNothing);
      expect(services.settings.timerAlertOffered, isFalse);
    });
  });
}

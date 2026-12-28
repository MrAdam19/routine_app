import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_player_screen.dart';
import 'package:routine_app/widgets/countdown_ring.dart';

import 'test_helpers.dart';

/// PNG d'un pixel.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

const _routine = Routine(
  id: 1,
  name: 'Matin',
  steps: [
    RoutineStep(
      routineId: 1,
      label: 'Se lever',
      orderIndex: 0,
      photoName: 'photo_a.png',
    ),
    RoutineStep(
      routineId: 1,
      label: 'Boire',
      orderIndex: 1,
      durationSeconds: 60,
    ),
    RoutineStep(routineId: 1, label: 'Sortir', orderIndex: 2),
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

  Future<void> pumpPlayer(WidgetTester tester) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      wrapForTest(const Scaffold(), navigatorKey: navigatorKey),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => RoutinePlayerScreen(
          routine: _routine,
          services: services.app,
        ),
      ),
    );
    await tester.pump();
    await settleAfterDb(tester);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settleAfterDb(tester);
  }

  void useSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('clavier', () {
    testWidgets('flèches, Entrée, Espace', (tester) async {
      await pumpPlayer(tester);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Boire'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Se lever'), findsOneWidget);
      // À la première étape, il n'y a rien avant.
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Se lever'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Boire'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.space);
      expect(find.text('Sortir'), findsOneWidget);

      // La flèche ne termine pas la routine ; Entrée, si.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Sortir'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Routine terminée'), findsOneWidget);
    });

    testWidgets('garder une flèche enfoncée n\'avance que d\'une étape',
        (tester) async {
      await pumpPlayer(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await settleAfterDb(tester);
      expect(find.text('Boire'), findsOneWidget);
    });

    testWidgets('Échap met en pause', (tester) async {
      await pumpPlayer(tester);
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(RoutinePlayerScreen), findsNothing);
      expect(await real(tester, services.activeRunStore.load), isNotNull);
      expect(await real(tester, services.repository.getHistory), isEmpty);
    });
  });

  group('voix', () {
    testWidgets('muette par défaut', (tester) async {
      await pumpPlayer(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(services.speaker.spoken, isEmpty);
    });

    testWidgets('lit chaque étape une fois, et se tait à la pause',
        (tester) async {
      await services.settings.setSpeakSteps(true);
      await pumpPlayer(tester);
      expect(services.speaker.spoken, ['fr:Se lever']);

      await press(tester, LogicalKeyboardKey.arrowRight);
      // Le minuteur redessine l'écran sans relire l'étape.
      services.clock.advance(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 300));
      expect(services.speaker.spoken, ['fr:Se lever', 'fr:Boire']);

      final before = services.speaker.stopCount;
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(services.speaker.stopCount, greaterThan(before));
    });

    testWidgets('se tait quand l\'app quitte l\'écran', (tester) async {
      await services.settings.setSpeakSteps(true);
      await pumpPlayer(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await settleAfterDb(tester);
      expect(services.speaker.stopCount, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settleAfterDb(tester);
      expect(services.speaker.spoken, ['fr:Se lever']);
    });
  });

  group('photo', () {
    Finder ringImage() => find.descendant(
          of: find.byType(CountdownRing),
          matching: find.byType(Image),
        );
    Finder ringIcon() => find.descendant(
          of: find.byType(CountdownRing),
          matching: find.byType(Icon),
        );

    testWidgets('remplace l\'icône', (tester) async {
      services.photos.photos['photo_a.png'] = _png;
      await pumpPlayer(tester);
      expect(ringImage(), findsOneWidget);
      expect(ringIcon(), findsNothing);
    });

    testWidgets('disparue du disque : l\'icône reprend sa place',
        (tester) async {
      await pumpPlayer(tester);
      expect(ringImage(), findsNothing);
      expect(ringIcon(), findsOneWidget);
    });
  });

  group('tailles d\'écran', () {
    for (final size in const [
      Size(1280, 800),
      Size(780, 360),
      Size(640, 320),
      Size(840, 1200),
    ]) {
      testWidgets('${size.width.toInt()} × ${size.height.toInt()}',
          (tester) async {
        useSurface(tester, size);
        await pumpPlayer(tester);
        await press(tester, LogicalKeyboardKey.arrowRight);

        expect(tester.takeException(), isNull);
        final next = tester.getRect(find.byKey(const ValueKey('player-next')));
        // Visible sans défiler, et pas étiré sur toute la largeur.
        expect(next.bottom, lessThanOrEqualTo(size.height));
        expect(next.width, lessThanOrEqualTo(720));

        final label = tester.getCenter(find.text('Boire'));
        final ring = tester.getCenter(find.byType(CountdownRing));
        if (size.height < 600) {
          expect(label.dx, greaterThan(ring.dx + 50));
        } else {
          expect(label.dx, moreOrLessEquals(ring.dx, epsilon: 2));
        }
      });
    }
  });
}

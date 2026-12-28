import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/services/photo_store.dart';

import 'test_helpers.dart';

/// Ce que la 0.3.0 ajoute à l'éditeur : étapes essentielles, photos,
/// plusieurs rappels.
void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpEditor(
    WidgetTester tester, {
    List<RoutineReminder> reminders = const [],
    String? photo,
  }) async {
    // Assez haut pour que tout l'éditeur soit construit.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final id = await real(
      tester,
      () => services.repository.createRoutine(Routine(
        name: 'Matin',
        reminders: reminders,
        steps: [
          RoutineStep(
            routineId: 0,
            label: 'Un',
            orderIndex: 0,
            photoName: photo,
          ),
          const RoutineStep(routineId: 0, label: 'Deux', orderIndex: 1),
        ],
      )),
    );
    final routine =
        await real(tester, () => services.repository.getRoutine(id));
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      wrapForTest(const Scaffold(), navigatorKey: navigatorKey),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => RoutineEditorScreen(
          services: services.app,
          existingRoutine: routine,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<Routine> save(WidgetTester tester) async {
    await tester.tap(key('editor-save'));
    await settleAfterDb(tester);
    await tester.pumpAndSettle();
    return (await real(tester, services.repository.getAllRoutines)).single;
  }

  testWidgets('marquer une étape comme essentielle', (tester) async {
    await pumpEditor(tester);
    await tap(tester, key('step-essential-1'));

    final saved = await save(tester);
    expect(saved.steps.map((s) => s.isEssential), [false, true]);
    expect(saved.hasShortVersion, isTrue);
  });

  testWidgets('un changement d\'étape essentielle ne se perd pas en silence',
      (tester) async {
    await pumpEditor(tester);
    await tap(tester, key('step-essential-0'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
  });

  group('photo', () {
    testWidgets('choisie dans la galerie, puis enregistrée', (tester) async {
      services.photos.nextPick = 'photo_a.jpg';
      await pumpEditor(tester);

      await tap(tester, key('step-photo-0'));
      expect(key('photo-remove'), findsNothing);
      await tap(tester, key('photo-gallery'));

      expect(services.photos.requests, [PhotoOrigin.gallery]);
      expect((await save(tester)).steps.first.photoName, 'photo_a.jpg');
    });

    testWidgets('annuler garde l\'étape telle quelle', (tester) async {
      await pumpEditor(tester, photo: 'photo_a.jpg');
      await tap(tester, key('step-photo-0'));
      await tap(tester, key('photo-camera'));

      expect(services.photos.requests, [PhotoOrigin.camera]);
      expect((await save(tester)).steps.first.photoName, 'photo_a.jpg');
    });

    testWidgets('la retirer', (tester) async {
      await pumpEditor(tester, photo: 'photo_a.jpg');
      await tap(tester, key('step-photo-0'));
      await tap(tester, key('photo-remove'));
      expect((await save(tester)).steps.first.photoName, isNull);
    });

    testWidgets('inutilisable : le dit, sans rien perdre', (tester) async {
      services.photos.failNextPick = true;
      await pumpEditor(tester, photo: 'photo_a.jpg');
      await tap(tester, key('step-photo-0'));
      await tap(tester, key('photo-gallery'));

      expect(
        find.text('Cette photo n\'a pas pu être utilisée.'),
        findsOneWidget,
      );
      expect((await save(tester)).steps.first.photoName, 'photo_a.jpg');
    });
  });

  group('plusieurs rappels', () {
    testWidgets('en ajouter jusqu\'à cinq', (tester) async {
      await pumpEditor(tester, reminders: [RoutineReminder.everyDay(hour: 7)]);
      expect(key('reminder-remove'), findsNothing);

      await tap(tester, key('reminder-add'));
      await tap(tester, key('reminder-day-1-6'));
      final saved = await save(tester);

      expect(saved.reminders, [
        RoutineReminder.everyDay(hour: 7),
        RoutineReminder(
          minutesOfDay: 20 * 60,
          weekdays: const {1, 2, 3, 4, 5, 7},
        ),
      ]);
    });

    testWidgets('pas de sixième', (tester) async {
      await pumpEditor(tester, reminders: [
        for (var h = 8; h < 12; h++) RoutineReminder.everyDay(hour: h),
      ]);
      await tap(tester, key('reminder-add'));
      expect(key('reminder-time-4'), findsOneWidget);
      expect(key('reminder-add'), findsNothing);
    });

    testWidgets('en retirer un', (tester) async {
      await pumpEditor(tester, reminders: [
        RoutineReminder.everyDay(hour: 7),
        RoutineReminder.everyDay(hour: 20),
      ]);
      await tap(tester, key('reminder-remove'));
      expect(
        (await save(tester)).reminders,
        [RoutineReminder.everyDay(hour: 20)],
      );
    });

    testWidgets('doublons et rappels sans jour ne sont pas enregistrés',
        (tester) async {
      await pumpEditor(tester, reminders: [
        RoutineReminder.everyDay(hour: 20),
        RoutineReminder(minutesOfDay: 9 * 60, weekdays: const {1}),
      ]);
      // Vide le deuxième, puis ajoute un troisième : le modèle repart du
      // dernier rappel (matin -> 20 h, tous les jours) = doublon du premier.
      await tap(tester, key('reminder-day-1-1'));
      await tap(tester, key('reminder-add'));

      expect(
        (await save(tester)).reminders,
        [RoutineReminder.everyDay(hour: 20)],
      );
    });

    testWidgets('un lecteur d\'écran entend le nom complet de chaque jour',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpEditor(tester, reminders: [
        RoutineReminder(minutesOfDay: 7 * 60, weekdays: const {1}),
      ]);

      for (final (day, name) in [(1, 'lundi'), (2, 'mardi'), (7, 'dimanche')]) {
        expect(
          find.semantics.byPredicate(
            (node) {
              final data = node.getSemanticsData();
              return data.label == name &&
                  data.hasAction(SemanticsAction.tap) &&
                  data.flagsCollection.isSelected.toBoolOrNull() == (day == 1);
            },
          ),
          findsOne,
          reason: name,
        );
      }
      semantics.dispose();
    });

    testWidgets('l\'interrupteur les coupe tous', (tester) async {
      await pumpEditor(tester, reminders: [
        RoutineReminder.everyDay(hour: 7),
        RoutineReminder.everyDay(hour: 20),
      ]);
      await tap(tester, key('reminder-switch'));
      expect((await save(tester)).reminders, isEmpty);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/screens/routine_player_screen.dart';

import 'test_helpers.dart';

const _step = RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0);
const _twoSteps = [
  RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0),
  RoutineStep(routineId: 0, label: 'Boire de l\'eau', orderIndex: 1),
];

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
  }) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      wrapForTest(HomeScreen(services: services.app), locale: locale),
    );
    await settleAfterDb(tester);
  }

  Future<int> create(WidgetTester tester, Routine routine) =>
      real(tester, () => services.repository.createRoutine(routine));

  Future<void> openMenu(WidgetTester tester, String routineName) async {
    await tester.tap(find.byTooltip('Options de « $routineName »'));
    await tester.pumpAndSettle();
  }

  /// Ordre d'affichage des cartes, lu de haut en bas à l'écran.
  List<String> displayedOrder(WidgetTester tester, List<String> names) {
    final sorted = [...names]..sort((a, b) => tester
        .getTopLeft(find.text(a))
        .dy
        .compareTo(tester.getTopLeft(find.text(b)).dy));
    return sorted;
  }

  testWidgets('affiche la liste des routines après le chargement', (tester) async {
    await create(tester, const Routine(name: 'Routine du matin', steps: [_step]));

    await pumpHome(tester);

    expect(find.text('Routine du matin'), findsOneWidget);
    expect(find.text('1 étape'), findsOneWidget);
  });

  testWidgets(
      'le résumé d\'une carte ne donne les minuteurs que pour ce qu\'ils sont '
      'quand certaines étapes n\'ont pas de limite', (tester) async {
    await create(
      tester,
      const Routine(name: 'Soir', steps: [
        RoutineStep(routineId: 0, label: 'A', orderIndex: 0, durationSeconds: 60),
        RoutineStep(routineId: 0, label: 'B', orderIndex: 1),
        RoutineStep(routineId: 0, label: 'C', orderIndex: 2, durationSeconds: 120),
      ]),
    );

    await pumpHome(tester);

    // Pas "3 étapes · 3 min" : l'étape B prend le temps qu'elle prend.
    expect(find.text('3 étapes · minuteurs : 3 min'), findsOneWidget);
  });

  testWidgets(
      'le résumé d\'une carte donne la durée de la routine quand toutes ses '
      'étapes ont un minuteur', (tester) async {
    await create(
      tester,
      const Routine(name: 'Soir', steps: [
        RoutineStep(routineId: 0, label: 'A', orderIndex: 0, durationSeconds: 60),
        RoutineStep(routineId: 0, label: 'B', orderIndex: 1, durationSeconds: 120),
      ]),
    );

    await pumpHome(tester);

    expect(find.text('2 étapes · 3 min'), findsOneWidget);
  });

  testWidgets('une carte indique le rappel de sa routine', (tester) async {
    await create(
      tester,
      Routine(
        name: 'Matin',
        steps: const [_step],
        reminders: [RoutineReminder.everyDay(hour: 7, minute: 30)],
      ),
    );

    await pumpHome(tester);

    expect(find.text('07:30 · tous les jours'), findsOneWidget);
  });

  testWidgets('sans aucune routine, propose d\'en créer une', (tester) async {
    await pumpHome(tester);

    expect(find.text('Aucune routine pour le moment'), findsOneWidget);

    await tester.tap(find.text('Créer une routine'));
    await tester.pumpAndSettle();

    expect(find.byType(RoutineEditorScreen), findsOneWidget);
  });

  testWidgets('"Remettre les routines d\'exemple" recrée les trois démos',
      (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Remettre les routines d\'exemple'));
    await tester.pump();
    await settleAfterDb(tester);
    // Trois routines et leurs étapes, écrites une à une : plus d'allers et
    // retours avec la base qu'une seule attente n'en laisse passer.
    await settleAfterDb(tester);

    expect(find.text('Routine du matin'), findsOneWidget);
    expect(find.text('Routine du soir'), findsOneWidget);
    expect(find.text('Sortie de la maison'), findsOneWidget);
  });

  testWidgets('le bouton + ouvre directement l\'éditeur, sans limite de routines',
      (tester) async {
    for (var i = 0; i < 5; i++) {
      await create(tester, Routine(name: 'Routine $i', steps: const [_step]));
    }

    await pumpHome(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(RoutineEditorScreen), findsOneWidget);
  });

  testWidgets('affiche la bannière de reprise quand une routine est en pause',
      (tester) async {
    final id = await create(
      tester,
      const Routine(name: 'Routine du matin', steps: _twoSteps),
    );
    await real(
      tester,
      () => services.activeRunStore.save(ActiveRunState(
        routineId: id,
        routineName: 'Routine du matin',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      )),
    );

    await pumpHome(tester);

    expect(find.text('En pause : Routine du matin'), findsOneWidget);

    await tester.tap(find.text('Reprendre'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.byType(RoutinePlayerScreen), findsOneWidget);
    expect(find.text('Étape 2 sur 2'), findsOneWidget);
  });

  testWidgets('une pause dont la routine n\'existe plus est oubliée',
      (tester) async {
    await create(tester, const Routine(name: 'Autre', steps: [_step]));
    await real(
      tester,
      () => services.activeRunStore.save(ActiveRunState(
        routineId: 999,
        routineName: 'Routine supprimée',
        stepIndex: 2,
        startedAt: DateTime(2026, 3, 10, 8),
      )),
    );

    await pumpHome(tester);

    expect(find.textContaining('En pause'), findsNothing);
    expect(await real(tester, services.activeRunStore.load), isNull);
  });

  testWidgets('toucher une routine la lance à la première étape',
      (tester) async {
    await create(tester, const Routine(name: 'Matin', steps: _twoSteps));
    await pumpHome(tester);

    await tester.tap(find.text('Matin'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.byType(RoutinePlayerScreen), findsOneWidget);
    expect(find.text('Étape 1 sur 2'), findsOneWidget);
  });

  testWidgets('toucher une routine sans étape ouvre l\'éditeur plutôt que le lecteur',
      (tester) async {
    await create(tester, const Routine(name: 'Vide'));
    await pumpHome(tester);

    await tester.tap(find.text('Vide'));
    await tester.pumpAndSettle();

    expect(find.byType(RoutineEditorScreen), findsOneWidget);
    expect(find.byType(RoutinePlayerScreen), findsNothing);
  });

  group('toucher la routine déjà en pause', () {
    Future<void> prepare(WidgetTester tester) async {
      final id = await create(
        tester,
        const Routine(name: 'Matin', steps: _twoSteps),
      );
      await real(
        tester,
        () => services.activeRunStore.save(ActiveRunState(
          routineId: id,
          routineName: 'Matin',
          stepIndex: 1,
          startedAt: DateTime(2026, 3, 10, 8),
        )),
      );
      await pumpHome(tester);
      await tester.tap(find.text('Matin'));
      await tester.pumpAndSettle();
    }

    testWidgets('demande s\'il faut reprendre ou recommencer', (tester) async {
      await prepare(tester);

      expect(find.text('Cette routine est en pause'), findsOneWidget);
      expect(find.byType(RoutinePlayerScreen), findsNothing);
    });

    testWidgets('"Reprendre" rouvre à l\'étape laissée', (tester) async {
      await prepare(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Reprendre').last);
      await tester.pump();
      await settleAfterDb(tester);

      expect(find.text('Étape 2 sur 2'), findsOneWidget);
    });

    testWidgets('"Recommencer" efface la pause et repart du début',
        (tester) async {
      await prepare(tester);

      await tester.tap(find.text('Recommencer'));
      await tester.pump();
      await settleAfterDb(tester);

      expect(find.text('Étape 1 sur 2'), findsOneWidget);
    });
  });

  testWidgets('supprimer une routine demande confirmation puis la retire de la liste',
      (tester) async {
    await create(tester, const Routine(name: 'À supprimer', steps: [_step]));
    await create(tester, const Routine(name: 'À garder', steps: [_step]));
    await pumpHome(tester);

    await openMenu(tester, 'À supprimer');
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette routine ?'), findsOneWidget);
    // Tant que ce n'est pas confirmé, rien n'est supprimé.
    expect(await real(tester, services.repository.countRoutines), 2);

    await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('À supprimer'), findsNothing);
    expect(find.text('À garder'), findsOneWidget);
    expect(await real(tester, services.repository.countRoutines), 1);
  });

  testWidgets('annuler la suppression conserve la routine', (tester) async {
    await create(tester, const Routine(name: 'Matin', steps: [_step]));
    await pumpHome(tester);

    await openMenu(tester, 'Matin');
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Matin'), findsOneWidget);
    expect(await real(tester, services.repository.countRoutines), 1);
  });

  testWidgets('supprimer la routine en pause efface aussi sa pause',
      (tester) async {
    final id = await create(
      tester,
      const Routine(name: 'Matin', steps: _twoSteps),
    );
    await create(tester, const Routine(name: 'Soir', steps: [_step]));
    await real(
      tester,
      () => services.activeRunStore.save(ActiveRunState(
        routineId: id,
        routineName: 'Matin',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      )),
    );
    await pumpHome(tester);

    await openMenu(tester, 'Matin');
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.textContaining('En pause'), findsNothing);
    expect(await real(tester, services.activeRunStore.load), isNull);
  });

  testWidgets('dupliquer ajoute une copie en fin de liste', (tester) async {
    await create(tester, const Routine(name: 'Matin', steps: _twoSteps));
    await pumpHome(tester);

    await openMenu(tester, 'Matin');
    await tester.tap(find.text('Dupliquer'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('Matin (copie)'), findsOneWidget);
    final routines = await real(tester, services.repository.getAllRoutines);
    expect(routines.map((r) => r.name), ['Matin', 'Matin (copie)']);
    expect(routines.last.steps, hasLength(2));
  });

  testWidgets('"Descendre" et "Monter" réordonnent la liste durablement',
      (tester) async {
    // Sans la carte « Maintenant », qui sort une routine de la liste (voir
    // home_now_card_test.dart).
    await services.settings.setShowSuggestion(false);
    for (final name in ['A', 'B', 'C']) {
      await create(tester, Routine(name: name, steps: const [_step]));
    }
    await pumpHome(tester);
    expect(displayedOrder(tester, ['A', 'B', 'C']), ['A', 'B', 'C']);

    await openMenu(tester, 'A');
    await tester.tap(find.text('Descendre'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(displayedOrder(tester, ['A', 'B', 'C']), ['B', 'A', 'C']);

    await openMenu(tester, 'C');
    await tester.tap(find.text('Monter'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(displayedOrder(tester, ['A', 'B', 'C']), ['B', 'C', 'A']);
    final saved = await real(tester, services.repository.getAllRoutines);
    expect(saved.map((r) => r.name), ['B', 'C', 'A']);
  });

  testWidgets('la première routine ne propose pas "Monter", la dernière pas "Descendre"',
      (tester) async {
    await services.settings.setShowSuggestion(false);
    await create(tester, const Routine(name: 'A', steps: [_step]));
    await create(tester, const Routine(name: 'B', steps: [_step]));
    await pumpHome(tester);

    await openMenu(tester, 'A');
    expect(find.text('Monter'), findsNothing);
    expect(find.text('Descendre'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5)); // referme le menu
    await tester.pumpAndSettle();

    await openMenu(tester, 'B');
    expect(find.text('Monter'), findsOneWidget);
    expect(find.text('Descendre'), findsNothing);
  });

  testWidgets('les rappels sont synchronisés au chargement', (tester) async {
    await create(
      tester,
      Routine(
        name: 'Matin',
        steps: const [_step],
        reminders: [RoutineReminder(
          minutesOfDay: 8 * 60,
          weekdays: const {DateTime.monday, DateTime.tuesday},
        )],
      ),
    );
    await create(tester, const Routine(name: 'Sans rappel', steps: [_step]));

    await pumpHome(tester);

    expect(services.reminders.syncCount, greaterThanOrEqualTo(1));
    expect(services.reminders.lastPlan, hasLength(2));
    expect(services.reminders.lastPlan.first.routineName, 'Matin');
  });

  testWidgets('toucher la notification d\'un rappel ouvre la routine concernée',
      (tester) async {
    await create(tester, const Routine(name: 'Autre', steps: [_step]));
    final id = await create(
      tester,
      const Routine(name: 'Matin', steps: _twoSteps),
    );
    await pumpHome(tester);

    services.reminders.simulateNotificationTap(id);
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.byType(RoutinePlayerScreen), findsOneWidget);
    expect(find.text('Étape 1 sur 2'), findsOneWidget);
    expect(services.reminders.launchRequest.value, isNull);
  });

  testWidgets('une notification reçue avant l\'affichage est traitée après le chargement',
      (tester) async {
    final id = await create(
      tester,
      const Routine(name: 'Matin', steps: _twoSteps),
    );
    services.reminders.simulateNotificationTap(id);

    await pumpHome(tester);
    await settleAfterDb(tester);

    expect(find.byType(RoutinePlayerScreen), findsOneWidget);
  });

  testWidgets('une notification pour une routine disparue est ignorée sans erreur',
      (tester) async {
    await create(tester, const Routine(name: 'Matin', steps: [_step]));
    await pumpHome(tester);

    services.reminders.simulateNotificationTap(404);
    await tester.pump();

    expect(find.byType(RoutinePlayerScreen), findsNothing);
    expect(services.reminders.launchRequest.value, isNull);
  });

  testWidgets('s\'affiche en anglais quand la langue est l\'anglais',
      (tester) async {
    await create(tester, const Routine(name: 'Morning', steps: _twoSteps));

    await pumpHome(tester, locale: const Locale('en'));

    expect(find.text('My Routines'), findsOneWidget);
    expect(find.text('New routine'), findsOneWidget);
    expect(find.text('2 steps'), findsOneWidget);
  });

  testWidgets('tient sur un écran de téléphone, noms longs et grande police compris',
      (tester) async {
    usePhoneSurface(tester);
    final id = await create(
      tester,
      Routine(
        name: 'Une routine au nom vraiment très long pour vérifier le retour à la ligne',
        steps: _twoSteps,
        reminders: [RoutineReminder.everyDay(hour: 7, minute: 30)],
      ),
    );
    await real(
      tester,
      () => services.activeRunStore.save(ActiveRunState(
        routineId: id,
        routineName:
            'Une routine au nom vraiment très long pour vérifier le retour à la ligne',
        stepIndex: 1,
        startedAt: DateTime(2026, 3, 10, 8),
      )),
    );

    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.6),
        ),
        child: wrapForTest(HomeScreen(services: services.app)),
      ),
    );
    await settleAfterDb(tester);

    // Un débordement de mise en page lèverait une exception ici.
    expect(tester.takeException(), isNull);
    expect(find.textContaining('En pause'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/theme/routine_icons.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;
  late GlobalKey<NavigatorState> navigatorKey;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
    navigatorKey = GlobalKey<NavigatorState>();
  });

  /// Ouvre l'éditeur par-dessus une page factice, comme depuis l'accueil.
  Future<void> pumpEditor(
    WidgetTester tester, {
    Routine? existing,
    bool phone = false,
  }) async {
    if (phone) usePhoneSurface(tester);
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(wrapForTest(
      const Scaffold(body: Center(child: Text('accueil-factice'))),
      navigatorKey: navigatorKey,
    ));
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => RoutineEditorScreen(
          services: services.app,
          existingRoutine: existing,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool editorIsOpen() => find.byType(RoutineEditorScreen).evaluate().isNotEmpty;

  final nameField = find.byKey(const ValueKey('routine-name-field'));
  final stepFields = find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == 'Nom de l\'étape',
  );
  final saveButton = find.byKey(const ValueKey('editor-save'));

  Future<void> save(WidgetTester tester) async {
    await tester.tap(saveButton);
    await tester.pump();
    await settleAfterDb(tester);
    await tester.pumpAndSettle();
  }

  /// Fait défiler la page jusqu'à rendre [finder] visible (le bas de
  /// l'éditeur — le rappel — n'est pas construit tant qu'il est hors écran).
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.dragUntilVisible(
      finder,
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<Routine> createExisting(WidgetTester tester, Routine routine) async {
    final id = await real(tester, () => services.repository.createRoutine(routine));
    final saved =
        await real<Routine?>(tester, () => services.repository.getRoutine(id));
    return saved!;
  }

  Future<List<Routine>> savedRoutines(WidgetTester tester) =>
      real(tester, services.repository.getAllRoutines);

  group('contenu', () {
    testWidgets('nouvelle routine : une étape vide par défaut', (tester) async {
      await pumpEditor(tester);

      expect(find.text('Nouvelle routine'), findsOneWidget);
      expect(stepFields, findsOneWidget);
      expect(find.text('Partir d\'un modèle'), findsOneWidget);
    });

    testWidgets('modifier une routine existante pré-remplit les champs',
        (tester) async {
      final existing = await createExisting(
        tester,
        const Routine(name: 'Routine du soir', steps: [
          RoutineStep(
            routineId: 0,
            label: 'Se brosser les dents',
            orderIndex: 0,
            durationSeconds: 120,
          ),
          RoutineStep(routineId: 0, label: 'Pyjama', orderIndex: 1),
        ]),
      );

      await pumpEditor(tester, existing: existing);

      expect(find.text('Modifier la routine'), findsOneWidget);
      expect(find.text('Routine du soir'), findsOneWidget);
      expect(find.text('Se brosser les dents'), findsOneWidget);
      expect(find.text('Pyjama'), findsOneWidget);
      expect(find.text('2 min'), findsOneWidget); // durée de la 1re étape
      expect(find.text('Pas de limite'), findsOneWidget); // la 2de
      expect(find.text('2 étapes · minuteur : 2 min'), findsOneWidget);
      // Les modèles ne sont proposés que pour une nouvelle routine.
      expect(find.text('Partir d\'un modèle'), findsNothing);
    });

    testWidgets('sauvegarder une nouvelle routine valide l\'enregistre et revient en arrière',
        (tester) async {
      await pumpEditor(tester);

      await tester.enterText(nameField, '  Ma routine  ');
      await tester.enterText(stepFields.first, 'Première étape');
      await save(tester);

      expect(editorIsOpen(), isFalse);
      final routines = await savedRoutines(tester);
      expect(routines, hasLength(1));
      expect(routines.single.name, 'Ma routine'); // espaces retirés
      expect(routines.single.steps.single.label, 'Première étape');
      expect(routines.single.reminders, isEmpty);
    });

    testWidgets('sauvegarder sans nom ni étape affiche un message et reste sur l\'écran',
        (tester) async {
      await pumpEditor(tester);

      await tester.tap(saveButton);
      await tester.pump();

      expect(
        find.text('Donnez un nom à la routine et au moins une étape.'),
        findsOneWidget,
      );
      expect(find.text('Donnez un nom à la routine'), findsOneWidget);
      expect(editorIsOpen(), isTrue);
      expect(await real(tester, services.repository.countRoutines), 0);
    });

    testWidgets('les étapes laissées vides ne sont pas enregistrées',
        (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Routine');
      await tester.enterText(stepFields.first, 'Seule étape');
      await tester.tap(find.text('Ajouter une étape'));
      await tester.pumpAndSettle();

      await save(tester);

      expect((await savedRoutines(tester)).single.steps, hasLength(1));
    });

    testWidgets('ajouter une étape augmente le nombre de champs', (tester) async {
      await pumpEditor(tester);

      await tester.tap(find.text('Ajouter une étape'));
      await tester.pumpAndSettle();

      expect(stepFields, findsNWidgets(2));
    });

    testWidgets('supprimer une étape retire son champ', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(stepFields.first, 'À garder');
      await tester.tap(find.text('Ajouter une étape'));
      await tester.pumpAndSettle();
      await tester.enterText(stepFields.last, 'À retirer');
      await tester.pump();

      await tester.tap(find.byTooltip('Retirer cette étape').last);
      await tester.pumpAndSettle();

      expect(stepFields, findsOneWidget);
      expect(find.text('À garder'), findsOneWidget);
      expect(find.text('À retirer'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('modifier conserve l\'identité, l\'origine et la position de la routine',
        (tester) async {
      await real(
        tester,
        () => services.repository.createRoutine(const Routine(name: 'Avant')),
      );
      final existing = await createExisting(
        tester,
        const Routine(name: 'Démo', isDemo: true, steps: [
          RoutineStep(routineId: 0, label: 'Étape', orderIndex: 0),
        ]),
      );
      await real(
        tester,
        () => services.repository.createRoutine(const Routine(name: 'Après')),
      );

      await pumpEditor(tester, existing: existing);
      await tester.enterText(nameField, 'Démo renommée');
      await save(tester);

      final routines = await savedRoutines(tester);
      expect(routines.map((r) => r.name), ['Avant', 'Démo renommée', 'Après']);
      expect(routines[1].id, existing.id);
      expect(routines[1].isDemo, isTrue);
    });
  });

  group('icônes', () {
    testWidgets('choisir une icône d\'étape ouvre le sélecteur et l\'enregistre',
        (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Routine');
      await tester.enterText(stepFields.first, 'Étape');

      await tester.tap(find.byKey(const ValueKey('step-icon-0')));
      await tester.pumpAndSettle();
      expect(find.text('Choisir une icône'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('icon-choice-2')));
      await tester.pumpAndSettle();
      expect(find.text('Choisir une icône'), findsNothing);

      await save(tester);
      expect(
        (await savedRoutines(tester)).single.steps.single.iconCodePoint,
        kRoutineIconChoices[2].codePoint,
      );
    });

    testWidgets('fermer le sélecteur sans choisir ne change rien', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Routine');
      await tester.enterText(stepFields.first, 'Étape');

      await tester.tap(find.byKey(const ValueKey('step-icon-0')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // en dehors de la feuille
      await tester.pumpAndSettle();

      await save(tester);
      expect(
        (await savedRoutines(tester)).single.steps.single.iconCodePoint,
        isNull,
      );
    });

    testWidgets('l\'icône de la routine se choisit et s\'enregistre',
        (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Routine');
      await tester.enterText(stepFields.first, 'Étape');

      await tester.tap(find.byKey(const ValueKey('routine-icon-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('icon-choice-4')));
      await tester.pumpAndSettle();

      await save(tester);
      expect(
        (await savedRoutines(tester)).single.iconCodePoint,
        kRoutineIconChoices[4].codePoint,
      );
    });
  });

  group('durée d\'une étape', () {
    Future<void> openDurationSheet(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('step-duration-0')));
      await tester.pumpAndSettle();
    }

    testWidgets('une durée proposée se choisit d\'un appui', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Routine');
      await tester.enterText(stepFields.first, 'Étape');

      await openDurationSheet(tester);
      expect(find.text('Durée de l\'étape'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '5 min'));
      await tester.pump();
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ActionChip, '5 min'), findsOneWidget);
      await save(tester);
      expect(
        (await savedRoutines(tester)).single.steps.single.durationSeconds,
        300,
      );
    });

    testWidgets('les boutons +/− ajustent la durée', (tester) async {
      await pumpEditor(tester);
      await openDurationSheet(tester);

      // Part de 1 min quand l'étape n'a pas encore de durée.
      await tester.tap(find.text('+15 s'));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('duration-value'))).data,
        '1 min 15 s',
      );

      await tester.tap(find.text('+1 min'));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('duration-value'))).data,
        '2 min 15 s',
      );
    });

    testWidgets('la durée ne descend jamais sous le minimum', (tester) async {
      await pumpEditor(tester);
      await openDurationSheet(tester);

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('−1 min'));
        await tester.pump();
      }

      expect(
        tester.widget<Text>(find.byKey(const ValueKey('duration-value'))).data,
        '5 s',
      );
    });

    testWidgets('"Pas de limite" retire la durée d\'une étape', (tester) async {
      final existing = await createExisting(
        tester,
        const Routine(name: 'Soir', steps: [
          RoutineStep(
            routineId: 0,
            label: 'Lecture',
            orderIndex: 0,
            durationSeconds: 600,
          ),
        ]),
      );
      await pumpEditor(tester, existing: existing);

      await openDurationSheet(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Pas de limite'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(
        (await savedRoutines(tester)).single.steps.single.durationSeconds,
        isNull,
      );
    });

    testWidgets('refermer la feuille sans valider conserve la durée',
        (tester) async {
      final existing = await createExisting(
        tester,
        const Routine(name: 'Soir', steps: [
          RoutineStep(
            routineId: 0,
            label: 'Lecture',
            orderIndex: 0,
            durationSeconds: 600,
          ),
        ]),
      );
      await pumpEditor(tester, existing: existing);

      await openDurationSheet(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '30 s'));
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ActionChip, '10 min'), findsOneWidget);
    });
  });

  group('modèles', () {
    testWidgets('choisir un modèle remplit le nom et les étapes', (tester) async {
      await pumpEditor(tester);

      await tester.tap(find.text('Partir d\'un modèle'));
      await tester.pumpAndSettle();
      expect(find.text('Modèles'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('template-shower')));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Douche'), findsOneWidget);
      expect(stepFields, findsNWidgets(5));

      await save(tester);
      final routine = (await savedRoutines(tester)).single;
      expect(routine.name, 'Douche');
      expect(routine.steps, hasLength(5));
      expect(routine.steps[1].durationSeconds, 600);
      expect(routine.isDemo, isFalse);
    });

    testWidgets('sur du contenu déjà saisi, demande avant de remplacer',
        (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Mon brouillon');
      await tester.pump();

      await tester.tap(find.text('Partir d\'un modèle'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('template-shower')));
      await tester.pumpAndSettle();

      expect(find.text('Remplacer par le modèle ?'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Mon brouillon'), findsOneWidget);

      // Seconde tentative, confirmée cette fois.
      await tester.tap(find.text('Partir d\'un modèle'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('template-shower')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remplacer'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Douche'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('quitter', () {
    testWidgets('sans modification, le retour ferme directement', (tester) async {
      await pumpEditor(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(editorIsOpen(), isFalse);
    });

    testWidgets('avec des modifications, demande confirmation', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Brouillon');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
      expect(editorIsOpen(), isTrue);
    });

    testWidgets('"Continuer" garde l\'éditeur ouvert avec la saisie', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Brouillon');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      expect(editorIsOpen(), isTrue);
      expect(find.widgetWithText(TextField, 'Brouillon'), findsOneWidget);
    });

    testWidgets('"Quitter" ferme sans rien enregistrer', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(nameField, 'Brouillon');
      await tester.enterText(stepFields.first, 'Étape');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Quitter'));
      await tester.pumpAndSettle();

      expect(editorIsOpen(), isFalse);
      expect(await real(tester, services.repository.countRoutines), 0);
    });

    testWidgets('une étape vide ajoutée puis rien d\'autre ne compte pas comme modification',
        (tester) async {
      final existing = await createExisting(
        tester,
        const Routine(name: 'Soir', steps: [
          RoutineStep(routineId: 0, label: 'Lecture', orderIndex: 0),
        ]),
      );
      await pumpEditor(tester, existing: existing);
      await tester.tap(find.text('Ajouter une étape'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(editorIsOpen(), isFalse);
    });
  });

  group('rappel', () {
    final reminderSwitch = find.byKey(const ValueKey('reminder-switch'));

    Future<void> fillValid(WidgetTester tester) async {
      await tester.enterText(nameField, 'Matin');
      await tester.enterText(stepFields.first, 'Se lever');
      await tester.pump();
    }

    Future<void> enableReminder(WidgetTester tester) async {
      await scrollTo(tester, reminderSwitch);
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();
    }

    testWidgets('désactivé par défaut : aucune permission demandée', (tester) async {
      await pumpEditor(tester);
      await scrollTo(tester, reminderSwitch);

      expect(tester.widget<SwitchListTile>(reminderSwitch).value, isFalse);
      expect(find.byKey(const ValueKey('reminder-time')), findsNothing);
      expect(services.reminders.permissionRequests, 0);
    });

    testWidgets('l\'activer demande la permission et enregistre un rappel quotidien à 8 h',
        (tester) async {
      await pumpEditor(tester);
      await fillValid(tester);

      await enableReminder(tester);

      expect(services.reminders.permissionRequests, 1);
      expect(find.byKey(const ValueKey('reminder-time')), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);

      await save(tester);
      final reminder = (await savedRoutines(tester)).single.reminders.single;
      expect(reminder, RoutineReminder.everyDay(hour: 8));
    });

    testWidgets('décocher des jours restreint le rappel', (tester) async {
      await pumpEditor(tester);
      await fillValid(tester);
      await enableReminder(tester);

      for (final day in [DateTime.saturday, DateTime.sunday]) {
        final chip = find.byKey(ValueKey('reminder-day-$day'));
        await scrollTo(tester, chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }
      await save(tester);

      expect(
        (await savedRoutines(tester)).single.reminders.single.weekdays,
        {1, 2, 3, 4, 5},
      );
    });

    testWidgets('sans aucun jour, prévient et n\'enregistre pas de rappel',
        (tester) async {
      await pumpEditor(tester);
      await fillValid(tester);
      await enableReminder(tester);

      for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
        final chip = find.byKey(ValueKey('reminder-day-$day'));
        await scrollTo(tester, chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      await scrollTo(
        tester,
        find.text('Aucun jour choisi : le rappel ne sera pas programmé.'),
      );
      await save(tester);
      expect((await savedRoutines(tester)).single.reminders, isEmpty);
    });

    testWidgets('permission refusée : le dit sans bloquer l\'enregistrement',
        (tester) async {
      services.reminders.permissionGranted = false;
      await pumpEditor(tester);
      await fillValid(tester);

      await enableReminder(tester);

      await scrollTo(
        tester,
        find.textContaining('Les notifications sont désactivées'),
      );
      await save(tester);
      expect((await savedRoutines(tester)).single.reminders, hasLength(1));
    });

    testWidgets('un rappel existant est pré-rempli, et le désactiver le supprime',
        (tester) async {
      final existing = await createExisting(
        tester,
        Routine(
          name: 'Matin',
          steps: const [
            RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0),
          ],
          reminders: [RoutineReminder(
            minutesOfDay: 6 * 60 + 45,
            weekdays: const {DateTime.monday, DateTime.thursday},
          )],
        ),
      );
      await pumpEditor(tester, existing: existing);
      await scrollTo(tester, reminderSwitch);

      expect(tester.widget<SwitchListTile>(reminderSwitch).value, isTrue);
      expect(find.text('06:45'), findsOneWidget);
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const ValueKey('reminder-day-${DateTime.monday}')),
            )
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const ValueKey('reminder-day-${DateTime.tuesday}')),
            )
            .selected,
        isFalse,
      );

      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();
      await save(tester);

      expect((await savedRoutines(tester)).single.reminders, isEmpty);
    });
  });

  testWidgets('tient sur un écran de téléphone, grande police comprise',
      (tester) async {
    usePhoneSurface(tester);
    final existing = await createExisting(
      tester,
      Routine(
        name: 'Une routine au nom assez long pour remplir le champ',
        steps: const [
          RoutineStep(
            routineId: 0,
            label: 'Une étape au libellé long, qui dépasse largement la largeur',
            orderIndex: 0,
            durationSeconds: 5400,
          ),
          RoutineStep(routineId: 0, label: 'Courte', orderIndex: 1),
        ],
        reminders: [RoutineReminder.everyDay(hour: 21, minute: 15)],
      ),
    );
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.6),
        ),
        child: wrapForTest(
          RoutineEditorScreen(services: services.app, existingRoutine: existing),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Jusqu'en bas : la section rappel et ses sept jours doivent tenir aussi.
    await tester.dragUntilVisible(
      find.byKey(const ValueKey('reminder-day-${DateTime.sunday}')),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

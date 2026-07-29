import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/services/purchase_service.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;

  setUp(() {
    repository = newTestRepository();
  });

  // Pousse l'écran via un vrai Navigator (au lieu de le poser en `home`)
  // pour pouvoir vérifier que "Enregistrer" fait bien un `pop`.
  Future<void> pumpEditor(
    WidgetTester tester, {
    Routine? existingRoutine,
    PurchaseService? purchaseService,
  }) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      home: const Scaffold(body: Text('placeholder')),
    ));
    navigatorKey.currentState!.push(MaterialPageRoute(
      builder: (_) => RoutineEditorScreen(
        repository: repository,
        purchaseService: purchaseService ?? PurchaseService.forTesting(),
        existingRoutine: existingRoutine,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('nouvelle routine : une étape vide par défaut', (tester) async {
    await pumpEditor(tester);

    expect(find.text('Nouvelle routine'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Nom de la routine'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2)); // nom + 1 étape
  });

  testWidgets('modifier une routine existante pré-remplit les champs', (tester) async {
    await pumpEditor(tester, existingRoutine: const Routine(
      id: 1,
      name: 'Routine du soir',
      steps: [RoutineStep(id: 1, routineId: 1, label: 'Se laver les dents', orderIndex: 0)],
    ));

    expect(find.text('Modifier la routine'), findsOneWidget);
    expect(find.text('Routine du soir'), findsOneWidget);
    expect(find.text('Se laver les dents'), findsOneWidget);
  });

  testWidgets('sauvegarder une nouvelle routine valide l\'enregistre et revient en arrière',
      (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la routine'), 'Ma routine');
    await tester.enterText(find.byType(TextField).last, 'Première étape');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('placeholder'), findsOneWidget);
    expect(await real(tester, () => repository.countRoutines()), 1);
  });

  testWidgets('sauvegarder sans nom ni étape affiche un message et reste sur l\'écran',
      (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(find.text('Donnez un nom à la routine et au moins une étape.'), findsOneWidget);
    expect(find.text('Nouvelle routine'), findsOneWidget);
  });

  testWidgets('ajouter une étape augmente le nombre de champs', (tester) async {
    await pumpEditor(tester);

    expect(find.byType(TextField), findsNWidgets(2));

    await tester.tap(find.text('Ajouter une étape'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(3));
  });

  testWidgets('supprimer une étape retire son champ', (tester) async {
    await pumpEditor(tester, existingRoutine: const Routine(
      id: 1,
      name: 'Routine',
      steps: [
        RoutineStep(id: 1, routineId: 1, label: 'Étape A', orderIndex: 0),
        RoutineStep(id: 2, routineId: 1, label: 'Étape B', orderIndex: 1),
      ],
    ));

    expect(find.byType(TextField), findsNWidgets(3)); // nom + 2 étapes

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets(
      'choisir une icône d\'étape affiche un message quand la personnalisation est verrouillée',
      (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.byIcon(Icons.check_circle_outline));
    await tester.pumpAndSettle();

    expect(
      find.text('La personnalisation des icônes fait partie du déblocage complet.'),
      findsOneWidget,
    );
  });

  testWidgets('choisir une icône d\'étape ouvre le sélecteur une fois débloqué',
      (tester) async {
    await pumpEditor(tester, purchaseService: PurchaseService.forTesting(isUnlocked: true));

    await tester.tap(find.byIcon(Icons.check_circle_outline));
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.wb_sunny_outlined).last);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
  });
}

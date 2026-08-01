import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;

  setUp(() {
    repository = newTestRepository();
    resetMockSharedPreferences();
  });

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(wrapForTest(HomeScreen(
      repository: repository,
      activeRunStore: ActiveRunStore(),
    )));
    await settleAfterDb(tester);
  }

  testWidgets('affiche la liste des routines après le chargement', (tester) async {
    await real(tester, () => repository.createRoutine(const Routine(
          name: 'Routine du matin',
          steps: [RoutineStep(routineId: 0, label: 'Se lever', orderIndex: 0)],
        )));

    await pumpHome(tester);

    expect(find.text('Routine du matin'), findsOneWidget);
    expect(find.text('1 étape(s)'), findsOneWidget);
  });

  testWidgets('affiche un message quand aucune routine n\'existe', (tester) async {
    await pumpHome(tester);

    expect(find.text('Aucune routine pour le moment.'), findsOneWidget);
  });

  testWidgets('le bouton + ouvre directement l\'éditeur, sans limite de routines',
      (tester) async {
    for (var i = 0; i < 5; i++) {
      await real(tester, () => repository.createRoutine(Routine(name: 'Routine $i')));
    }

    await pumpHome(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(RoutineEditorScreen), findsOneWidget);
  });

  testWidgets('affiche la bannière de reprise quand une routine est en pause',
      (tester) async {
    final id = await real(tester, () => repository.createRoutine(const Routine(
          name: 'Routine du soir',
          steps: [RoutineStep(routineId: 0, label: 'Se brosser les dents', orderIndex: 0)],
        )));
    await real(tester, () => ActiveRunStore().save(ActiveRunState(
          routineId: id,
          routineName: 'Routine du soir',
          stepIndex: 0,
          startedAt: DateTime(2026, 1, 1),
        )));

    await pumpHome(tester);

    expect(find.textContaining('En pause : Routine du soir'), findsOneWidget);
    expect(find.text('Reprendre'), findsOneWidget);
  });

  testWidgets('supprimer une routine demande confirmation puis la retire de la liste',
      (tester) async {
    await real(tester, () => repository.createRoutine(const Routine(name: 'À supprimer')));

    await pumpHome(tester);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette routine ?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await tester.pump();
    await settleAfterDb(tester);
    await settleAfterDb(tester);

    expect(find.text('À supprimer'), findsNothing);
    expect(find.text('Aucune routine pour le moment.'), findsOneWidget);
  });
}

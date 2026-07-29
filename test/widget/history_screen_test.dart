import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/history_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;

  setUp(() {
    repository = newTestRepository();
  });

  Future<void> pumpHistory(WidgetTester tester) async {
    await tester.pumpWidget(wrapForTest(HistoryScreen(repository: repository)));
    await settleAfterDb(tester);
  }

  testWidgets('affiche un message quand aucun passage n\'est enregistré', (tester) async {
    await pumpHistory(tester);

    expect(find.text('Aucun passage enregistré pour le moment.'), findsOneWidget);
  });

  testWidgets('affiche les passages du plus récent au plus ancien, sans jugement visuel',
      (tester) async {
    await real(tester, () => repository.insertRun(RoutineRun(
          routineId: 1,
          routineName: 'Routine du matin',
          startedAt: DateTime(2026, 1, 1, 8, 0),
          endedAt: DateTime(2026, 1, 1, 8, 5),
          status: RunStatus.completed,
        )));
    await real(tester, () => repository.insertRun(RoutineRun(
          routineId: 1,
          routineName: 'Routine du matin',
          startedAt: DateTime(2026, 1, 2, 8, 0),
          endedAt: DateTime(2026, 1, 2, 8, 3),
          status: RunStatus.interrupted,
        )));

    await pumpHistory(tester);

    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles, hasLength(2));

    // Le plus récent (l'interrompu du 2 janvier) apparaît en premier.
    expect((tiles.first.trailing as Text).data, 'Interrompue');
    expect((tiles.last.trailing as Text).data, 'Complétée');

    // Même style pour les deux statuts : jamais de rouge/croix pour
    // "interrompue" — voir le principe de conception du produit.
    final completedStyle = (tiles.last.trailing as Text).style;
    final interruptedStyle = (tiles.first.trailing as Text).style;
    expect(interruptedStyle?.color, completedStyle?.color);
  });
}

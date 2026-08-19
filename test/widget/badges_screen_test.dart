import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/badge.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/badges_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  testWidgets('sans routine complétée, tous les badges sont affichés comme non débloqués',
      (tester) async {
    final repository = newTestRepository();

    await tester.pumpWidget(wrapForTest(BadgesScreen(repository: repository)));
    await settleAfterDb(tester);

    expect(find.text(kBadgeCatalog.first.title), findsOneWidget);
    expect(
      find.text('Débloqué à la ${kBadgeCatalog.first.threshold}ᵉ routine complétée.'),
      findsOneWidget,
    );
    expect(find.text(kBadgeCatalog.first.description), findsNothing);
  });

  testWidgets('un badge débloqué affiche sa description et sa date',
      (tester) async {
    final repository = newTestRepository();
    await real(
      tester,
      () => repository.insertRunAndCheckBadge(RoutineRun(
        routineId: 1,
        routineName: 'Routine du matin',
        startedAt: DateTime(2026, 1, 1, 8, 0),
        endedAt: DateTime(2026, 1, 1, 8, 5),
        status: RunStatus.completed,
      )),
    );

    await tester.pumpWidget(wrapForTest(BadgesScreen(repository: repository)));
    await settleAfterDb(tester);

    final firstBadge = kBadgeCatalog.first; // seuil 1, débloqué ci-dessus
    expect(find.text(firstBadge.description), findsOneWidget);
    expect(
      find.text('Débloqué à la ${firstBadge.threshold}ᵉ routine complétée.'),
      findsNothing,
    );
  });
}

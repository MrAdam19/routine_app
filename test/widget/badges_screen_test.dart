import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/badge.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/badges_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;

  setUp(() => repository = newTestRepository());

  Future<void> pumpBadges(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
  }) async {
    // Assez haut pour que tout le catalogue soit construit d'un coup.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await warmUpDatabase(tester, repository);
    await tester.pumpWidget(
      wrapForTest(BadgesScreen(repository: repository), locale: locale),
    );
    await settleAfterDb(tester);
  }

  Future<void> completeRuns(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await real(
        tester,
        () => repository.insertRunAndCheckBadge(RoutineRun(
          routineId: 1,
          routineName: 'Routine du matin',
          startedAt: DateTime(2026, 1, 1 + i, 8, 0),
          endedAt: DateTime(2026, 1, 1 + i, 8, 5),
          status: RunStatus.completed,
        )),
      );
    }
  }

  testWidgets('sans routine complétée, tous les badges sont affichés comme à venir',
      (tester) async {
    await pumpBadges(tester);

    expect(
      find.text('Aucune routine complétée pour l\'instant.'),
      findsOneWidget,
    );
    expect(find.text('Premier passage'), findsOneWidget);
    expect(find.text('Après 1 routine complétée.'), findsOneWidget);
    expect(find.text('Une routine complétée.'), findsNothing);
    // Tout le catalogue est visible, du premier au dernier seuil.
    expect(find.text('Trois cents routines'), findsOneWidget);
    expect(find.text('Après 300 routines complétées.'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(kBadgeCatalog.length));
  });

  testWidgets('un badge débloqué affiche sa description et sa date',
      (tester) async {
    await completeRuns(tester, 1);

    await pumpBadges(tester);

    expect(find.text('Une routine complétée.'), findsOneWidget);
    expect(find.text('Après 1 routine complétée.'), findsNothing);
    expect(find.text('1 routine complétée.'), findsOneWidget); // le total
    // Les suivants restent à venir.
    expect(find.text('Après 3 routines complétées.'), findsOneWidget);
  });

  testWidgets('le total suit le nombre de routines complétées', (tester) async {
    await completeRuns(tester, 3);

    await pumpBadges(tester);

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('badges-summary'))).data,
      '3 routines complétées.',
    );
    // Seuils 1 et 3 débloqués, 7 pas encore.
    expect(find.text('Habitude qui prend'), findsOneWidget);
    expect(find.text('Après 3 routines complétées.'), findsNothing);
    expect(find.text('Après 7 routines complétées.'), findsOneWidget);
  });

  testWidgets('s\'affiche en anglais quand la langue est l\'anglais',
      (tester) async {
    await completeRuns(tester, 1);

    await pumpBadges(tester, locale: const Locale('en'));

    expect(find.text('First run'), findsOneWidget);
    expect(find.text('One routine completed.'), findsOneWidget);
    expect(find.text('After 3 completed routines.'), findsOneWidget);
  });
}

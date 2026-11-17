import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/screens/history_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initSqfliteFfi);

  late RoutineRepository repository;

  // Mardi 10 mars 2026, midi : "maintenant" pour tous ces tests.
  final now = DateTime(2026, 3, 10, 12);

  setUp(() => repository = newTestRepository());

  Future<void> pumpHistory(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
  }) async {
    await warmUpDatabase(tester, repository);
    await tester.pumpWidget(
      wrapForTest(
        HistoryScreen(repository: repository, clock: () => now),
        locale: locale,
      ),
    );
    await settleAfterDb(tester);
  }

  Future<void> addRun(
    WidgetTester tester, {
    required String name,
    required DateTime endedAt,
    RunStatus status = RunStatus.completed,
    int? activeSeconds,
  }) {
    return real(
      tester,
      () => repository.insertRun(RoutineRun(
        routineId: 1,
        routineName: name,
        startedAt: endedAt.subtract(const Duration(minutes: 5)),
        endedAt: endedAt,
        status: status,
        activeSeconds: activeSeconds,
      )),
    );
  }

  testWidgets('affiche un message quand aucun passage n\'est enregistré',
      (tester) async {
    await pumpHistory(tester);

    expect(find.text('Aucun passage enregistré pour le moment.'), findsOneWidget);
  });

  testWidgets('affiche les passages du plus récent au plus ancien, sans jugement visuel',
      (tester) async {
    await addRun(tester, name: 'Ancienne', endedAt: DateTime(2026, 3, 10, 7));
    await addRun(
      tester,
      name: 'Récente',
      endedAt: DateTime(2026, 3, 10, 9),
      status: RunStatus.interrupted,
    );

    await pumpHistory(tester);

    expect(
      tester.getTopLeft(find.text('Récente')).dy,
      lessThan(tester.getTopLeft(find.text('Ancienne')).dy),
    );

    // Même style exactement pour les deux statuts : c'est le texte qui
    // informe, jamais une couleur.
    final completed = tester.widget<Text>(find.text('Complétée'));
    final interrupted = tester.widget<Text>(find.text('Interrompue'));
    expect(completed.style!.color, isNotNull);
    expect(completed.style!.color, interrupted.style!.color);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('regroupe par jour : aujourd\'hui, hier, puis la date',
      (tester) async {
    await addRun(tester, name: 'A', endedAt: DateTime(2026, 3, 10, 8));
    await addRun(tester, name: 'B', endedAt: DateTime(2026, 3, 9, 21));
    await addRun(tester, name: 'C', endedAt: DateTime(2026, 3, 9, 8));
    await addRun(tester, name: 'D', endedAt: DateTime(2026, 3, 6, 8));
    await addRun(tester, name: 'E', endedAt: DateTime(2025, 12, 24, 8));

    await pumpHistory(tester);

    expect(find.text('Aujourd\'hui'), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget); // un seul titre pour B et C
    expect(find.text('vendredi 6 mars'), findsOneWidget);
    // Une autre année s'écrit avec son millésime.
    expect(find.text('mercredi 24 décembre 2025'), findsOneWidget);
  });

  testWidgets('chaque passage indique son heure, et sa durée si elle est connue',
      (tester) async {
    await addRun(
      tester,
      name: 'Mesurée',
      endedAt: DateTime(2026, 3, 10, 8, 5),
      activeSeconds: 6 * 60 + 40,
    );
    await addRun(tester, name: 'Ancienne', endedAt: DateTime(2026, 3, 9, 7, 30));

    await pumpHistory(tester);

    expect(find.text('08:05 · 6 min'), findsOneWidget);
    expect(find.text('07:30'), findsOneWidget);
  });

  testWidgets('l\'en-tête cumule les routines complétées et le temps passé',
      (tester) async {
    await addRun(
      tester,
      name: 'A',
      endedAt: DateTime(2026, 3, 10, 8),
      activeSeconds: 600,
    );
    await addRun(
      tester,
      name: 'B',
      endedAt: DateTime(2026, 3, 8, 8),
      activeSeconds: 300,
    );
    await addRun(
      tester,
      name: 'C',
      endedAt: DateTime(2026, 1, 15, 8),
      activeSeconds: 180,
    );
    // Les interrompues n'entrent dans aucun total.
    await addRun(
      tester,
      name: 'D',
      endedAt: DateTime(2026, 3, 10, 9),
      status: RunStatus.interrupted,
      activeSeconds: 3600,
    );

    await pumpHistory(tester);

    expect(find.text('3'), findsOneWidget); // au total
    expect(find.text('routines complétées'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // ces 7 derniers jours
    expect(find.text('ces 7 derniers jours'), findsOneWidget);
    expect(find.text('18 min'), findsOneWidget); // 600 + 300 + 180 s
    expect(find.text('passées en routine'), findsOneWidget);
  });

  testWidgets('sans durée mesurée, l\'en-tête n\'affiche pas de temps',
      (tester) async {
    await addRun(tester, name: 'A', endedAt: DateTime(2026, 3, 10, 8));

    await pumpHistory(tester);

    expect(find.text('routine complétée'), findsOneWidget); // singulier
    expect(find.text('passées en routine'), findsNothing);
  });

  testWidgets('s\'affiche en anglais quand la langue est l\'anglais',
      (tester) async {
    await addRun(tester, name: 'Morning', endedAt: DateTime(2026, 3, 10, 8));
    await addRun(
      tester,
      name: 'Evening',
      endedAt: DateTime(2026, 3, 6, 21),
      status: RunStatus.interrupted,
    );

    await pumpHistory(tester, locale: const Locale('en'));

    expect(find.text('History'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Friday, March 6'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Interrupted'), findsOneWidget);
  });

  testWidgets('tient sur un écran de téléphone avec une grande police',
      (tester) async {
    usePhoneSurface(tester);
    await addRun(
      tester,
      name: 'Une routine au nom particulièrement long pour une ligne',
      endedAt: DateTime(2026, 3, 10, 8),
      activeSeconds: 5400,
    );
    await warmUpDatabase(tester, repository);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.6),
        ),
        child: wrapForTest(
          HistoryScreen(repository: repository, clock: () => now),
        ),
      ),
    );
    await settleAfterDb(tester);

    expect(tester.takeException(), isNull);
  });
}

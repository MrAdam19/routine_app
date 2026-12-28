import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/routine_templates.dart';
import 'package:routine_app/data/seed_data.dart';
import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/screens/badges_screen.dart';
import 'package:routine_app/screens/history_screen.dart';
import 'package:routine_app/screens/home_screen.dart';
import 'package:routine_app/screens/routine_editor_screen.dart';
import 'package:routine_app/screens/routine_player_screen.dart';
import 'package:routine_app/screens/settings_screen.dart';

import 'test_helpers.dart';

/// Les textes n'ont pas la même longueur d'une langue à l'autre (l'allemand
/// surtout) : chaque écran doit tenir sur un téléphone, dans toutes les
/// langues, avec une police agrandie. Un débordement fait échouer le test.
void main() {
  setUpAll(initSqfliteFfi);

  setUp(resetMockSharedPreferences);

  /// Fait défiler l'écran jusqu'en bas, pour construire tout son contenu.
  Future<void> scrollThrough(WidgetTester tester) async {
    final lists = find.byType(Scrollable);
    if (lists.evaluate().isEmpty) return;
    for (var i = 0; i < 12; i++) {
      await tester.drag(lists.first, const Offset(0, -400),
          warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  for (final code in kLanguageNames.keys) {
    testWidgets('tous les écrans tiennent en "$code"', (tester) async {
      usePhoneSurface(tester);
      final services = TestServices();
      services.reminders.permissionGranted = false;
      final l = lookupAppLocalizations(Locale(code));
      await warmUpDatabase(tester, services.repository);
      await real(
        tester,
        () => insertDemoRoutines(services.repository, languageCode: code),
      );
      final List<Routine> routines =
          await real(tester, services.repository.getAllRoutines);

      Future<void> show(String name, Widget screen) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 780),
              textScaler: TextScaler.linear(1.3),
            ),
            child: KeyedSubtree(
              key: UniqueKey(),
              child: wrapForTest(screen, locale: Locale(code)),
            ),
          ),
        );
        await settleAfterDb(tester);
        expect(tester.takeException(), isNull, reason: name);
      }

      await show('accueil', HomeScreen(services: services.app));
      expect(find.text(l.homeNowTitle), findsOneWidget);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'accueil, en bas');

      await show(
        'éditeur',
        RoutineEditorScreen(
          services: services.app,
          existingRoutine: routines.first,
        ),
      );
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'éditeur, en bas');

      await show('nouvelle routine', RoutineEditorScreen(services: services.app));
      await tester.tap(find.text(l.editorUseTemplate));
      await tester.pumpAndSettle();
      expect(find.text(templateByKey('morning').name(code)), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'modèles');

      await show(
        'lecture',
        RoutinePlayerScreen(routine: routines.first, services: services.app),
      );
      await tester.tap(find.text(l.playerNext));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: 'lecture, minuteur');

      await show('réglages', SettingsScreen(services: services.app));
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'réglages, en bas');

      await show('badges', BadgesScreen(repository: services.repository));
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'badges, en bas');

      await show('historique', HistoryScreen(repository: services.repository));
      await tester.pumpWidget(const SizedBox());
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/app_info.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/screens/settings_screen.dart';

import 'test_helpers.dart';

void main() {
  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
  }) async {
    // Assez haut pour que toutes les sections soient construites.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapForTest(SettingsScreen(services: services.app), locale: locale),
    );
    await tester.pumpAndSettle();
  }

  bool switchValue(WidgetTester tester, String title) => tester
      .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title))
      .value;

  testWidgets('affiche toutes les sections', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Apparence'), findsOneWidget);
    expect(find.text('Pendant une routine'), findsOneWidget);
    expect(find.text('Rappels'), findsOneWidget);
    expect(find.text('À propos'), findsOneWidget);
    expect(find.text(kAppVersion), findsOneWidget);
  });

  testWidgets('chaque interrupteur reflète puis modifie son réglage',
      (tester) async {
    await pumpSettings(tester);

    final cases = <String, bool Function()>{
      'Garder l\'écran allumé': () => services.settings.keepScreenOn,
      'Afficher le temps restant': () => services.settings.showRemainingTime,
      'Son': () => services.settings.soundEnabled,
      'Vibrations': () => services.settings.hapticsEnabled,
      'Confettis': () => services.settings.celebrationsEnabled,
    };

    for (final entry in cases.entries) {
      expect(switchValue(tester, entry.key), isTrue, reason: entry.key);

      await tester.tap(find.widgetWithText(SwitchListTile, entry.key));
      await tester.pumpAndSettle();

      expect(entry.value(), isFalse, reason: entry.key);
      expect(switchValue(tester, entry.key), isFalse, reason: entry.key);
    }
  });

  testWidgets('choisir un thème met à jour le réglage', (tester) async {
    await pumpSettings(tester);
    expect(services.settings.themeMode, ThemeMode.system);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sombre'));
    await tester.pumpAndSettle();
    expect(services.settings.themeMode, ThemeMode.dark);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Sombre')).selected,
      isTrue,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Clair'));
    await tester.pumpAndSettle();
    expect(services.settings.themeMode, ThemeMode.light);
  });

  testWidgets('choisir une langue la force, "Système" la relâche',
      (tester) async {
    await pumpSettings(tester);
    expect(services.settings.locale, isNull);

    await tester.tap(find.widgetWithText(ChoiceChip, 'English'));
    await tester.pumpAndSettle();
    expect(services.settings.locale, const Locale('en'));

    // Deux puces "Système" (thème et langue) : la seconde est la langue.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Système').last);
    await tester.pumpAndSettle();
    expect(services.settings.locale, isNull);
  });

  testWidgets('chaque langue de l\'app peut être choisie', (tester) async {
    await pumpSettings(tester);

    for (final MapEntry(key: code, value: name) in kLanguageNames.entries) {
      await tester.tap(find.widgetWithText(ChoiceChip, name));
      await tester.pumpAndSettle();
      expect(services.settings.locale, Locale(code), reason: name);
    }
  });

  group('notifications', () {
    testWidgets('autorisées : le dit, sans proposer de bouton', (tester) async {
      await pumpSettings(tester);

      expect(find.text('Autorisées'), findsOneWidget);
      expect(find.text('Autoriser'), findsNothing);
    });

    testWidgets('non autorisées : "Autoriser" demande la permission',
        (tester) async {
      services.reminders.permissionGranted = false;
      await pumpSettings(tester);
      expect(find.textContaining('Non autorisées'), findsOneWidget);

      // L'utilisateur accepte dans la fenêtre système.
      services.reminders.permissionGranted = true;
      await tester.tap(find.text('Autoriser'));
      await tester.pumpAndSettle();

      expect(services.reminders.permissionRequests, 1);
      expect(find.text('Autorisées'), findsOneWidget);
      expect(find.text('Autoriser'), findsNothing);
    });

    testWidgets('refus maintenu : explique où les autoriser', (tester) async {
      services.reminders.permissionGranted = false;
      await pumpSettings(tester);

      await tester.tap(find.text('Autoriser'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.textContaining('Vous pouvez les autoriser dans les réglages Android'),
        findsOneWidget,
      );
      expect(find.text('Autoriser'), findsOneWidget);
    });
  });

  testWidgets('s\'affiche en anglais quand la langue est l\'anglais',
      (tester) async {
    await pumpSettings(tester, locale: const Locale('en'));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Keep the screen on'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('tient sur un écran de téléphone avec une grande police',
      (tester) async {
    usePhoneSurface(tester);
    services.reminders.permissionGranted = false;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.6),
        ),
        child: wrapForTest(SettingsScreen(services: services.app)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.dragUntilVisible(
      find.text('Licences open source'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/app.dart';
import 'package:routine_app/data/routine_templates.dart';
import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/screens/home_screen.dart';

import 'test_helpers.dart';

/// L'app entière, de `RoutineApp` à l'accueil : démarrage, langue, thème.
void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(RoutineApp(services: services.app));
    // Démarrage en deux temps : routines de démo, puis chargement de l'accueil.
    await settleAfterDb(tester);
    await settleAfterDb(tester);
  }

  testWidgets('au premier lancement, les routines de démo sont prêtes sans rien configurer',
      (tester) async {
    await services.settings.setLocale(const Locale('fr'));

    await pumpApp(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes routines'), findsOneWidget);
    expect(find.text('Routine du matin'), findsOneWidget);
    expect(find.text('Routine du soir'), findsOneWidget);
    expect(find.text('Sortie de la maison'), findsOneWidget);
    expect(services.reminders.initCount, 1);
  });

  testWidgets('en anglais, l\'interface et les routines de démo sont en anglais',
      (tester) async {
    await services.settings.setLocale(const Locale('en'));

    await pumpApp(tester);

    expect(find.text('My Routines'), findsOneWidget);
    expect(find.text('Morning routine'), findsOneWidget);
    expect(find.text('Leaving home'), findsOneWidget);
    expect(find.text('New routine'), findsOneWidget);
  });

  /// Règle les langues préférées de l'appareil, la première en tête.
  void useDeviceLocales(WidgetTester tester, List<Locale> locales) {
    tester.platformDispatcher.localeTestValue = locales.first;
    tester.platformDispatcher.localesTestValue = locales;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  for (final code in kLanguageNames.keys) {
    testWidgets('appareil en "$code" : interface et routines de démo en "$code"',
        (tester) async {
      useDeviceLocales(tester, [Locale(code)]);

      await pumpApp(tester);

      final l = lookupAppLocalizations(Locale(code));
      expect(find.text(l.appTitle), findsOneWidget);
      expect(find.text(l.homeNewRoutine), findsOneWidget);
      for (final key in kDemoTemplateKeys) {
        expect(find.text(templateByKey(key).name(code)), findsOneWidget,
            reason: key);
      }
      expect(tester.takeException(), isNull);
    });
  }

  test('la région de l\'appareil ne compte pas', () {
    // Le choix que fait MaterialApp à partir des langues de l'appareil.
    Locale resolve(Locale device) =>
        basicLocaleListResolution([device], kSupportedLocales);

    expect(resolve(const Locale('es', 'MX')), const Locale('es'));
    expect(resolve(const Locale('de', 'AT')), const Locale('de'));
    expect(resolve(const Locale('it', 'CH')), const Locale('it'));
    expect(resolve(const Locale('nl', 'BE')), const Locale('nl'));
    expect(resolve(const Locale('pt', 'BR')), const Locale('pt'));
    expect(resolve(const Locale('pt', 'PT')), const Locale('pt'));
    expect(resolve(const Locale('pl', 'PL')), const Locale('fr'));
  });

  testWidgets('une langue non prise en charge retombe sur le français',
      (tester) async {
    useDeviceLocales(tester, const [Locale('pl', 'PL')]);

    await pumpApp(tester);

    expect(find.text('Mes routines'), findsOneWidget);
    expect(find.text('Routine du matin'), findsOneWidget);
  });

  testWidgets('plusieurs langues non prises en charge : toujours le français',
      (tester) async {
    useDeviceLocales(tester, const [Locale('pl', 'PL'), Locale('ja', 'JP')]);

    await pumpApp(tester);

    expect(find.text('Mes routines'), findsOneWidget);
  });

  testWidgets('la langue secondaire de l\'appareil est respectée',
      (tester) async {
    useDeviceLocales(tester, const [Locale('pl', 'PL'), Locale('en', 'GB')]);

    await pumpApp(tester);

    expect(find.text('My Routines'), findsOneWidget);
  });

  testWidgets('la langue de l\'appareil est suivie quand aucune n\'est forcée',
      (tester) async {
    useDeviceLocales(tester, const [Locale('fr', 'CA')]);

    await pumpApp(tester);

    expect(find.text('Mes routines'), findsOneWidget);
    expect(find.text('Routine du matin'), findsOneWidget);
  });

  testWidgets('changer de langue dans les réglages s\'applique aussitôt, sans retraduire les routines',
      (tester) async {
    await services.settings.setLocale(const Locale('fr'));
    await pumpApp(tester);

    await services.settings.setLocale(const Locale('en'));
    await tester.pump();
    await settleAfterDb(tester);

    expect(find.text('My Routines'), findsOneWidget);
    // Les routines déjà créées appartiennent à l'utilisateur : inchangées.
    expect(find.text('Routine du matin'), findsOneWidget);
    expect(await real(tester, services.repository.countRoutines), 3);
  });

  testWidgets('le thème suit le réglage', (tester) async {
    await services.settings.setLocale(const Locale('fr'));
    await services.settings.setThemeMode(ThemeMode.light);
    await pumpApp(tester);

    BuildContext homeContext() => tester.element(find.byType(HomeScreen));
    expect(Theme.of(homeContext()).brightness, Brightness.light);

    await services.settings.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    expect(Theme.of(homeContext()).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un second lancement ne recrée pas les routines de démo',
      (tester) async {
    await services.settings.setLocale(const Locale('fr'));
    await pumpApp(tester);
    expect(await real(tester, services.repository.countRoutines), 3);

    // Même stockage, nouvelle instance de l'app.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);

    expect(await real(tester, services.repository.countRoutines), 3);
  });
}

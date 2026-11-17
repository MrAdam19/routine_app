import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/app.dart';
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

  testWidgets('une langue non prise en charge retombe sur le français',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpApp(tester);

    expect(find.text('Mes routines'), findsOneWidget);
    expect(find.text('Routine du matin'), findsOneWidget);
  });

  testWidgets('plusieurs langues non prises en charge : toujours le français',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('es', 'ES');
    tester.platformDispatcher.localesTestValue = const [
      Locale('es', 'ES'),
      Locale('it', 'IT'),
    ];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpApp(tester);

    expect(find.text('Mes routines'), findsOneWidget);
  });

  testWidgets('l\'anglais en langue secondaire de l\'appareil est respecté',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
    tester.platformDispatcher.localesTestValue = const [
      Locale('de', 'DE'),
      Locale('en', 'GB'),
    ];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpApp(tester);

    expect(find.text('My Routines'), findsOneWidget);
  });

  testWidgets('la langue de l\'appareil est suivie quand aucune n\'est forcée',
      (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('fr', 'CA');
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'CA')];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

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

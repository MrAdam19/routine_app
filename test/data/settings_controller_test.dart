import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:routine_app/data/settings_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('valeurs par défaut au premier lancement', () async {
    final settings = await SettingsController.load();

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.locale, isNull);
    expect(settings.keepScreenOn, isTrue);
    expect(settings.soundEnabled, isTrue);
    expect(settings.hapticsEnabled, isTrue);
    expect(settings.showRemainingTime, isTrue);
    expect(settings.celebrationsEnabled, isTrue);
  });

  test('chaque réglage modifié se retrouve au chargement suivant', () async {
    final settings = await SettingsController.load();

    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLocale(const Locale('en'));
    await settings.setKeepScreenOn(false);
    await settings.setSoundEnabled(false);
    await settings.setHapticsEnabled(false);
    await settings.setShowRemainingTime(false);
    await settings.setCelebrationsEnabled(false);

    final reloaded = await SettingsController.load();
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.locale, const Locale('en'));
    expect(reloaded.keepScreenOn, isFalse);
    expect(reloaded.soundEnabled, isFalse);
    expect(reloaded.hapticsEnabled, isFalse);
    expect(reloaded.showRemainingTime, isFalse);
    expect(reloaded.celebrationsEnabled, isFalse);
  });

  test('revenir à la langue du système efface la langue forcée', () async {
    final settings = await SettingsController.load();
    await settings.setLocale(const Locale('en'));

    await settings.setLocale(null);

    expect((await SettingsController.load()).locale, isNull);
  });

  test('prévient ses auditeurs uniquement quand la valeur change', () async {
    final settings = await SettingsController.load();
    var notifications = 0;
    settings.addListener(() => notifications++);

    await settings.setSoundEnabled(true); // déjà vrai
    expect(notifications, 0);

    await settings.setSoundEnabled(false);
    await settings.setThemeMode(ThemeMode.light);
    expect(notifications, 2);
  });

  test('une valeur de thème inconnue retombe sur "système"', () async {
    SharedPreferences.setMockInitialValues({'settings_theme_mode': 'violet'});

    expect((await SettingsController.load()).themeMode, ThemeMode.system);
  });

  test('inMemory fonctionne sans stockage', () async {
    final settings = SettingsController.inMemory();

    await settings.setThemeMode(ThemeMode.dark);
    await settings.setShowRemainingTime(false);

    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.showRemainingTime, isFalse);
  });
}

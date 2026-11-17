import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les réglages de l'app, conservés dans `shared_preferences`. Tout widget
/// qui en dépend écoute ce contrôleur (`ListenableBuilder`) : un changement
/// s'applique immédiatement, sans redémarrage.
class SettingsController extends ChangeNotifier {
  SettingsController._(this._prefs);

  /// Réglages par défaut, jamais écrits sur disque — pour les tests et les
  /// outils (captures d'écran).
  SettingsController.inMemory() : _prefs = null;

  static Future<SettingsController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final controller = SettingsController._(prefs);
    controller._themeMode = _themeModeFromName(prefs.getString(_kThemeMode));
    final language = prefs.getString(_kLanguage);
    controller._locale =
        (language == null || language.isEmpty) ? null : Locale(language);
    controller._keepScreenOn = prefs.getBool(_kKeepScreenOn) ?? true;
    controller._soundEnabled = prefs.getBool(_kSound) ?? true;
    controller._hapticsEnabled = prefs.getBool(_kHaptics) ?? true;
    controller._showRemainingTime = prefs.getBool(_kShowRemainingTime) ?? true;
    controller._celebrationsEnabled = prefs.getBool(_kCelebrations) ?? true;
    return controller;
  }

  static const _kThemeMode = 'settings_theme_mode';
  static const _kLanguage = 'settings_language';
  static const _kKeepScreenOn = 'settings_keep_screen_on';
  static const _kSound = 'settings_sound';
  static const _kHaptics = 'settings_haptics';
  static const _kShowRemainingTime = 'settings_show_remaining_time';
  static const _kCelebrations = 'settings_celebrations';

  final SharedPreferences? _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  bool _keepScreenOn = true;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _showRemainingTime = true;
  bool _celebrationsEnabled = true;

  /// Clair, sombre, ou comme le système.
  ThemeMode get themeMode => _themeMode;

  /// Langue forcée dans l'app ; `null` = suivre la langue de l'appareil.
  Locale? get locale => _locale;

  /// Empêche l'écran de s'éteindre pendant qu'une routine est affichée.
  bool get keepScreenOn => _keepScreenOn;

  /// Petit carillon à la fin d'un minuteur et d'une routine.
  bool get soundEnabled => _soundEnabled;

  bool get hapticsEnabled => _hapticsEnabled;

  /// Affiche le décompte chiffré sous l'étape. Certaines personnes trouvent
  /// des chiffres qui défilent stressants : désactivé, il ne reste que
  /// l'anneau qui se vide, sans nombre.
  bool get showRemainingTime => _showRemainingTime;

  /// Confettis au déblocage d'un badge.
  bool get celebrationsEnabled => _celebrationsEnabled;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs?.setString(_kThemeMode, mode.name);
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _prefs?.remove(_kLanguage);
    } else {
      await _prefs?.setString(_kLanguage, locale.languageCode);
    }
  }

  Future<void> setKeepScreenOn(bool value) =>
      _setBool(_kKeepScreenOn, value, () => _keepScreenOn, (v) => _keepScreenOn = v);

  Future<void> setSoundEnabled(bool value) =>
      _setBool(_kSound, value, () => _soundEnabled, (v) => _soundEnabled = v);

  Future<void> setHapticsEnabled(bool value) =>
      _setBool(_kHaptics, value, () => _hapticsEnabled, (v) => _hapticsEnabled = v);

  Future<void> setShowRemainingTime(bool value) => _setBool(
        _kShowRemainingTime,
        value,
        () => _showRemainingTime,
        (v) => _showRemainingTime = v,
      );

  Future<void> setCelebrationsEnabled(bool value) => _setBool(
        _kCelebrations,
        value,
        () => _celebrationsEnabled,
        (v) => _celebrationsEnabled = v,
      );

  Future<void> _setBool(
    String key,
    bool value,
    bool Function() read,
    void Function(bool) write,
  ) async {
    if (read() == value) return;
    write(value);
    notifyListeners();
    await _prefs?.setBool(key, value);
  }

  static ThemeMode _themeModeFromName(String? name) {
    for (final mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return ThemeMode.system;
  }
}

import 'package:flutter/widgets.dart';

/// Langues de l'app : code → nom écrit dans sa propre langue, pour qu'on
/// retrouve la sienne même quand l'app s'affiche dans une autre.
///
/// **Français en premier** : quand aucune des langues préférées de
/// l'appareil n'est prise en charge (polonais, japonais…), Flutter retombe
/// sur la première de cette liste. La liste générée
/// `AppLocalizations.supportedLocales`, elle, est triée par ordre
/// alphabétique — d'où cette liste à part. L'anglais vient ensuite, puis les
/// autres par ordre alphabétique : c'est aussi l'ordre des réglages.
///
/// Ajouter une langue : une ligne ici, `lib/l10n/app_xx.arb`, une table dans
/// `lib/data/template_translations.dart`, et côté Android
/// `values-xx/strings.xml` et `xml/locales_config.xml`. Les tests
/// (`test/l10n/`) signalent ce qui manque.
const Map<String, String> kLanguageNames = {
  'fr': 'Français',
  'en': 'English',
  'de': 'Deutsch',
  'es': 'Español',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'pt': 'Português (Brasil)',
};

/// Les langues préférées secondaires restent respectées : un appareil réglé
/// sur "polonais, puis anglais" s'affiche en anglais.
final List<Locale> kSupportedLocales = [
  for (final code in kLanguageNames.keys) Locale(code),
];

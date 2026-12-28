import 'package:shared_preferences/shared_preferences.dart';

import 'routine_repository.dart';
import 'routine_templates.dart';

const _seededPrefsKey = 'demo_routines_seeded_v1';

/// Insère les routines de démo au tout premier lancement, pour que la
/// valeur de l'app soit visible sans que l'utilisateur ait à configurer
/// quoi que ce soit (principe "zéro configuration au premier lancement").
///
/// [languageCode] décide de la langue dans laquelle elles sont écrites en
/// base (français si elle n'est pas prise en charge). Elles ne changent plus
/// ensuite, même si la langue de l'app change : ce sont devenues les routines
/// de l'utilisateur.
Future<void> seedDemoRoutinesIfNeeded(
  RoutineRepository repository, {
  String languageCode = 'fr',
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_seededPrefsKey) == true) return;

  await insertDemoRoutines(repository, languageCode: languageCode);

  await prefs.setBool(_seededPrefsKey, true);
}

/// Insère les routines de démo sans condition — utilisé par l'état vide de
/// l'accueil ("Remettre les routines d'exemple").
Future<void> insertDemoRoutines(
  RoutineRepository repository, {
  String languageCode = 'fr',
}) async {
  for (final key in kDemoTemplateKeys) {
    await repository.createRoutine(
      templateByKey(key).toRoutine(languageCode, isDemo: true),
    );
  }
}

import 'package:flutter/widgets.dart' show IconData;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/routine.dart';
import '../models/routine_step.dart';
import '../theme/routine_icons.dart';
import 'routine_repository.dart';

const _seededPrefsKey = 'demo_routines_seeded_v1';

/// Insère les 3 routines de démo au tout premier lancement, pour que la
/// valeur de l'app soit visible sans que l'utilisateur ait à configurer
/// quoi que ce soit (principe "zéro configuration au premier lancement").
Future<void> seedDemoRoutinesIfNeeded(RoutineRepository repository) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_seededPrefsKey) == true) return;

  for (final routine in _demoRoutines()) {
    await repository.createRoutine(routine);
  }

  await prefs.setBool(_seededPrefsKey, true);
}

List<Routine> _demoRoutines() {
  return [
    Routine(
      name: 'Routine du matin',
      isDemo: true,
      steps: [
        _step('Se lever', kRoutineIconChoices[0], null, 0),
        _step('Boire un verre d\'eau', kRoutineIconChoices[1], 60, 1),
        _step("S'habiller", kRoutineIconChoices[2], null, 2),
        _step('Petit-déjeuner', kRoutineIconChoices[3], null, 3),
      ],
    ),
    Routine(
      name: 'Routine du soir',
      isDemo: true,
      steps: [
        _step('Se brosser les dents', kRoutineIconChoices[4], 120, 0),
        _step('Mettre le pyjama', kRoutineIconChoices[5], null, 1),
        _step('Préparer les affaires du lendemain', kRoutineIconChoices[6], null, 2),
        _step('Lecture calme, écrans éteints', kRoutineIconChoices[7], 600, 3),
      ],
    ),
    Routine(
      name: 'Sortie de la maison',
      isDemo: true,
      steps: [
        _step('Clés', kRoutineIconChoices[8], null, 0),
        _step('Téléphone', kRoutineIconChoices[9], null, 1),
        _step('Portefeuille', kRoutineIconChoices[10], null, 2),
        _step('Chaussures', kRoutineIconChoices[11], null, 3),
        _step('Vérifier que la porte est fermée', kRoutineIconChoices[12], null, 4),
      ],
    ),
  ];
}

RoutineStep _step(
  String label,
  IconData icon,
  int? durationSeconds,
  int orderIndex,
) {
  return RoutineStep(
    routineId: 0, // remplacé par createRoutine() au moment de l'insertion
    label: label,
    iconCodePoint: icon.codePoint,
    durationSeconds: durationSeconds,
    orderIndex: orderIndex,
  );
}

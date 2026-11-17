import 'package:flutter/material.dart';

import '../models/routine.dart';
import '../models/routine_step.dart';

/// Une étape de modèle, dans les deux langues de l'app.
class TemplateStep {
  const TemplateStep(this.fr, this.en, this.icon, [this.durationSeconds]);

  final String fr;
  final String en;
  final IconData icon;
  final int? durationSeconds;

  /// Anglais seulement s'il est demandé : le français est la langue par
  /// défaut de l'app.
  String label(String languageCode) => languageCode == 'en' ? en : fr;
}

/// Une routine prête à l'emploi : sert à la fois de routine de démo au
/// premier lancement (principe "zéro configuration") et de point de départ
/// dans l'éditeur ("Partir d'un modèle"), pour ne pas avoir à affronter une
/// page blanche.
///
/// Les textes vivent ici plutôt que dans les fichiers `.arb` : ce sont des
/// données (elles finissent en base, modifiables par l'utilisateur), pas
/// des libellés d'interface.
class RoutineTemplate {
  const RoutineTemplate({
    required this.key,
    required this.fr,
    required this.en,
    required this.icon,
    required this.steps,
  });

  final String key;
  final String fr;
  final String en;
  final IconData icon;
  final List<TemplateStep> steps;

  String name(String languageCode) => languageCode == 'en' ? en : fr;

  Routine toRoutine(String languageCode, {bool isDemo = false}) {
    return Routine(
      name: name(languageCode),
      isDemo: isDemo,
      iconCodePoint: icon.codePoint,
      steps: [
        for (var i = 0; i < steps.length; i++)
          RoutineStep(
            routineId: 0, // remplacé par createRoutine() à l'insertion
            label: steps[i].label(languageCode),
            iconCodePoint: steps[i].icon.codePoint,
            durationSeconds: steps[i].durationSeconds,
            orderIndex: i,
          ),
      ],
    );
  }
}

/// Clés des modèles insérés comme routines de démo au premier lancement.
const List<String> kDemoTemplateKeys = ['morning', 'evening', 'leaving_home'];

/// Toutes les icônes utilisées ici doivent figurer dans
/// `kRoutineIconChoices` (vérifié par test/data/routine_templates_test.dart),
/// sinon elles s'afficheraient avec l'icône par défaut une fois en base.
const List<RoutineTemplate> kRoutineTemplates = [
  RoutineTemplate(
    key: 'morning',
    fr: 'Routine du matin',
    en: 'Morning routine',
    icon: Icons.wb_sunny_outlined,
    steps: [
      TemplateStep('Se lever', 'Get up', Icons.wb_sunny_outlined),
      TemplateStep(
        "Boire un verre d'eau",
        'Drink a glass of water',
        Icons.local_drink_outlined,
        60,
      ),
      TemplateStep("S'habiller", 'Get dressed', Icons.checkroom_outlined),
      TemplateStep(
        'Petit-déjeuner',
        'Breakfast',
        Icons.free_breakfast_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'evening',
    fr: 'Routine du soir',
    en: 'Evening routine',
    icon: Icons.nightlight_outlined,
    steps: [
      TemplateStep(
        'Se brosser les dents',
        'Brush teeth',
        Icons.brush_outlined,
        120,
      ),
      TemplateStep(
        'Mettre le pyjama',
        'Put on pyjamas',
        Icons.nightlight_outlined,
      ),
      TemplateStep(
        'Préparer les affaires du lendemain',
        "Get tomorrow's things ready",
        Icons.backpack_outlined,
      ),
      TemplateStep(
        'Lecture calme, écrans éteints',
        'Quiet reading, screens off',
        Icons.menu_book_outlined,
        600,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'leaving_home',
    fr: 'Sortie de la maison',
    en: 'Leaving home',
    icon: Icons.sensor_door_outlined,
    steps: [
      TemplateStep('Clés', 'Keys', Icons.key_outlined),
      TemplateStep('Téléphone', 'Phone', Icons.smartphone_outlined),
      TemplateStep(
        'Portefeuille',
        'Wallet',
        Icons.account_balance_wallet_outlined,
      ),
      TemplateStep('Chaussures', 'Shoes', Icons.roller_skating_outlined),
      TemplateStep(
        'Vérifier que la porte est fermée',
        'Check the door is locked',
        Icons.sensor_door_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'coming_home',
    fr: 'Retour à la maison',
    en: 'Coming home',
    icon: Icons.home_outlined,
    steps: [
      TemplateStep(
        'Poser les clés à leur place',
        'Put the keys in their spot',
        Icons.key_outlined,
      ),
      TemplateStep(
        'Ranger chaussures et manteau',
        'Put away shoes and coat',
        Icons.checkroom_outlined,
      ),
      TemplateStep('Se laver les mains', 'Wash hands', Icons.wash_outlined, 30),
      TemplateStep('Vider le sac', 'Empty the bag', Icons.backpack_outlined),
      TemplateStep(
        'Boire un verre d\'eau',
        'Drink a glass of water',
        Icons.local_drink_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'shower',
    fr: 'Douche',
    en: 'Shower',
    icon: Icons.shower_outlined,
    steps: [
      TemplateStep(
        'Préparer serviette et vêtements',
        'Get towel and clothes ready',
        Icons.checkroom_outlined,
      ),
      TemplateStep('Se doucher', 'Shower', Icons.shower_outlined, 600),
      TemplateStep('Se sécher', 'Dry off', Icons.air_outlined),
      TemplateStep("S'habiller", 'Get dressed', Icons.checkroom_outlined),
      TemplateStep(
        'Étendre la serviette',
        'Hang up the towel',
        Icons.local_laundry_service_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'focus_session',
    fr: 'Séance de concentration',
    en: 'Focus session',
    icon: Icons.laptop_outlined,
    steps: [
      TemplateStep(
        'Dégager le bureau',
        'Clear the desk',
        Icons.countertops_outlined,
        120,
      ),
      TemplateStep(
        'Téléphone en silencieux, hors de vue',
        'Phone on silent, out of sight',
        Icons.do_not_disturb_on_outlined,
      ),
      TemplateStep(
        'Choisir une seule tâche',
        'Pick one single task',
        Icons.list_alt_outlined,
      ),
      TemplateStep('Travailler', 'Work', Icons.laptop_outlined, 1500),
      TemplateStep('Pause', 'Break', Icons.self_improvement_outlined, 300),
    ],
  ),
  RoutineTemplate(
    key: 'quick_tidy',
    fr: 'Rangement express',
    en: 'Quick tidy-up',
    icon: Icons.cleaning_services_outlined,
    steps: [
      TemplateStep(
        'Ramasser ce qui traîne par terre',
        'Pick up what is on the floor',
        Icons.inventory_2_outlined,
        300,
      ),
      TemplateStep(
        'Vaisselle dans l\'évier ou le lave-vaisselle',
        'Dishes into the sink or dishwasher',
        Icons.kitchen_outlined,
        300,
      ),
      TemplateStep(
        'Essuyer une surface',
        'Wipe one surface',
        Icons.cleaning_services_outlined,
        120,
      ),
      TemplateStep(
        'Sortir la poubelle',
        'Take out the bin',
        Icons.delete_outline,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'laundry',
    fr: 'Lessive',
    en: 'Laundry',
    icon: Icons.local_laundry_service_outlined,
    steps: [
      TemplateStep(
        'Rassembler le linge',
        'Gather the laundry',
        Icons.inventory_2_outlined,
      ),
      TemplateStep(
        'Lancer la machine',
        'Start the machine',
        Icons.local_laundry_service_outlined,
      ),
      TemplateStep(
        'Étendre le linge',
        'Hang the laundry',
        Icons.air_outlined,
      ),
      TemplateStep(
        'Plier et ranger',
        'Fold and put away',
        Icons.checkroom_outlined,
      ),
    ],
  ),
];

RoutineTemplate templateByKey(String key) =>
    kRoutineTemplates.firstWhere((t) => t.key == key);

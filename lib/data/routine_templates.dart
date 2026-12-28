import 'package:flutter/material.dart';

import '../models/routine.dart';
import '../models/routine_step.dart';
import 'template_translations.dart';

/// Texte d'un modèle dans la langue demandée. Le français est la langue par
/// défaut de l'app : il sert aussi quand la langue n'est pas prise en charge.
String _translated(String languageCode, {required String fr, required String en}) =>
    switch (languageCode) {
      'fr' => fr,
      'en' => en,
      _ => kTemplateTranslations[languageCode]?[fr] ?? fr,
    };

/// Une étape de modèle, en français et en anglais ; les autres langues sont
/// dans `template_translations.dart`, retrouvées par le texte français.
class TemplateStep {
  const TemplateStep(
    this.fr,
    this.en,
    this.icon, {
    this.seconds,
    this.essential = false,
  });

  final String fr;
  final String en;
  final IconData icon;

  /// Durée du minuteur ; `null` = pas de limite.
  final int? seconds;

  /// Gardée dans la version courte.
  final bool essential;

  String label(String languageCode) =>
      _translated(languageCode, fr: fr, en: en);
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

  String name(String languageCode) => _translated(languageCode, fr: fr, en: en);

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
            durationSeconds: steps[i].seconds,
            isEssential: steps[i].essential,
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
      TemplateStep(
        'Se lever',
        'Get up',
        Icons.wb_sunny_outlined,
        essential: true,
      ),
      TemplateStep(
        "Boire un verre d'eau",
        'Drink a glass of water',
        Icons.local_drink_outlined,
        seconds: 60,
      ),
      TemplateStep(
        "S'habiller",
        'Get dressed',
        Icons.checkroom_outlined,
        essential: true,
      ),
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
        seconds: 120,
        essential: true,
      ),
      TemplateStep(
        'Mettre le pyjama',
        'Put on pyjamas',
        Icons.nightlight_outlined,
        essential: true,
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
        seconds: 600,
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
        essential: true,
      ),
      TemplateStep(
        'Ranger chaussures et manteau',
        'Put away shoes and coat',
        Icons.checkroom_outlined,
      ),
      TemplateStep(
        'Se laver les mains',
        'Wash hands',
        Icons.wash_outlined,
        seconds: 30,
        essential: true,
      ),
      TemplateStep('Vider le sac', 'Empty the bag', Icons.backpack_outlined),
      TemplateStep(
        "Boire un verre d'eau",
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
      TemplateStep(
        'Se doucher',
        'Shower',
        Icons.shower_outlined,
        seconds: 600,
        essential: true,
      ),
      TemplateStep('Se sécher', 'Dry off', Icons.air_outlined, essential: true),
      TemplateStep(
        "S'habiller",
        'Get dressed',
        Icons.checkroom_outlined,
        essential: true,
      ),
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
        seconds: 120,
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
        essential: true,
      ),
      TemplateStep(
        'Travailler',
        'Work',
        Icons.laptop_outlined,
        seconds: 1500,
        essential: true,
      ),
      TemplateStep(
        'Pause',
        'Break',
        Icons.self_improvement_outlined,
        seconds: 300,
      ),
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
        seconds: 300,
        essential: true,
      ),
      TemplateStep(
        "Vaisselle dans l'évier ou le lave-vaisselle",
        'Dishes into the sink or dishwasher',
        Icons.kitchen_outlined,
        seconds: 300,
        essential: true,
      ),
      TemplateStep(
        'Essuyer une surface',
        'Wipe one surface',
        Icons.cleaning_services_outlined,
        seconds: 120,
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
      TemplateStep('Étendre le linge', 'Hang the laundry', Icons.air_outlined),
      TemplateStep(
        'Plier et ranger',
        'Fold and put away',
        Icons.checkroom_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'medication',
    fr: 'Médicaments',
    en: 'Medication',
    icon: Icons.medication_outlined,
    steps: [
      TemplateStep(
        "Préparer un verre d'eau",
        'Get a glass of water',
        Icons.local_drink_outlined,
        essential: true,
      ),
      TemplateStep(
        'Prendre les médicaments prévus',
        'Take the planned medication',
        Icons.medication_outlined,
        essential: true,
      ),
      TemplateStep(
        "Noter que c'est fait",
        'Note that it is done',
        Icons.edit_outlined,
      ),
      TemplateStep(
        'Ranger la boîte à sa place',
        'Put the box back in its spot',
        Icons.inventory_2_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'meal',
    fr: 'Repas simple',
    en: 'Simple meal',
    icon: Icons.restaurant_outlined,
    steps: [
      TemplateStep(
        'Choisir quelque chose de simple',
        'Pick something simple',
        Icons.list_alt_outlined,
        essential: true,
      ),
      TemplateStep(
        "Sortir ce qu'il faut",
        'Get everything out',
        Icons.kitchen_outlined,
      ),
      TemplateStep(
        'Cuisiner ou réchauffer',
        'Cook or heat it up',
        Icons.countertops_outlined,
        essential: true,
      ),
      TemplateStep(
        'Manger, bien assis',
        'Sit down and eat',
        Icons.dinner_dining_outlined,
        essential: true,
      ),
      TemplateStep(
        'Mettre la vaisselle à tremper',
        'Leave the dishes to soak',
        Icons.soap_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'school_bag',
    fr: 'Préparer le sac',
    en: 'Pack the bag',
    icon: Icons.backpack_outlined,
    steps: [
      TemplateStep(
        "Regarder l'horaire de demain",
        "Check tomorrow's schedule",
        Icons.calendar_today_outlined,
      ),
      TemplateStep(
        'Cahiers et livres',
        'Notebooks and books',
        Icons.menu_book_outlined,
        essential: true,
      ),
      TemplateStep(
        "Lunch et bouteille d'eau",
        'Lunch and water bottle',
        Icons.lunch_dining_outlined,
      ),
      TemplateStep(
        'Affaires spéciales (sport, musique…)',
        'Special gear (sports, music…)',
        Icons.music_note_outlined,
      ),
      TemplateStep(
        'Sac posé devant la porte',
        'Bag by the front door',
        Icons.sensor_door_outlined,
        essential: true,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'homework',
    fr: 'Devoirs',
    en: 'Homework',
    icon: Icons.school_outlined,
    steps: [
      TemplateStep(
        'Sortir une seule matière',
        'Take out a single subject',
        Icons.menu_book_outlined,
        essential: true,
      ),
      TemplateStep(
        'Lire la consigne tranquillement',
        'Read the instructions calmly',
        Icons.list_alt_outlined,
        seconds: 120,
      ),
      TemplateStep(
        'Travailler',
        'Work',
        Icons.edit_outlined,
        seconds: 900,
        essential: true,
      ),
      TemplateStep(
        'Pause : bouger un peu',
        'Break: move around a little',
        Icons.directions_walk_outlined,
        seconds: 300,
      ),
      TemplateStep(
        'Continuer encore un peu',
        'Keep going a little longer',
        Icons.edit_outlined,
        seconds: 900,
      ),
      TemplateStep(
        'Tout remettre dans le sac',
        'Put everything back in the bag',
        Icons.backpack_outlined,
        essential: true,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'groceries',
    fr: 'Courses',
    en: 'Groceries',
    icon: Icons.shopping_cart_outlined,
    steps: [
      TemplateStep(
        "Regarder ce qu'il manque",
        'Check what is missing',
        Icons.kitchen_outlined,
      ),
      TemplateStep(
        'Écrire la liste',
        'Write the list',
        Icons.edit_outlined,
        essential: true,
      ),
      TemplateStep(
        'Prendre sacs et portefeuille',
        'Take bags and wallet',
        Icons.shopping_bag_outlined,
        essential: true,
      ),
      TemplateStep(
        'Suivre la liste, un article à la fois',
        'Follow the list, one item at a time',
        Icons.shopping_cart_outlined,
        essential: true,
      ),
      TemplateStep(
        'Ranger le frais en premier',
        'Put the chilled food away first',
        Icons.kitchen_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'calm_down',
    fr: 'Retour au calme',
    en: 'Calming down',
    icon: Icons.spa_outlined,
    steps: [
      TemplateStep(
        'Aller dans un endroit tranquille',
        'Go somewhere quiet',
        Icons.chair_outlined,
        essential: true,
      ),
      TemplateStep(
        'Baisser le son et la lumière',
        'Turn down sound and light',
        Icons.lightbulb_outline,
      ),
      TemplateStep(
        'Respirer lentement',
        'Breathe slowly',
        Icons.air_outlined,
        seconds: 120,
        essential: true,
      ),
      TemplateStep(
        "Boire un peu d'eau",
        'Drink a little water',
        Icons.water_drop_outlined,
      ),
      TemplateStep(
        "Rester là aussi longtemps qu'il faut",
        'Stay there as long as you need',
        Icons.spa_outlined,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'phone_call',
    fr: 'Passer un appel',
    en: 'Making a phone call',
    icon: Icons.phone_outlined,
    steps: [
      TemplateStep(
        'Noter ce que je veux dire',
        'Write down what I want to say',
        Icons.edit_outlined,
        essential: true,
      ),
      TemplateStep(
        'Sortir le numéro et un papier',
        'Get the number and some paper',
        Icons.list_alt_outlined,
      ),
      TemplateStep(
        'Respirer une fois ou deux',
        'Take a breath or two',
        Icons.air_outlined,
        seconds: 30,
      ),
      TemplateStep('Appeler', 'Call', Icons.phone_outlined, essential: true),
      TemplateStep(
        'Noter ce qui a été dit',
        'Write down what was said',
        Icons.edit_outlined,
      ),
      TemplateStep(
        'Souffler un peu',
        'Take a moment to unwind',
        Icons.self_improvement_outlined,
        seconds: 300,
      ),
    ],
  ),
  RoutineTemplate(
    key: 'movement',
    fr: 'Bouger un peu',
    en: 'Moving a little',
    icon: Icons.directions_walk_outlined,
    steps: [
      TemplateStep(
        'Mettre des vêtements confortables',
        'Put on comfortable clothes',
        Icons.checkroom_outlined,
      ),
      TemplateStep(
        "Remplir une bouteille d'eau",
        'Fill a water bottle',
        Icons.water_drop_outlined,
      ),
      TemplateStep(
        'Commencer tout doucement',
        'Start very gently',
        Icons.self_improvement_outlined,
        seconds: 180,
      ),
      TemplateStep(
        'Bouger : marche, danse, vélo…',
        'Move: walk, dance, bike…',
        Icons.directions_walk_outlined,
        seconds: 900,
        essential: true,
      ),
      TemplateStep("S'étirer", 'Stretch', Icons.spa_outlined, seconds: 180),
      TemplateStep(
        "Boire de l'eau",
        'Drink some water',
        Icons.local_drink_outlined,
        essential: true,
      ),
    ],
  ),
];

RoutineTemplate templateByKey(String key) =>
    kRoutineTemplates.firstWhere((t) => t.key == key);

import 'package:flutter/material.dart';

/// Un badge débloqué en complétant des routines. Le seuil se compte sur le
/// total de routines **complétées** (`RunStatus.completed`) uniquement — les
/// routines interrompues ne comptent pas pour cette progression, contrairement
/// à l'historique (`history_screen.dart`) qui, lui, reste neutre entre les
/// deux statuts. Un badge non débloqué se décrit toujours par un fait simple
/// ("débloqué à la Nᵉ routine complétée"), jamais par un compte à rebours ou
/// un manque — même logique de neutralité que le reste de l'app.
class RoutineBadge {
  const RoutineBadge({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.threshold,
  });

  final String key;
  final String title;
  final String description;
  final IconData icon;
  final int threshold;
}

/// Catalogue statique des badges, par seuil croissant. Mêmes contraintes que
/// `kRoutineIconChoices` dans `lib/theme/routine_icons.dart` : les `IconData`
/// doivent rester des références statiques `Icons.xxx` pour survivre au tree
/// shaking des icônes en build release.
const List<RoutineBadge> kBadgeCatalog = [
  RoutineBadge(
    key: 'routines_completed_1',
    title: 'Premier passage',
    description: 'Une routine complétée.',
    icon: Icons.emoji_events_outlined,
    threshold: 1,
  ),
  RoutineBadge(
    key: 'routines_completed_3',
    title: 'Habitude qui prend',
    description: 'Trois routines complétées.',
    icon: Icons.star_outline,
    threshold: 3,
  ),
  RoutineBadge(
    key: 'routines_completed_7',
    title: 'Une semaine de routines',
    description: 'Sept routines complétées.',
    icon: Icons.local_florist_outlined,
    threshold: 7,
  ),
  RoutineBadge(
    key: 'routines_completed_15',
    title: 'Ça devient naturel',
    description: 'Quinze routines complétées.',
    icon: Icons.auto_awesome_outlined,
    threshold: 15,
  ),
  RoutineBadge(
    key: 'routines_completed_30',
    title: 'Un mois de routines',
    description: 'Trente routines complétées.',
    icon: Icons.military_tech_outlined,
    threshold: 30,
  ),
  RoutineBadge(
    key: 'routines_completed_60',
    title: 'Solidement installé',
    description: 'Soixante routines complétées.',
    icon: Icons.workspace_premium_outlined,
    threshold: 60,
  ),
  RoutineBadge(
    key: 'routines_completed_100',
    title: 'Cent routines',
    description: 'Cent routines complétées.',
    icon: Icons.emoji_events,
    threshold: 100,
  ),
  RoutineBadge(
    key: 'routines_completed_150',
    title: 'Cent cinquante routines',
    description: 'Cent cinquante routines complétées.',
    icon: Icons.diamond_outlined,
    threshold: 150,
  ),
  RoutineBadge(
    key: 'routines_completed_200',
    title: 'Deux cents routines',
    description: 'Deux cents routines complétées.',
    icon: Icons.auto_awesome,
    threshold: 200,
  ),
  RoutineBadge(
    key: 'routines_completed_300',
    title: 'Trois cents routines',
    description: 'Trois cents routines complétées.',
    icon: Icons.celebration_outlined,
    threshold: 300,
  ),
];

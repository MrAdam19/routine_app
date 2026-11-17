import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Un badge débloqué en complétant des routines. Le seuil se compte sur le
/// total de routines **complétées** (`RunStatus.completed`) uniquement — les
/// routines interrompues ne comptent pas pour cette progression, contrairement
/// à l'historique (`history_screen.dart`) qui, lui, reste neutre entre les
/// deux statuts. Un badge non débloqué se décrit toujours par un fait simple,
/// jamais par un compte à rebours ou un manque — même logique de neutralité
/// que le reste de l'app.
class RoutineBadge {
  const RoutineBadge({
    required this.key,
    required this.icon,
    required this.threshold,
  });

  final String key;
  final IconData icon;
  final int threshold;

  /// Titre traduit. Les textes vivent dans les fichiers `lib/l10n/*.arb`,
  /// pas dans le catalogue, pour suivre la langue de l'app.
  String title(AppLocalizations l) {
    switch (threshold) {
      case 1:
        return l.badgeTitle1;
      case 3:
        return l.badgeTitle3;
      case 7:
        return l.badgeTitle7;
      case 15:
        return l.badgeTitle15;
      case 30:
        return l.badgeTitle30;
      case 60:
        return l.badgeTitle60;
      case 100:
        return l.badgeTitle100;
      case 150:
        return l.badgeTitle150;
      case 200:
        return l.badgeTitle200;
      case 300:
        return l.badgeTitle300;
      default:
        return l.badgeTitleGeneric(threshold);
    }
  }

  String description(AppLocalizations l) => l.badgeDescription(threshold);
}

/// Catalogue statique des badges, par seuil croissant. Mêmes contraintes que
/// `kRoutineIconChoices` dans `lib/theme/routine_icons.dart` : les `IconData`
/// doivent rester des références statiques `Icons.xxx` pour survivre au tree
/// shaking des icônes en build release.
const List<RoutineBadge> kBadgeCatalog = [
  RoutineBadge(
    key: 'routines_completed_1',
    icon: Icons.emoji_events_outlined,
    threshold: 1,
  ),
  RoutineBadge(
    key: 'routines_completed_3',
    icon: Icons.star_outline,
    threshold: 3,
  ),
  RoutineBadge(
    key: 'routines_completed_7',
    icon: Icons.local_florist_outlined,
    threshold: 7,
  ),
  RoutineBadge(
    key: 'routines_completed_15',
    icon: Icons.auto_awesome_outlined,
    threshold: 15,
  ),
  RoutineBadge(
    key: 'routines_completed_30',
    icon: Icons.military_tech_outlined,
    threshold: 30,
  ),
  RoutineBadge(
    key: 'routines_completed_60',
    icon: Icons.workspace_premium_outlined,
    threshold: 60,
  ),
  RoutineBadge(
    key: 'routines_completed_100',
    icon: Icons.emoji_events,
    threshold: 100,
  ),
  RoutineBadge(
    key: 'routines_completed_150',
    icon: Icons.diamond_outlined,
    threshold: 150,
  ),
  RoutineBadge(
    key: 'routines_completed_200',
    icon: Icons.auto_awesome,
    threshold: 200,
  ),
  RoutineBadge(
    key: 'routines_completed_300',
    icon: Icons.celebration_outlined,
    threshold: 300,
  ),
];

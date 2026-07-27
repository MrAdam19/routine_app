import 'package:flutter/material.dart';

/// Icônes disponibles pour une étape de routine. On ne reconstruit jamais
/// un `IconData` à partir d'un simple entier stocké en base : le tree
/// shaker de Flutter (`--tree-shake-icons`, actif par défaut en release)
/// ne garde que les glyphes référencés statiquement via `Icons.xxx`. Cette
/// liste est donc l'unique endroit qui référence ces icônes ; le reste de
/// l'app ne fait que piocher dedans par code point.
const List<IconData> kRoutineIconChoices = [
  Icons.wb_sunny_outlined,
  Icons.local_drink_outlined,
  Icons.checkroom_outlined,
  Icons.free_breakfast_outlined,
  Icons.brush_outlined,
  Icons.nightlight_outlined,
  Icons.backpack_outlined,
  Icons.menu_book_outlined,
  Icons.key_outlined,
  Icons.smartphone_outlined,
  Icons.account_balance_wallet_outlined,
  Icons.roller_skating_outlined,
  Icons.sensor_door_outlined,
  Icons.shower_outlined,
  Icons.medication_outlined,
  Icons.pets_outlined,
  Icons.directions_walk_outlined,
  Icons.cleaning_services_outlined,
  Icons.check_circle_outline,
];

const IconData kDefaultStepIcon = Icons.check_circle_outline;

IconData iconForCodePoint(int? codePoint) {
  if (codePoint == null) return kDefaultStepIcon;
  for (final icon in kRoutineIconChoices) {
    if (icon.codePoint == codePoint) return icon;
  }
  return kDefaultStepIcon;
}

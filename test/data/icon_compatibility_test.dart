import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/theme/routine_icons.dart';

/// Les icônes proposées par la version 0.1.x, telles qu'enregistrées (par
/// code point) dans les bases des utilisateurs existants. Figé ici : si
/// l'une d'elles disparaissait du catalogue, les étapes concernées
/// perdraient leur icône sans prévenir après la mise à jour.
const _publishedIn01x = [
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

void main() {
  test('toutes les icônes de la version 0.1.x restent reconnues', () {
    for (final icon in _publishedIn01x) {
      expect(
        iconForCodePoint(icon.codePoint, fallback: Icons.help_outline),
        icon,
        reason: 'icône 0x${icon.codePoint.toRadixString(16)} retirée du catalogue',
      );
    }
  });
}

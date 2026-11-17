import 'package:flutter/material.dart';

/// Icônes disponibles pour une routine ou une étape. On ne reconstruit
/// jamais un `IconData` à partir d'un simple entier stocké en base : le tree
/// shaker de Flutter (`--tree-shake-icons`, actif par défaut en release)
/// ne garde que les glyphes référencés statiquement via `Icons.xxx`. Cette
/// liste est donc l'unique source des icônes choisissables ; le reste de
/// l'app ne fait que piocher dedans par code point.
///
/// On peut ajouter des icônes (de préférence à la fin d'un groupe), mais ne
/// jamais en retirer : une icône déjà enregistrée dans une routine
/// retomberait sur [kDefaultStepIcon].
const List<IconData> kRoutineIconChoices = [
  // Lever, coucher, moments de la journée
  Icons.wb_sunny_outlined,
  Icons.wb_twilight_outlined,
  Icons.nightlight_outlined,
  Icons.bedtime_outlined,
  Icons.bed_outlined,
  Icons.alarm_outlined,
  Icons.timer_outlined,
  Icons.calendar_today_outlined,

  // Hygiène et soin de soi
  Icons.shower_outlined,
  Icons.bathtub_outlined,
  Icons.brush_outlined,
  Icons.wash_outlined,
  Icons.soap_outlined,
  Icons.face_outlined,
  Icons.checkroom_outlined,
  Icons.medication_outlined,
  Icons.local_pharmacy_outlined,
  Icons.monitor_heart_outlined,
  Icons.spa_outlined,
  Icons.self_improvement_outlined,
  Icons.air_outlined,
  Icons.mood_outlined,
  Icons.favorite_border,

  // Boire et manger
  Icons.local_drink_outlined,
  Icons.water_drop_outlined,
  Icons.free_breakfast_outlined,
  Icons.coffee_outlined,
  Icons.emoji_food_beverage_outlined,
  Icons.restaurant_outlined,
  Icons.lunch_dining_outlined,
  Icons.dinner_dining_outlined,
  Icons.kitchen_outlined,
  Icons.cookie_outlined,
  Icons.egg_outlined,

  // Maison et rangement
  Icons.home_outlined,
  Icons.cleaning_services_outlined,
  Icons.local_laundry_service_outlined,
  Icons.delete_outline,
  Icons.recycling_outlined,
  Icons.countertops_outlined,
  Icons.inventory_2_outlined,
  Icons.weekend_outlined,
  Icons.chair_outlined,
  Icons.window_outlined,
  Icons.lightbulb_outline,
  Icons.yard_outlined,
  Icons.eco_outlined,
  Icons.pets_outlined,
  Icons.child_care_outlined,

  // Sortir, affaires à prendre
  Icons.key_outlined,
  Icons.smartphone_outlined,
  Icons.account_balance_wallet_outlined,
  Icons.backpack_outlined,
  Icons.shopping_bag_outlined,
  Icons.shopping_cart_outlined,
  Icons.roller_skating_outlined,
  Icons.umbrella_outlined,
  Icons.sensor_door_outlined,
  Icons.lock_outline,
  Icons.directions_walk_outlined,
  Icons.directions_run_outlined,
  Icons.directions_bike_outlined,
  Icons.directions_bus_outlined,
  Icons.directions_car_outlined,
  Icons.park_outlined,

  // Travail, études, concentration
  Icons.work_outline,
  Icons.laptop_outlined,
  Icons.school_outlined,
  Icons.menu_book_outlined,
  Icons.edit_outlined,
  Icons.list_alt_outlined,
  Icons.mail_outline,
  Icons.phone_outlined,
  Icons.do_not_disturb_on_outlined,
  Icons.power_settings_new_outlined,

  // Bouger, se détendre
  Icons.fitness_center_outlined,
  Icons.hiking_outlined,
  Icons.pool_outlined,
  Icons.music_note_outlined,
  Icons.headphones_outlined,
  Icons.tv_outlined,
  Icons.sports_esports_outlined,
  Icons.palette_outlined,
  Icons.star_outline,
  Icons.check_circle_outline,
];

const IconData kDefaultStepIcon = Icons.check_circle_outline;

/// Icône d'une routine qui n'en a pas choisi (dont toutes celles créées
/// avant que les routines aient une icône).
const IconData kDefaultRoutineIcon = Icons.list_alt_outlined;

IconData iconForCodePoint(int? codePoint, {IconData fallback = kDefaultStepIcon}) {
  if (codePoint == null) return fallback;
  for (final icon in kRoutineIconChoices) {
    if (icon.codePoint == codePoint) return icon;
  }
  return fallback;
}

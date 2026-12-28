/// Rappel hebdomadaire optionnel d'une routine : une heure, et les jours de
/// la semaine concernés. Purement local (notification programmée sur
/// l'appareil) — rien n'est envoyé à un serveur.
///
/// Les jours utilisent la convention de `DateTime` : 1 = lundi … 7 = dimanche.
class RoutineReminder {
  RoutineReminder({required this.minutesOfDay, required Set<int> weekdays})
      : assert(minutesOfDay >= 0 && minutesOfDay < 24 * 60),
        weekdays = Set.unmodifiable(
          weekdays.where((d) => d >= DateTime.monday && d <= DateTime.sunday),
        );

  /// Tous les jours à [hour]h[minute].
  factory RoutineReminder.everyDay({required int hour, int minute = 0}) {
    return RoutineReminder(
      minutesOfDay: hour * 60 + minute,
      weekdays: allWeekdays,
    );
  }

  static const Set<int> allWeekdays = {1, 2, 3, 4, 5, 6, 7};

  /// Minutes écoulées depuis minuit (0 … 1439), en heure locale.
  final int minutesOfDay;
  final Set<int> weekdays;

  int get hour => minutesOfDay ~/ 60;
  int get minute => minutesOfDay % 60;
  bool get isEveryDay => weekdays.length == 7;

  /// Les jours sous forme de masque de bits (bit 0 = lundi), pour la base.
  int get weekdaysMask {
    var mask = 0;
    for (final day in weekdays) {
      mask |= 1 << (day - 1);
    }
    return mask;
  }

  static Set<int> weekdaysFromMask(int mask) {
    return {
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        if (mask & (1 << (day - 1)) != 0) day,
    };
  }

  /// Reconstruit un rappel depuis les colonnes `minutes` et `days` de sa table.
  /// Renvoie `null` quand il n'y a pas d'heure ou aucun jour : un rappel
  /// sans jour ne sonnerait jamais, autant le traiter comme absent.
  static RoutineReminder? fromColumns(int? minutes, int? daysMask) {
    if (minutes == null || minutes < 0 || minutes >= 24 * 60) return null;
    final days = weekdaysFromMask(daysMask ?? 0);
    if (days.isEmpty) return null;
    return RoutineReminder(minutesOfDay: minutes, weekdays: days);
  }

  RoutineReminder copyWith({int? minutesOfDay, Set<int>? weekdays}) {
    return RoutineReminder(
      minutesOfDay: minutesOfDay ?? this.minutesOfDay,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RoutineReminder &&
      other.minutesOfDay == minutesOfDay &&
      other.weekdaysMask == weekdaysMask;

  @override
  int get hashCode => Object.hash(minutesOfDay, weekdaysMask);

  @override
  String toString() => 'RoutineReminder($hour:$minute, jours: $weekdays)';
}

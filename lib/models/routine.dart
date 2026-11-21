import 'reminder.dart';
import 'routine_step.dart';

class Routine {
  final int? id;
  final String name;

  /// Une des routines pré-remplies à l'installation. Ce n'est qu'une
  /// information d'origine : une routine de démo se supprime, se modifie
  /// et se lance exactement comme n'importe quelle autre.
  final bool isDemo;

  /// Position dans la liste de l'accueil (ordre choisi par l'utilisateur).
  final int orderIndex;

  /// Icône de la routine sur l'accueil — voir `kRoutineIconChoices`.
  final int? iconCodePoint;

  /// Rappel hebdomadaire optionnel ; `null` = aucun rappel.
  final RoutineReminder? reminder;

  final List<RoutineStep> steps;

  const Routine({
    this.id,
    required this.name,
    this.isDemo = false,
    this.orderIndex = 0,
    this.iconCodePoint,
    this.reminder,
    this.steps = const [],
  });

  /// Somme des minuteurs des étapes qui en ont un. Ce n'est la "durée de la
  /// routine" que si toutes ses étapes en ont un ([timedStepCount] égal au
  /// nombre d'étapes) : les étapes sans limite prennent le temps qu'elles
  /// prennent.
  int get totalTimedSeconds {
    var total = 0;
    for (final step in steps) {
      if (step.hasTimer) total += step.durationSeconds!;
    }
    return total;
  }

  /// Nombre d'étapes qui ont un minuteur.
  int get timedStepCount => steps.where((s) => s.hasTimer).length;

  Routine copyWith({
    int? id,
    String? name,
    bool? isDemo,
    int? orderIndex,
    int? iconCodePoint,
    bool clearIcon = false,
    RoutineReminder? reminder,
    bool clearReminder = false,
    List<RoutineStep>? steps,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      isDemo: isDemo ?? this.isDemo,
      orderIndex: orderIndex ?? this.orderIndex,
      iconCodePoint: clearIcon ? null : (iconCodePoint ?? this.iconCodePoint),
      reminder: clearReminder ? null : (reminder ?? this.reminder),
      steps: steps ?? this.steps,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'is_demo': isDemo ? 1 : 0,
      'order_index': orderIndex,
      'icon_code_point': iconCodePoint,
      'reminder_minutes': reminder?.minutesOfDay,
      'reminder_days': reminder?.weekdaysMask ?? 0,
    };
  }

  factory Routine.fromMap(Map<String, Object?> map, {List<RoutineStep>? steps}) {
    return Routine(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDemo: (map['is_demo'] as int? ?? 0) == 1,
      orderIndex: map['order_index'] as int? ?? 0,
      iconCodePoint: map['icon_code_point'] as int?,
      reminder: RoutineReminder.fromColumns(
        map['reminder_minutes'] as int?,
        map['reminder_days'] as int?,
      ),
      steps: steps ?? const [],
    );
  }
}

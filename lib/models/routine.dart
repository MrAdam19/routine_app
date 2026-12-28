import 'reminder.dart';
import 'routine_step.dart';

/// Au-delà, ce ne serait plus un rappel mais du bruit.
const int kMaxRemindersPerRoutine = 5;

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

  /// Rappels hebdomadaires, dans l'ordre où la personne les a ajoutés ;
  /// vide = aucun rappel.
  final List<RoutineReminder> reminders;

  final List<RoutineStep> steps;

  const Routine({
    this.id,
    required this.name,
    this.isDemo = false,
    this.orderIndex = 0,
    this.iconCodePoint,
    this.reminders = const [],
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

  /// Les étapes marquées "essentielles", dans l'ordre.
  List<RoutineStep> get essentialSteps =>
      [for (final step in steps) if (step.isEssential) step];

  /// Une version courte n'existe que si elle est réellement plus courte :
  /// aucune étape essentielle, ou toutes, et il n'y a rien à proposer.
  bool get hasShortVersion {
    final essential = steps.where((s) => s.isEssential).length;
    return essential > 0 && essential < steps.length;
  }

  Routine copyWith({
    int? id,
    String? name,
    bool? isDemo,
    int? orderIndex,
    int? iconCodePoint,
    bool clearIcon = false,
    List<RoutineReminder>? reminders,
    List<RoutineStep>? steps,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      isDemo: isDemo ?? this.isDemo,
      orderIndex: orderIndex ?? this.orderIndex,
      iconCodePoint: clearIcon ? null : (iconCodePoint ?? this.iconCodePoint),
      reminders: reminders ?? this.reminders,
      steps: steps ?? this.steps,
    );
  }

  /// Colonnes de la table `routines` seulement : les étapes et les rappels
  /// ont chacun leur table.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'is_demo': isDemo ? 1 : 0,
      'order_index': orderIndex,
      'icon_code_point': iconCodePoint,
    };
  }

  factory Routine.fromMap(
    Map<String, Object?> map, {
    List<RoutineStep>? steps,
    List<RoutineReminder>? reminders,
  }) {
    return Routine(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDemo: (map['is_demo'] as int? ?? 0) == 1,
      orderIndex: map['order_index'] as int? ?? 0,
      iconCodePoint: map['icon_code_point'] as int?,
      reminders: reminders ?? const [],
      steps: steps ?? const [],
    );
  }
}

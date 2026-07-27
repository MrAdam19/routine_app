import 'routine_step.dart';

class Routine {
  final int? id;
  final String name;

  /// Une des 3 routines pré-remplies à l'installation. Ce n'est qu'une
  /// information d'origine : une routine de démo se supprime, se modifie
  /// et se lance exactement comme n'importe quelle autre.
  final bool isDemo;

  final List<RoutineStep> steps;

  const Routine({
    this.id,
    required this.name,
    this.isDemo = false,
    this.steps = const [],
  });

  Routine copyWith({
    int? id,
    String? name,
    bool? isDemo,
    List<RoutineStep>? steps,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      isDemo: isDemo ?? this.isDemo,
      steps: steps ?? this.steps,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'is_demo': isDemo ? 1 : 0,
    };
  }

  factory Routine.fromMap(Map<String, Object?> map, {List<RoutineStep>? steps}) {
    return Routine(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDemo: (map['is_demo'] as int) == 1,
      steps: steps ?? const [],
    );
  }
}

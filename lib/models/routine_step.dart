/// Une étape d'une routine.
///
/// `durationSeconds == null` signifie "pas de limite" : l'étape reste
/// affichée jusqu'à ce que l'utilisateur appuie sur "Étape suivante",
/// sans barre de progression ni pression de temps.
class RoutineStep {
  final int? id;
  final int routineId;
  final String label;
  final int? iconCodePoint;
  final int? durationSeconds;
  final int orderIndex;

  /// Fait partie de la version courte de la routine, celle des jours
  /// difficiles — voir [Routine.hasShortVersion].
  final bool isEssential;

  /// Nom de la photo affichée à la place de l'icône (voir `PhotoStore`).
  /// L'icône reste enregistrée : elle reprend sa place si la photo est
  /// retirée ou introuvable.
  final String? photoName;

  const RoutineStep({
    this.id,
    required this.routineId,
    required this.label,
    this.iconCodePoint,
    this.durationSeconds,
    required this.orderIndex,
    this.isEssential = false,
    this.photoName,
  });

  bool get hasTimer => durationSeconds != null && durationSeconds! > 0;

  RoutineStep copyWith({
    int? id,
    int? routineId,
    String? label,
    int? iconCodePoint,
    bool clearIcon = false,
    int? durationSeconds,
    bool clearDuration = false,
    int? orderIndex,
    bool? isEssential,
    String? photoName,
    bool clearPhoto = false,
  }) {
    return RoutineStep(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      label: label ?? this.label,
      iconCodePoint: clearIcon ? null : (iconCodePoint ?? this.iconCodePoint),
      durationSeconds:
          clearDuration ? null : (durationSeconds ?? this.durationSeconds),
      orderIndex: orderIndex ?? this.orderIndex,
      isEssential: isEssential ?? this.isEssential,
      photoName: clearPhoto ? null : (photoName ?? this.photoName),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_id': routineId,
      'label': label,
      'icon_code_point': iconCodePoint,
      'duration_seconds': durationSeconds,
      'order_index': orderIndex,
      'is_essential': isEssential ? 1 : 0,
      'photo_name': photoName,
    };
  }

  factory RoutineStep.fromMap(Map<String, Object?> map) {
    return RoutineStep(
      id: map['id'] as int?,
      routineId: map['routine_id'] as int,
      label: map['label'] as String,
      iconCodePoint: map['icon_code_point'] as int?,
      durationSeconds: map['duration_seconds'] as int?,
      orderIndex: map['order_index'] as int,
      isEssential: (map['is_essential'] as int? ?? 0) == 1,
      photoName: map['photo_name'] as String?,
    );
  }
}

/// Trace neutre d'un passage dans une routine : juste un fait, jamais un
/// jugement. Aucune couleur d'alerte ni icône de croix n'est associée au
/// statut "interrompue" — voir history_screen.dart.
enum RunStatus { completed, interrupted }

class RoutineRun {
  final int? id;
  final int routineId;
  final String routineName;
  final DateTime startedAt;
  final DateTime endedAt;
  final RunStatus status;

  const RoutineRun({
    this.id,
    required this.routineId,
    required this.routineName,
    required this.startedAt,
    required this.endedAt,
    required this.status,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_id': routineId,
      'routine_name': routineName,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory RoutineRun.fromMap(Map<String, Object?> map) {
    return RoutineRun(
      id: map['id'] as int?,
      routineId: map['routine_id'] as int,
      routineName: map['routine_name'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: DateTime.parse(map['ended_at'] as String),
      status: RunStatus.values.byName(map['status'] as String),
    );
  }
}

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

  /// Temps réellement passé dans la routine, pauses exclues. `null` pour
  /// les passages enregistrés avant que cette mesure n'existe : on ne la
  /// déduit pas de `endedAt - startedAt`, qui inclurait une éventuelle
  /// pause de plusieurs heures (ou jours) entre deux reprises.
  final int? activeSeconds;

  const RoutineRun({
    this.id,
    required this.routineId,
    required this.routineName,
    required this.startedAt,
    required this.endedAt,
    required this.status,
    this.activeSeconds,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_id': routineId,
      'routine_name': routineName,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt.toIso8601String(),
      'status': status.name,
      'active_seconds': activeSeconds,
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
      activeSeconds: map['active_seconds'] as int?,
    );
  }
}

/// Quelques totaux pour l'en-tête de l'historique. Uniquement des cumuls
/// qui ne font que grandir : pas de moyenne, pas de série, pas de
/// comparaison avec une période précédente — rien qui puisse "baisser".
class HistoryStats {
  const HistoryStats({
    required this.completedTotal,
    required this.completedLast7Days,
    required this.activeSecondsTotal,
  });

  static const empty = HistoryStats(
    completedTotal: 0,
    completedLast7Days: 0,
    activeSecondsTotal: 0,
  );

  final int completedTotal;
  final int completedLast7Days;
  final int activeSecondsTotal;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:routine_app/models/routine_run.dart';

void main() {
  group('RoutineRun', () {
    test('toMap/fromMap fait un aller-retour fidèle pour un run complété', () {
      final startedAt = DateTime(2026, 7, 27, 8, 0);
      final endedAt = DateTime(2026, 7, 27, 8, 5);
      final run = RoutineRun(
        id: 1,
        routineId: 2,
        routineName: 'Routine du matin',
        startedAt: startedAt,
        endedAt: endedAt,
        status: RunStatus.completed,
      );

      final restored = RoutineRun.fromMap(run.toMap());

      expect(restored.id, run.id);
      expect(restored.routineId, run.routineId);
      expect(restored.routineName, run.routineName);
      expect(restored.startedAt, startedAt);
      expect(restored.endedAt, endedAt);
      expect(restored.status, RunStatus.completed);
    });

    test('le statut "interrompue" survit à l\'aller-retour', () {
      final run = RoutineRun(
        routineId: 1,
        routineName: 'Routine du soir',
        startedAt: DateTime(2026, 1, 1),
        endedAt: DateTime(2026, 1, 1, 0, 2),
        status: RunStatus.interrupted,
      );
      final restored = RoutineRun.fromMap(run.toMap());
      expect(restored.status, RunStatus.interrupted);
    });
  });
}

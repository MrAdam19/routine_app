import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:routine_app/data/active_run_store.dart';

void main() {
  group('ActiveRunState', () {
    test('toJson/fromJson fait un aller-retour fidèle avec un minuteur', () {
      final startedAt = DateTime(2026, 7, 27, 7, 30);
      final state = ActiveRunState(
        routineId: 4,
        routineName: 'Routine du matin',
        stepIndex: 2,
        remainingSeconds: 45,
        startedAt: startedAt,
      );

      final restored = ActiveRunState.fromJson(state.toJson());

      expect(restored.routineId, state.routineId);
      expect(restored.routineName, state.routineName);
      expect(restored.stepIndex, state.stepIndex);
      expect(restored.remainingSeconds, state.remainingSeconds);
      expect(restored.startedAt, startedAt);
    });

    test('remainingSeconds nul (étape sans limite) survit à l\'aller-retour', () {
      final state = ActiveRunState(
        routineId: 1,
        routineName: 'Sortie de la maison',
        stepIndex: 0,
        startedAt: DateTime(2026, 1, 1),
      );
      final restored = ActiveRunState.fromJson(state.toJson());
      expect(restored.remainingSeconds, isNull);
    });

    test('toJson produit une valeur sérialisable en JSON standard', () {
      final state = ActiveRunState(
        routineId: 1,
        routineName: 'Routine du soir',
        stepIndex: 1,
        startedAt: DateTime(2026, 1, 1),
      );
      expect(() => jsonEncode(state.toJson()), returnsNormally);
    });
  });
}

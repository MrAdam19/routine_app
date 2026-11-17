import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:routine_app/data/active_run_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    test('elapsedSeconds survit à l\'aller-retour', () {
      final state = ActiveRunState(
        routineId: 4,
        routineName: 'Routine du matin',
        stepIndex: 1,
        startedAt: DateTime(2026, 7, 27, 7, 30),
        elapsedSeconds: 185,
      );

      final restored = ActiveRunState.fromJson(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, Object?>,
      );

      expect(restored.elapsedSeconds, 185);
    });

    test('un état enregistré par une ancienne version (sans elapsedSeconds) se lit',
        () {
      final restored = ActiveRunState.fromJson({
        'routineId': 4,
        'routineName': 'Routine du matin',
        'stepIndex': 2,
        'remainingSeconds': null,
        'startedAt': '2026-07-27T07:30:00.000',
      });

      expect(restored.stepIndex, 2);
      expect(restored.elapsedSeconds, 0);
    });
  });

  group('ActiveRunStore', () {
    test('save puis load renvoie le même état, clear l\'efface', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ActiveRunStore();

      expect(await store.load(), isNull);

      await store.save(ActiveRunState(
        routineId: 2,
        routineName: 'Soir',
        stepIndex: 3,
        remainingSeconds: 42,
        startedAt: DateTime(2026, 7, 27, 21),
        elapsedSeconds: 60,
      ));
      final loaded = await store.load();
      expect(loaded!.routineId, 2);
      expect(loaded.stepIndex, 3);
      expect(loaded.remainingSeconds, 42);

      await store.clear();
      expect(await store.load(), isNull);
    });

    test('un état illisible est ignoré puis effacé, sans lever d\'erreur',
        () async {
      SharedPreferences.setMockInitialValues({
        'active_run_state': '{"routineId": "pas un entier"',
      });
      final store = ActiveRunStore();

      expect(await store.load(), isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('active_run_state'), isFalse);
    });
  });
}

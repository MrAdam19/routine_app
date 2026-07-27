import 'package:flutter_test/flutter_test.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_step.dart';

void main() {
  group('Routine', () {
    test('toMap/fromMap fait un aller-retour fidèle (hors étapes)', () {
      const routine = Routine(id: 3, name: 'Routine du matin', isDemo: true);
      final restored = Routine.fromMap(routine.toMap());

      expect(restored.id, routine.id);
      expect(restored.name, routine.name);
      expect(restored.isDemo, routine.isDemo);
      expect(restored.steps, isEmpty);
    });

    test('fromMap accepte des étapes fournies séparément', () {
      const routine = Routine(id: 1, name: 'Sortie');
      final steps = [
        const RoutineStep(routineId: 1, label: 'Clés', orderIndex: 0),
      ];
      final restored = Routine.fromMap(routine.toMap(), steps: steps);
      expect(restored.steps, steps);
    });

    test('copyWith remplace uniquement les champs fournis', () {
      const routine = Routine(id: 1, name: 'Routine du soir', isDemo: true);
      final updated = routine.copyWith(name: 'Routine du soir modifiée');

      expect(updated.id, routine.id);
      expect(updated.isDemo, routine.isDemo);
      expect(updated.name, 'Routine du soir modifiée');
    });

    test('isDemo est faux par défaut pour une routine créée par l\'utilisateur', () {
      const routine = Routine(name: 'Ma routine perso');
      expect(routine.isDemo, isFalse);
      expect(routine.steps, isEmpty);
    });
  });
}

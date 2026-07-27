import 'package:flutter_test/flutter_test.dart';
import 'package:routine_app/models/routine_step.dart';

void main() {
  group('RoutineStep', () {
    test('hasTimer est faux sans durée', () {
      const step = RoutineStep(routineId: 1, label: 'Se lever', orderIndex: 0);
      expect(step.hasTimer, isFalse);
    });

    test('hasTimer est faux pour une durée de 0', () {
      const step = RoutineStep(
        routineId: 1,
        label: 'Se lever',
        orderIndex: 0,
        durationSeconds: 0,
      );
      expect(step.hasTimer, isFalse);
    });

    test('hasTimer est vrai pour une durée positive', () {
      const step = RoutineStep(
        routineId: 1,
        label: 'Boire un verre d\'eau',
        orderIndex: 1,
        durationSeconds: 60,
      );
      expect(step.hasTimer, isTrue);
    });

    test('toMap/fromMap fait un aller-retour fidèle', () {
      const step = RoutineStep(
        id: 5,
        routineId: 2,
        label: 'Se brosser les dents',
        iconCodePoint: 0xe3af,
        durationSeconds: 120,
        orderIndex: 3,
      );
      final restored = RoutineStep.fromMap(step.toMap());

      expect(restored.id, step.id);
      expect(restored.routineId, step.routineId);
      expect(restored.label, step.label);
      expect(restored.iconCodePoint, step.iconCodePoint);
      expect(restored.durationSeconds, step.durationSeconds);
      expect(restored.orderIndex, step.orderIndex);
    });

    test('copyWith(clearDuration: true) retire la limite malgré une valeur passée', () {
      const step = RoutineStep(
        routineId: 1,
        label: 'Lecture calme',
        orderIndex: 0,
        durationSeconds: 600,
      );
      final updated = step.copyWith(clearDuration: true, durationSeconds: 30);
      expect(updated.durationSeconds, isNull);
      expect(updated.hasTimer, isFalse);
    });

    test('copyWith(clearIcon: true) retire l\'icône malgré une valeur passée', () {
      const step = RoutineStep(
        routineId: 1,
        label: 'Clés',
        orderIndex: 0,
        iconCodePoint: 42,
      );
      final updated = step.copyWith(clearIcon: true, iconCodePoint: 99);
      expect(updated.iconCodePoint, isNull);
    });

    test('copyWith sans argument conserve toutes les valeurs', () {
      const step = RoutineStep(
        id: 1,
        routineId: 1,
        label: 'Chaussures',
        iconCodePoint: 7,
        durationSeconds: 15,
        orderIndex: 4,
      );
      final same = step.copyWith();
      expect(same.id, step.id);
      expect(same.routineId, step.routineId);
      expect(same.label, step.label);
      expect(same.iconCodePoint, step.iconCodePoint);
      expect(same.durationSeconds, step.durationSeconds);
      expect(same.orderIndex, step.orderIndex);
    });
  });
}

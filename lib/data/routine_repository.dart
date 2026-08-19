import 'package:sqflite/sqflite.dart';

import '../models/badge.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../models/routine_step.dart';
import 'database_helper.dart';

class RoutineRepository {
  RoutineRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<List<Routine>> getAllRoutines() async {
    final db = await _helper.database;
    final routineMaps = await db.query('routines', orderBy: 'id ASC');

    final routines = <Routine>[];
    for (final routineMap in routineMaps) {
      final steps = await _stepsForRoutine(db, routineMap['id'] as int);
      routines.add(Routine.fromMap(routineMap, steps: steps));
    }
    return routines;
  }

  Future<Routine?> getRoutine(int id) async {
    final db = await _helper.database;
    final maps = await db.query('routines', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    final steps = await _stepsForRoutine(db, id);
    return Routine.fromMap(maps.first, steps: steps);
  }

  Future<int> countRoutines() async {
    final db = await _helper.database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM routines');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<RoutineStep>> _stepsForRoutine(Database db, int routineId) async {
    final stepMaps = await db.query(
      'routine_steps',
      where: 'routine_id = ?',
      whereArgs: [routineId],
      orderBy: 'order_index ASC',
    );
    return stepMaps.map(RoutineStep.fromMap).toList();
  }

  /// Insère une routine avec ses étapes (transaction unique).
  Future<int> createRoutine(Routine routine) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      final routineId = await txn.insert('routines', routine.toMap()..remove('id'));
      for (final step in routine.steps) {
        await txn.insert(
          'routine_steps',
          step.copyWith(routineId: routineId).toMap()..remove('id'),
        );
      }
      return routineId;
    });
  }

  /// Remplace le nom et l'intégralité des étapes d'une routine existante.
  Future<void> updateRoutine(Routine routine) async {
    final db = await _helper.database;
    final routineId = routine.id;
    if (routineId == null) {
      throw ArgumentError('updateRoutine requiert une routine avec id');
    }
    await db.transaction((txn) async {
      await txn.update(
        'routines',
        routine.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [routineId],
      );
      await txn.delete('routine_steps', where: 'routine_id = ?', whereArgs: [routineId]);
      for (final step in routine.steps) {
        await txn.insert(
          'routine_steps',
          step.copyWith(routineId: routineId).toMap()..remove('id'),
        );
      }
    });
  }

  Future<void> deleteRoutine(int routineId) async {
    final db = await _helper.database;
    await db.delete('routines', where: 'id = ?', whereArgs: [routineId]);
  }

  Future<int> insertRun(RoutineRun run) async {
    final db = await _helper.database;
    return db.insert('routine_runs', run.toMap()..remove('id'));
  }

  Future<List<RoutineRun>> getHistory({int limit = 100}) async {
    final db = await _helper.database;
    final maps = await db.query(
      'routine_runs',
      orderBy: 'ended_at DESC',
      limit: limit,
    );
    return maps.map(RoutineRun.fromMap).toList();
  }

  Future<int> countCompletedRuns() async {
    final db = await _helper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM routine_runs WHERE status = ?',
      [RunStatus.completed.name],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Set<String>> getUnlockedBadgeKeys() async {
    final db = await _helper.database;
    final maps = await db.query('unlocked_badges', columns: ['badge_key']);
    return maps.map((m) => m['badge_key'] as String).toSet();
  }

  /// Clé de badge -> date de déblocage, pour l'écran Badges.
  Future<Map<String, DateTime>> getUnlockedBadges() async {
    final db = await _helper.database;
    final maps = await db.query('unlocked_badges');
    return {
      for (final m in maps)
        m['badge_key'] as String: DateTime.parse(m['unlocked_at'] as String),
    };
  }

  /// Insère un passage et, s'il s'agit d'une routine complétée qui fait
  /// franchir exactement le seuil d'un badge du catalogue, débloque ce badge
  /// et le retourne — sinon `null`. Les passages interrompus n'affectent
  /// jamais la progression des badges.
  Future<RoutineBadge?> insertRunAndCheckBadge(RoutineRun run) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      await txn.insert('routine_runs', run.toMap()..remove('id'));

      if (run.status != RunStatus.completed) return null;

      final countResult = await txn.rawQuery(
        'SELECT COUNT(*) AS c FROM routine_runs WHERE status = ?',
        [RunStatus.completed.name],
      );
      final completedCount = Sqflite.firstIntValue(countResult) ?? 0;

      final unlockedMaps =
          await txn.query('unlocked_badges', columns: ['badge_key']);
      final unlockedKeys =
          unlockedMaps.map((m) => m['badge_key'] as String).toSet();

      for (final badge in kBadgeCatalog) {
        if (badge.threshold == completedCount &&
            !unlockedKeys.contains(badge.key)) {
          await txn.insert('unlocked_badges', {
            'badge_key': badge.key,
            'unlocked_at': DateTime.now().toIso8601String(),
          });
          return badge;
        }
      }
      return null;
    });
  }
}

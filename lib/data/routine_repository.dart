import 'package:sqflite/sqflite.dart';

import '../models/badge.dart';
import '../models/reminder.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../models/routine_step.dart';
import 'database_helper.dart';

class RoutineRepository {
  RoutineRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  /// Toutes les routines dans l'ordre choisi par l'utilisateur, avec leurs
  /// étapes et leurs rappels. Trois requêtes en tout, quel que soit le
  /// nombre de routines.
  Future<List<Routine>> getAllRoutines() async {
    final db = await _helper.database;
    final routineMaps =
        await db.query('routines', orderBy: 'order_index ASC, id ASC');
    final stepMaps = await db.query(
      'routine_steps',
      orderBy: 'routine_id ASC, order_index ASC',
    );

    final stepsByRoutine = <int, List<RoutineStep>>{};
    for (final stepMap in stepMaps) {
      final step = RoutineStep.fromMap(stepMap);
      stepsByRoutine.putIfAbsent(step.routineId, () => []).add(step);
    }

    final remindersByRoutine = <int, List<RoutineReminder>>{};
    for (final map in await db.query(
      'routine_reminders',
      orderBy: 'routine_id ASC, order_index ASC, id ASC',
    )) {
      final reminder = _reminderFromMap(map);
      if (reminder == null) continue;
      remindersByRoutine
          .putIfAbsent(map['routine_id'] as int, () => [])
          .add(reminder);
    }

    return [
      for (final routineMap in routineMaps)
        Routine.fromMap(
          routineMap,
          steps: stepsByRoutine[routineMap['id'] as int] ?? const [],
          reminders: remindersByRoutine[routineMap['id'] as int] ?? const [],
        ),
    ];
  }

  Future<Routine?> getRoutine(int id) async {
    final db = await _helper.database;
    final maps = await db.query('routines', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    final steps = await _stepsForRoutine(db, id);
    final reminderMaps = await db.query(
      'routine_reminders',
      where: 'routine_id = ?',
      whereArgs: [id],
      orderBy: 'order_index ASC, id ASC',
    );
    return Routine.fromMap(
      maps.first,
      steps: steps,
      reminders: [
        for (final map in reminderMaps)
          if (_reminderFromMap(map) case final reminder?) reminder,
      ],
    );
  }

  static RoutineReminder? _reminderFromMap(Map<String, Object?> map) =>
      RoutineReminder.fromColumns(map['minutes'] as int?, map['days'] as int?);

  Future<int> countRoutines() async {
    final db = await _helper.database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM routines');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<RoutineStep>> _stepsForRoutine(
    DatabaseExecutor db,
    int routineId,
  ) async {
    final stepMaps = await db.query(
      'routine_steps',
      where: 'routine_id = ?',
      whereArgs: [routineId],
      orderBy: 'order_index ASC',
    );
    return stepMaps.map(RoutineStep.fromMap).toList();
  }

  /// Insère une routine avec ses étapes et ses rappels (transaction
  /// unique). La nouvelle
  /// routine se place toujours en fin de liste, quel que soit son
  /// `orderIndex` d'entrée.
  Future<int> createRoutine(Routine routine) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      final maxResult = await txn.rawQuery(
        'SELECT COALESCE(MAX(order_index), -1) + 1 AS next FROM routines',
      );
      final nextOrder = Sqflite.firstIntValue(maxResult) ?? 0;

      final routineId = await txn.insert(
        'routines',
        routine.copyWith(orderIndex: nextOrder).toMap()..remove('id'),
      );
      await _insertSteps(txn, routineId, routine.steps);
      await _insertReminders(txn, routineId, routine.reminders);
      return routineId;
    });
  }

  /// Remplace le nom, l'icône, les rappels et l'intégralité des étapes d'une
  /// routine existante. Sa position dans la liste n'est pas touchée — voir
  /// [reorderRoutines].
  Future<void> updateRoutine(Routine routine) async {
    final db = await _helper.database;
    final routineId = routine.id;
    if (routineId == null) {
      throw ArgumentError('updateRoutine requiert une routine avec id');
    }
    await db.transaction((txn) async {
      await txn.update(
        'routines',
        routine.toMap()
          ..remove('id')
          ..remove('order_index'),
        where: 'id = ?',
        whereArgs: [routineId],
      );
      await txn.delete(
        'routine_steps',
        where: 'routine_id = ?',
        whereArgs: [routineId],
      );
      await _insertSteps(txn, routineId, routine.steps);
      await txn.delete(
        'routine_reminders',
        where: 'routine_id = ?',
        whereArgs: [routineId],
      );
      await _insertReminders(txn, routineId, routine.reminders);
    });
  }

  Future<void> _insertReminders(
    Transaction txn,
    int routineId,
    List<RoutineReminder> reminders,
  ) async {
    var rank = 0;
    // Un rappel sans jour ne sonnerait jamais ; au-delà du maximum,
    // l'éditeur n'en propose pas.
    for (final reminder in reminders
        .where((r) => r.weekdays.isNotEmpty)
        .take(kMaxRemindersPerRoutine)) {
      await txn.insert('routine_reminders', {
        'routine_id': routineId,
        'minutes': reminder.minutesOfDay,
        'days': reminder.weekdaysMask,
        'order_index': rank++,
      });
    }
  }

  /// Insère les étapes dans l'ordre de leur `orderIndex` (à égalité : dans
  /// l'ordre de la liste), puis renumérote 0, 1, 2… — deux étapes ne peuvent
  /// ainsi jamais se retrouver avec le même rang en base, même si l'appelant
  /// a fourni des index incohérents ou à trous.
  Future<void> _insertSteps(
    Transaction txn,
    int routineId,
    List<RoutineStep> steps,
  ) async {
    final positions = List<int>.generate(steps.length, (i) => i)
      ..sort((a, b) {
        final byOrder = steps[a].orderIndex.compareTo(steps[b].orderIndex);
        return byOrder != 0 ? byOrder : a.compareTo(b);
      });
    for (var rank = 0; rank < positions.length; rank++) {
      final step = steps[positions[rank]];
      await txn.insert(
        'routine_steps',
        step.copyWith(routineId: routineId, orderIndex: rank).toMap()
          ..remove('id'),
      );
    }
  }

  Future<void> deleteRoutine(int routineId) async {
    final db = await _helper.database;
    await db.delete('routines', where: 'id = ?', whereArgs: [routineId]);
  }

  /// Enregistre l'ordre d'affichage : [routineIdsInOrder] liste les ids du
  /// premier au dernier.
  Future<void> reorderRoutines(List<int> routineIdsInOrder) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      for (var i = 0; i < routineIdsInOrder.length; i++) {
        await txn.update(
          'routines',
          {'order_index': i},
          where: 'id = ?',
          whereArgs: [routineIdsInOrder[i]],
        );
      }
    });
  }

  /// Copie une routine et ses étapes sous [newName], en fin de liste. Les
  /// rappels ne sont volontairement pas copiés : deux notifications
  /// identiques à la même heure n'aideraient personne.
  Future<int> duplicateRoutine(int routineId, {required String newName}) async {
    final source = await getRoutine(routineId);
    if (source == null) {
      throw ArgumentError('Routine introuvable : $routineId');
    }
    return createRoutine(
      Routine(
        name: newName,
        iconCodePoint: source.iconCodePoint,
        steps: source.steps,
      ),
    );
  }

  Future<int> insertRun(RoutineRun run) async {
    final db = await _helper.database;
    return db.insert('routine_runs', run.toMap()..remove('id'));
  }

  /// Passages du plus récent au plus ancien ; [limit] `null` = tous.
  Future<List<RoutineRun>> getHistory({int? limit = 200}) async {
    final db = await _helper.database;
    final maps = await db.query(
      'routine_runs',
      orderBy: 'ended_at DESC, id DESC',
      limit: limit,
    );
    return maps.map(RoutineRun.fromMap).toList();
  }

  /// Passages terminés depuis [since], pour choisir la routine à proposer
  /// sur l'accueil.
  Future<List<RoutineRun>> getRunsSince(DateTime since) async {
    final db = await _helper.database;
    final maps = await db.query(
      'routine_runs',
      where: 'ended_at >= ?',
      whereArgs: [since.toIso8601String()],
      orderBy: 'ended_at DESC, id DESC',
    );
    return maps.map(RoutineRun.fromMap).toList();
  }

  /// Remplace tout le contenu de la base par celui d'une sauvegarde, en une
  /// seule transaction : tout passe, ou rien ne change.
  ///
  /// Les `id` de [routines] ne servent qu'à y rattacher [runs] : la base
  /// attribue les siens. Un passage dont la routine n'existe pas (supprimée
  /// avant la sauvegarde) garde l'identifiant 0, qui n'est jamais attribué.
  Future<void> replaceAll({
    required List<Routine> routines,
    required List<RoutineRun> runs,
    required Map<String, DateTime> badges,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await txn.delete('routines');
      await txn.delete('routine_runs');
      await txn.delete('unlocked_badges');

      final newIds = <int, int>{};
      for (var i = 0; i < routines.length; i++) {
        final routine = routines[i];
        final newId = await txn.insert(
          'routines',
          routine.toMap()
            ..remove('id')
            ..['order_index'] = i,
        );
        if (routine.id != null) newIds[routine.id!] = newId;
        await _insertSteps(txn, newId, routine.steps);
        await _insertReminders(txn, newId, routine.reminders);
      }

      // Par lots : un historique de plusieurs années compte des milliers de
      // lignes.
      final batch = txn.batch();
      for (final run in runs) {
        batch.insert(
          'routine_runs',
          run.toMap()
            ..remove('id')
            ..['routine_id'] = newIds[run.routineId] ?? 0,
        );
      }
      for (final entry in badges.entries) {
        batch.insert('unlocked_badges', {
          'badge_key': entry.key,
          'unlocked_at': entry.value.toIso8601String(),
        });
      }
      await batch.commit(noResult: true);
    });
  }

  /// Noms de toutes les photos utilisées par une étape.
  Future<Set<String>> getUsedPhotoNames() async {
    final db = await _helper.database;
    final maps = await db.query(
      'routine_steps',
      distinct: true,
      columns: ['photo_name'],
      where: 'photo_name IS NOT NULL',
    );
    return {for (final map in maps) map['photo_name'] as String};
  }

  Future<int> countCompletedRuns() async {
    final db = await _helper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM routine_runs WHERE status = ?',
      [RunStatus.completed.name],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Totaux pour l'en-tête de l'historique. [now] est injecté pour que la
  /// fenêtre "7 derniers jours" soit testable.
  Future<HistoryStats> getStats({DateTime? now}) async {
    final db = await _helper.database;
    final reference = now ?? DateTime.now();
    final weekAgo = reference.subtract(const Duration(days: 7));

    // Les dates sont stockées en ISO 8601 local sans fuseau : l'ordre
    // lexicographique des chaînes est donc aussi l'ordre chronologique.
    final result = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN ended_at >= ? THEN 1 ELSE 0 END), 0) AS recent,
        COALESCE(SUM(active_seconds), 0) AS seconds
      FROM routine_runs
      WHERE status = ?
      ''',
      [weekAgo.toIso8601String(), RunStatus.completed.name],
    );
    final row = result.first;
    return HistoryStats(
      completedTotal: row['total'] as int? ?? 0,
      completedLast7Days: row['recent'] as int? ?? 0,
      activeSecondsTotal: row['seconds'] as int? ?? 0,
    );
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
            // L'instant où la routine a été terminée, pas celui de
            // l'écriture : les deux coïncident en pratique, mais seul le
            // premier a un sens pour l'utilisateur (et se teste).
            'unlocked_at': run.endedAt.toIso8601String(),
          });
          return badge;
        }
      }
      return null;
    });
  }
}

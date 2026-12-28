import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_templates.dart';
import 'package:routine_app/data/routine_repository.dart';
import 'package:routine_app/models/routine_run.dart';

// Schémas tels qu'ils existaient dans les versions publiées — figés ici :
// ces tests doivent continuer de partir d'eux même quand le schéma courant
// évolue encore.
const _routinesV1 = '''
  CREATE TABLE routines (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    is_demo INTEGER NOT NULL DEFAULT 0
  )
''';
const _stepsV1 = '''
  CREATE TABLE routine_steps (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    routine_id INTEGER NOT NULL,
    label TEXT NOT NULL,
    icon_code_point INTEGER,
    duration_seconds INTEGER,
    order_index INTEGER NOT NULL,
    FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
  )
''';
const _runsV1 = '''
  CREATE TABLE routine_runs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    routine_id INTEGER NOT NULL,
    routine_name TEXT NOT NULL,
    started_at TEXT NOT NULL,
    ended_at TEXT NOT NULL,
    status TEXT NOT NULL
  )
''';
const _badgesV2 = '''
  CREATE TABLE unlocked_badges (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    badge_key TEXT NOT NULL UNIQUE,
    unlocked_at TEXT NOT NULL
  )
''';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory dir;
  late String path;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('routine_app_migration_test');
    path = p.join(dir.path, 'test.db');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> createOldDatabase(int version) async {
    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) async {
          await db.execute(_routinesV1);
          await db.execute(_stepsV1);
          await db.execute(_runsV1);
          if (version >= 2) await db.execute(_badgesV2);
        },
      ),
    );
    // Deux routines dont les ids ne se suivent pas, pour vérifier que
    // l'ordre d'avant (par id) est conservé.
    await db.insert('routines', {'id': 3, 'name': 'Première', 'is_demo': 1});
    await db.insert('routines', {'id': 7, 'name': 'Seconde', 'is_demo': 0});
    await db.insert('routine_steps', {
      'routine_id': 3,
      'label': 'Étape existante',
      'duration_seconds': 60,
      'order_index': 0,
    });
    await db.insert('routine_runs', {
      'routine_id': 3,
      'routine_name': 'Première',
      'started_at': '2026-01-01T08:00:00.000',
      'ended_at': '2026-01-01T08:05:00.000',
      'status': 'completed',
    });
    if (version >= 2) {
      await db.insert('unlocked_badges', {
        'badge_key': 'routines_completed_1',
        'unlocked_at': '2026-01-01T08:05:00.000',
      });
    }
    await db.close();
  }

  test(
      'la migration v1 -> v4 ajoute unlocked_badges sans perdre les données existantes',
      () async {
    await createOldDatabase(1);

    // Rouvre le même fichier via le vrai DatabaseHelper : c'est son
    // onUpgrade qui doit tourner.
    final helper = DatabaseHelper.forTestingAtPath(path);
    addTearDown(helper.close);
    final db = await helper.database;

    final unlockedBadgesTable = await db.query(
      'sqlite_master',
      where: "type = 'table' AND name = 'unlocked_badges'",
    );
    expect(unlockedBadgesTable, isNotEmpty);

    final routines = await db.query('routines', orderBy: 'id');
    expect(routines, hasLength(2));
    expect(routines.first['name'], 'Première');
  });

  test(
      'la migration v2 -> v4 conserve routines, étapes, passages et badges, dans le même ordre',
      () async {
    await createOldDatabase(2);

    final helper = DatabaseHelper.forTestingAtPath(path);
    addTearDown(helper.close);
    final repository = RoutineRepository(helper: helper);

    final routines = await repository.getAllRoutines();
    expect(routines.map((r) => r.name), ['Première', 'Seconde']);
    expect(routines.first.isDemo, isTrue);
    expect(routines.first.steps.single.label, 'Étape existante');
    expect(routines.first.steps.single.durationSeconds, 60);
    // Les nouvelles colonnes prennent des valeurs neutres.
    expect(routines.first.iconCodePoint, isNull);
    expect(routines.first.reminders, isEmpty);
    expect(routines.first.steps.single.isEssential, isFalse);
    expect(routines.first.steps.single.photoName, isNull);

    final history = await repository.getHistory();
    expect(history.single.status, RunStatus.completed);
    expect(history.single.activeSeconds, isNull);

    expect(
      await repository.getUnlockedBadgeKeys(),
      {'routines_completed_1'},
    );
  });

  test('la migration v3 -> v4 garde le rappel de chaque routine', () async {
    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, _) async {
          // Schéma de la version 0.2.x publiée.
          await db.execute('''
            CREATE TABLE routines (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              is_demo INTEGER NOT NULL DEFAULT 0,
              order_index INTEGER NOT NULL DEFAULT 0,
              icon_code_point INTEGER,
              reminder_minutes INTEGER,
              reminder_days INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute(_stepsV1);
          await db.execute(_runsV1);
          await db.execute(
            'ALTER TABLE routine_runs ADD COLUMN active_seconds INTEGER',
          );
          await db.execute(_badgesV2);
        },
      ),
    );
    await db.insert('routines', {
      'name': 'En semaine',
      'order_index': 1,
      'reminder_minutes': 450,
      'reminder_days': 31, // bits 0 à 4 : lundi à vendredi
    });
    await db.insert('routines', {'name': 'Sans rappel', 'order_index': 0});
    await db.insert('routines', {
      'name': 'Heure sans jour',
      'order_index': 2,
      'reminder_minutes': 600,
    });
    await db.close();

    final helper = DatabaseHelper.forTestingAtPath(path);
    addTearDown(helper.close);
    final repository = RoutineRepository(helper: helper);
    final routines = await repository.getAllRoutines();

    expect(
      routines.map((r) => r.name),
      ['Sans rappel', 'En semaine', 'Heure sans jour'],
    );
    expect(routines[0].reminders, isEmpty);
    expect(routines[1].reminders.single.minutesOfDay, 450);
    expect(routines[1].reminders.single.weekdays, {1, 2, 3, 4, 5});
    expect(routines[2].reminders, isEmpty);

    // Et la routine migrée se modifie normalement.
    await repository.updateRoutine(routines[1].copyWith(reminders: const []));
    expect((await repository.getAllRoutines())[1].reminders, isEmpty);
  });

  test('après migration, on peut créer, réordonner et compléter normalement',
      () async {
    await createOldDatabase(2);

    final helper = DatabaseHelper.forTestingAtPath(path);
    addTearDown(helper.close);
    final repository = RoutineRepository(helper: helper);

    final existing = await repository.getAllRoutines();
    await repository.reorderRoutines([existing[1].id!, existing[0].id!]);
    expect(
      (await repository.getAllRoutines()).map((r) => r.name),
      ['Seconde', 'Première'],
    );

    await repository.insertRun(RoutineRun(
      routineId: 3,
      routineName: 'Première',
      startedAt: DateTime(2026, 2, 1, 8),
      endedAt: DateTime(2026, 2, 1, 8, 4),
      status: RunStatus.completed,
      activeSeconds: 240,
    ));
    final stats = await repository.getStats(now: DateTime(2026, 2, 2));
    expect(stats.completedTotal, 2);
    expect(stats.activeSecondsTotal, 240);
  });

  test('une base neuve et une base migrée ont les mêmes colonnes', () async {
    await createOldDatabase(1);
    final migrated = DatabaseHelper.forTestingAtPath(path);
    final fresh = DatabaseHelper.forTesting();
    addTearDown(migrated.close);
    addTearDown(fresh.close);

    Future<Map<String, Set<String>>> columns(DatabaseHelper helper) async {
      final db = await helper.database;
      final result = <String, Set<String>>{};
      for (final table in [
        'routines',
        'routine_steps',
        'routine_runs',
        'unlocked_badges',
        'routine_reminders',
      ]) {
        final info = await db.rawQuery('PRAGMA table_info($table)');
        result[table] = {for (final row in info) row['name'] as String};
      }
      return result;
    }

    expect(await columns(migrated), await columns(fresh));
  });

  test('la migration donne leur icône aux routines d\'exemple restées intactes',
      () async {
    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await db.execute(_routinesV1);
          await db.execute(_stepsV1);
          await db.execute(_runsV1);
          await db.execute(_badgesV2);
        },
      ),
    );
    await db.insert('routines', {'name': 'Routine du matin', 'is_demo': 1});
    await db.insert('routines', {'name': 'Mon matin à moi', 'is_demo': 1});
    await db.insert('routines', {'name': 'Sortie de la maison', 'is_demo': 0});
    await db.close();

    final helper = DatabaseHelper.forTestingAtPath(path);
    addTearDown(helper.close);
    final routines = await RoutineRepository(helper: helper).getAllRoutines();

    // Démo intacte : reçoit l'icône de son modèle.
    expect(routines[0].iconCodePoint, templateByKey('morning').icon.codePoint);
    // Démo renommée par l'utilisateur : on n'y touche pas.
    expect(routines[1].iconCodePoint, isNull);
    // Routine de l'utilisateur au même nom qu'une démo : on n'y touche pas.
    expect(routines[2].iconCodePoint, isNull);
  });
}

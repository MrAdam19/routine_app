import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
      'la migration v1 -> v2 ajoute unlocked_badges sans perdre les données existantes',
      () async {
    final dir = Directory.systemTemp.createTempSync('routine_app_migration_test');
    final path = p.join(dir.path, 'test.db');
    addTearDown(() => dir.deleteSync(recursive: true));

    // Recrée le schéma v1 tel qu'il existait avant l'ajout des badges (pas
    // de table unlocked_badges), avec une routine déjà présente.
    final v1Db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE routines (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              is_demo INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE routine_runs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              routine_id INTEGER NOT NULL,
              routine_name TEXT NOT NULL,
              started_at TEXT NOT NULL,
              ended_at TEXT NOT NULL,
              status TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await v1Db.insert('routines', {'name': 'Routine existante', 'is_demo': 0});
    await v1Db.close();

    // Rouvre le même fichier via le vrai DatabaseHelper (version 2) : c'est
    // son onUpgrade qui doit tourner.
    final helper = DatabaseHelper.forTestingAtPath(path);
    final db = await helper.database;

    final unlockedBadgesTable = await db.query(
      'sqlite_master',
      where: "type = 'table' AND name = 'unlocked_badges'",
    );
    expect(unlockedBadgesTable, isNotEmpty);

    final routines = await db.query('routines');
    expect(routines, hasLength(1));
    expect(routines.single['name'], 'Routine existante');
  });
}

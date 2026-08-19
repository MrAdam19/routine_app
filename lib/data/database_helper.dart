import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Ouvre une base SQLite locale unique pour l'app. Aucune donnée ne quitte
/// l'appareil — voir le principe "pas de compte obligatoire" de la spec.
class DatabaseHelper {
  DatabaseHelper._(this._dbPath);
  static final DatabaseHelper instance = DatabaseHelper._(null);

  /// Instance isolée sur une base en mémoire, une par appel : sert
  /// uniquement aux tests, pour ne jamais partager d'état entre eux.
  factory DatabaseHelper.forTesting() => DatabaseHelper._(inMemoryDatabasePath);

  /// Comme [forTesting], mais sur un chemin de fichier donné plutôt qu'en
  /// mémoire — sert uniquement à tester une vraie migration `onUpgrade` en
  /// ouvrant successivement une base persistée à deux versions différentes.
  factory DatabaseHelper.forTestingAtPath(String path) => DatabaseHelper._(path);

  static const _dbName = 'routine_app.db';
  static const _dbVersion = 2;

  final String? _dbPath;
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = _dbPath ?? join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      // Sans ceci, sqflite renverrait la même connexion mise en cache pour
      // deux ouvertures avec un chemin identique — ce qui casse l'isolation
      // entre tests utilisant tous ":memory:". Inoffensif en production :
      // `database` ci-dessus ne rappelle _open() qu'une seule fois de toute
      // façon (mise en cache côté Dart).
      singleInstance: false,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE routines (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            is_demo INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE routine_steps (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            routine_id INTEGER NOT NULL,
            label TEXT NOT NULL,
            icon_code_point INTEGER,
            duration_seconds INTEGER,
            order_index INTEGER NOT NULL,
            FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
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
        await db.execute('''
          CREATE TABLE unlocked_badges (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            badge_key TEXT NOT NULL UNIQUE,
            unlocked_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Ajout uniquement : ne touche jamais aux tables existantes, pour ne
        // perdre aucune donnée sur les installs déjà en place.
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE unlocked_badges (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              badge_key TEXT NOT NULL UNIQUE,
              unlocked_at TEXT NOT NULL
            )
          ''');
        }
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }
}

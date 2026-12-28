import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'routine_templates.dart';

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
  static const _dbVersion = 4;

  final String? _dbPath;

  Future<Database>? _opening;

  /// Mémorise le *futur* d'ouverture, pas seulement son résultat : deux
  /// appels lancés avant la fin de la première ouverture (accueil +
  /// synchronisation des rappels au démarrage, par exemple) partagent ainsi
  /// la même connexion au lieu d'en ouvrir deux.
  Future<Database> get database => _opening ??= _open();

  /// Ferme la connexion (tests de migration uniquement).
  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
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
            is_demo INTEGER NOT NULL DEFAULT 0,
            order_index INTEGER NOT NULL DEFAULT 0,
            icon_code_point INTEGER,
            -- Remplacées par la table routine_reminders depuis la v4.
            reminder_minutes INTEGER,
            reminder_days INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await _createReminders(db);
        await db.execute('''
          CREATE TABLE routine_steps (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            routine_id INTEGER NOT NULL,
            label TEXT NOT NULL,
            icon_code_point INTEGER,
            duration_seconds INTEGER,
            order_index INTEGER NOT NULL,
            is_essential INTEGER NOT NULL DEFAULT 0,
            photo_name TEXT,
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
            status TEXT NOT NULL,
            active_seconds INTEGER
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
        if (oldVersion < 3) {
          // Ordre choisi par l'utilisateur, icône de routine, rappel
          // hebdomadaire, et durée réellement active d'un passage.
          await db.execute(
            'ALTER TABLE routines ADD COLUMN order_index INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE routines ADD COLUMN icon_code_point INTEGER',
          );
          await db.execute(
            'ALTER TABLE routines ADD COLUMN reminder_minutes INTEGER',
          );
          await db.execute(
            'ALTER TABLE routines ADD COLUMN reminder_days INTEGER NOT NULL DEFAULT 0',
          );
          // Conserve l'ordre d'affichage d'avant (par id croissant).
          await db.execute('UPDATE routines SET order_index = id');
          await db.execute(
            'ALTER TABLE routine_runs ADD COLUMN active_seconds INTEGER',
          );
          await _giveIconsToExistingDemoRoutines(db);
        }
        if (oldVersion < 4) {
          // Version courte, photos d'étapes, plusieurs rappels par routine.
          await db.execute(
            'ALTER TABLE routine_steps ADD COLUMN is_essential INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE routine_steps ADD COLUMN photo_name TEXT',
          );
          await _createReminders(db);
          // Le rappel unique d'avant devient le premier de la liste. Les
          // anciennes colonnes restent en place, inutilisées : on n'enlève
          // jamais rien d'une base existante.
          await db.execute('''
            INSERT INTO routine_reminders (routine_id, minutes, days, order_index)
            SELECT id, reminder_minutes, reminder_days, 0 FROM routines
            WHERE reminder_minutes IS NOT NULL AND reminder_days != 0
          ''');
        }
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  static Future<void> _createReminders(Database db) => db.execute('''
        CREATE TABLE routine_reminders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          routine_id INTEGER NOT NULL,
          minutes INTEGER NOT NULL,
          days INTEGER NOT NULL,
          order_index INTEGER NOT NULL,
          FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
        )
      ''');

  /// Les routines d'exemple installées avant que les routines aient une
  /// icône la reçoivent ici, pour que l'accueil d'un utilisateur existant
  /// ressemble à celui d'une installation neuve. Ne touche qu'aux routines
  /// encore marquées "démo", sans icône, et portant toujours le nom
  /// d'origine — une routine renommée est devenue la sienne : on n'y touche
  /// pas.
  static Future<void> _giveIconsToExistingDemoRoutines(Database db) async {
    for (final key in kDemoTemplateKeys) {
      final template = templateByKey(key);
      await db.update(
        'routines',
        {'icon_code_point': template.icon.codePoint},
        where: 'is_demo = 1 AND icon_code_point IS NULL AND name IN (?, ?)',
        whereArgs: [template.fr, template.en],
      );
    }
  }
}

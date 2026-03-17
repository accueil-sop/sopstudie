import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SopstudieDatabase {
  SopstudieDatabase._();
  static final SopstudieDatabase instance = SopstudieDatabase._();

  static const _nomBase = 'sopstudie.db';

  static const _version = 3;
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _ouvrir();
    return _db!;
  }

  Future<Database> _ouvrir() async {
    final chemin = join(await getDatabasesPath(), _nomBase);
    return openDatabase(
      chemin,
      version: _version,
      onConfigure: (d) async => await d.execute('PRAGMA foreign_keys = ON'),
      onCreate: (d, version) async {
        // Table Utilisateurs
        await d.execute('''
          CREATE TABLE utilisateurs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            etablissement TEXT,
            filiere TEXT,
            photo_path TEXT
          );
        ''');

        // Table Cours
        await d.execute('''
          CREATE TABLE cours (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            enseignant TEXT NOT NULL,
            semestre TEXT NOT NULL,
            couleur INTEGER NOT NULL,
            cree_le INTEGER NOT NULL
          );
        ''');

        // Table Devoirs
        await d.execute('''
          CREATE TABLE devoirs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_cours INTEGER NOT NULL,
            titre TEXT NOT NULL,
            details TEXT,
            date_limite INTEGER NOT NULL,
            statut INTEGER NOT NULL,
            priorite INTEGER NOT NULL,
            duree_estimee INTEGER NOT NULL,
            cree_le INTEGER NOT NULL,
            FOREIGN KEY (id_cours) REFERENCES cours (id) ON DELETE CASCADE
          );
        ''');

        // Table Modules
        await d.execute('''
          CREATE TABLE modules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_cours INTEGER NOT NULL,
            titre TEXT NOT NULL,
            statut INTEGER NOT NULL,
            maj_le INTEGER NOT NULL,
            FOREIGN KEY (id_cours) REFERENCES cours (id) ON DELETE CASCADE
          );
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {

          await db.execute('''
            CREATE TABLE IF NOT EXISTS devoirs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              id_cours INTEGER NOT NULL,
              titre TEXT NOT NULL,
              details TEXT,
              date_limite INTEGER NOT NULL,
              statut INTEGER NOT NULL,
              priorite INTEGER NOT NULL,
              duree_estimee INTEGER NOT NULL,
              cree_le INTEGER NOT NULL,
              FOREIGN KEY (id_cours) REFERENCES cours (id) ON DELETE CASCADE
            );
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS modules (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              id_cours INTEGER NOT NULL,
              titre TEXT NOT NULL,
              statut INTEGER NOT NULL,
              maj_le INTEGER NOT NULL,
              FOREIGN KEY (id_cours) REFERENCES cours (id) ON DELETE CASCADE
            );
          ''');
        }
      },
    );
  }

  // --- LOGIQUE UTILISATEURS ---

  Future<int> registerUser(String name, String email, String password) async {
    final dbClient = await db;
    return await dbClient.insert('utilisateurs', {
      'username': name,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final dbClient = await db;
    final List<Map<String, dynamic>> result = await dbClient.query(
      'utilisateurs',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return result.isNotEmpty ? result.first : null;
  }
}
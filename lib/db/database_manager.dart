import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/redacteur.dart';

class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();
  factory DatabaseManager() => _instance;
  DatabaseManager._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('redacteurs.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE redacteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');
  }

  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final result = await db.query('redacteurs', orderBy: 'id DESC');
    return result.map((m) => Redacteur.fromMap(m)).toList();
  }

  Future<int> insertRedacteur(Redacteur r) async {
    final db = await database;
    return await db.insert('redacteurs', r.toMap());
  }

  Future<int> updateRedacteur(Redacteur r) async {
    final db = await database;
    return await db.update('redacteurs', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<int> deleteRedacteur(int id) async {
    final db = await database;
    return await db.delete('redacteurs', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> emailExists(String email, {int? excludeId}) async {
    final db = await database;
    final List<Map<String, dynamic>> result;
    if (excludeId != null) {
      // Vérifie l'existence de l'email en excluant l'ID spécifié (pour la mise à jour)
      result = await db.query(
        'redacteurs',
        where: 'email = ? AND id != ?',
        whereArgs: [email, excludeId],
      );
    } else {
      // Vérifie l'existence de l'email pour un nouvel enregistrement
      result = await db.query(
        'redacteurs',
        where: 'email = ?',
        whereArgs: [email],
      );
    }
    return result.isNotEmpty;
  }
}

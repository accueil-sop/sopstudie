import 'package:flutter/foundation.dart'; // INDISPENSABLE
import 'package:sopstudie/data/database/sopstudie_database.dart';
import 'package:sopstudie/domain/models/cours.dart';

class CoursService {
  final _db = SopstudieDatabase.instance;

  Future<List<Cours>> tout() async {
    if (kIsWeb) return []; // FIX WEB

    final db = await _db.db;
    final res = await db.query('cours', orderBy: 'nom COLLATE NOCASE ASC');
    return res.map((e) => Cours.fromMap(e)).toList();
  }

  Future<Cours?> parId(int id) async {
    if (kIsWeb) return null; // FIX WEB

    final db = await _db.db;
    final res = await db.query('cours', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return Cours.fromMap(res.first);
  }

  Future<int> inserer(Cours cours) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.insert('cours', cours.toMap());
  }

  Future<int> modifier(Cours cours) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.update('cours', cours.toMap(), where: 'id = ?', whereArgs: [cours.id]);
  }

  Future<int> supprimer(int id) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.delete('cours', where: 'id = ?', whereArgs: [id]);
  }
}
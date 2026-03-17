import 'package:flutter/foundation.dart'; // INDISPENSABLE pour kIsWeb
import 'package:sopstudie/data/database/sopstudie_database.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class DevoirService {
  final _db = SopstudieDatabase.instance;

  // --- LOGIQUE DE LECTURE ---

  Future<List<Devoir>> tout() async {
    if (kIsWeb) return []; // FIX WEB : On retourne une liste vide pour éviter le crash

    final db = await _db.db;
    final res = await db.query('devoirs', orderBy: 'date_limite ASC');
    return res.map((e) => Devoir.fromMap(e)).toList();
  }

  Future<Devoir?> parId(int id) async {
    if (kIsWeb) return null; // FIX WEB

    final db = await _db.db;
    final res = await db.query('devoirs', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return Devoir.fromMap(res.first);
  }

  Future<List<Devoir>> rendus() async {
    if (kIsWeb) return []; // FIX WEB

    final db = await _db.db;
    final res = await db.query(
      'devoirs',
      where: 'statut = ?',
      whereArgs: [2],
      orderBy: 'date_limite DESC',
    );
    return res.map((e) => Devoir.fromMap(e)).toList();
  }

  // --- LOGIQUE D'ÉCRITURE ---

  Future<int> inserer(Devoir devoir) async {
    if (kIsWeb) return 0; // FIX WEB : On simule un succès sans rien écrire

    final db = await _db.db;
    return db.insert('devoirs', devoir.toMap());
  }

  Future<int> modifier(Devoir devoir) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.update('devoirs', devoir.toMap(), where: 'id = ?', whereArgs: [devoir.id]);
  }

  Future<int> supprimer(int id) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.delete('devoirs', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> majStatut(int id, int statut) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.update('devoirs', {'statut': statut}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> majDateLimite(int id, DateTime dateLimite) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    return db.update(
      'devoirs',
      {'date_limite': dateLimite.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- LOGIQUE STATS ---

  Future<int> totalMinutesEtude() async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    final List<Map<String, dynamic>> res = await db.rawQuery(
        'SELECT SUM(duree_estimee) as total FROM devoirs WHERE statut = 2'
    );
    return (res.first['total'] as int?) ?? 0;
  }

  Future<int> replanifierTout({int pasJours = 1}) async {
    if (kIsWeb) return 0; // FIX WEB

    final db = await _db.db;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final actifs = await db.query(
      'devoirs',
      where: 'statut != ?',
      whereArgs: [2],
      orderBy: 'date_limite ASC',
    );

    int modifs = 0;
    int i = 0;
    for (final row in actifs) {
      final id = row['id'] as int?;
      if (id == null) continue;
      final nouvelleDate = today.add(Duration(days: i * pasJours));
      final n = await majDateLimite(id, nouvelleDate);
      modifs += n;
      i++;
    }
    return modifs;
  }
}
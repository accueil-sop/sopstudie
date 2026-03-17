import 'package:sopstudie/data/database/sopstudie_database.dart';
import 'package:sopstudie/domain/models/module_cours.dart';

class ModuleService {
  final _db = SopstudieDatabase.instance;

  Future<List<ModuleCours>> tout() async {
    final db = await _db.db;
    final res = await db.query('modules', orderBy: 'maj_le DESC');
    return res.map((e) => ModuleCours.fromMap(e)).toList();
  }

  Future<List<ModuleCours>> pourCours(int idCours) async {
    final db = await _db.db;
    final res = await db.query(
      'modules',
      where: 'id_cours = ?',
      whereArgs: [idCours],
      orderBy: 'maj_le DESC',
    );
    return res.map((e) => ModuleCours.fromMap(e)).toList();
  }

  Future<ModuleCours?> parId(int id) async {
    final db = await _db.db;
    final res = await db.query('modules', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return ModuleCours.fromMap(res.first);
  }

  Future<int> inserer(ModuleCours module) async {
    final db = await _db.db;
    return db.insert('modules', module.toMap());
  }

  Future<int> modifier(ModuleCours module) async {
    final db = await _db.db;
    return db.update('modules', module.toMap(), where: 'id = ?', whereArgs: [module.id]);
  }

  Future<int> supprimer(int id) async {
    final db = await _db.db;
    return db.delete('modules', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> majStatut(int id, int statut) async {
    final db = await _db.db;
    return db.update(
      'modules',
      {
        'statut': statut,
        'maj_le': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
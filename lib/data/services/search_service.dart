import 'package:flutter/foundation.dart'; // INDISPENSABLE
import 'package:sopstudie/data/database/sopstudie_database.dart';

class SearchService {
  final _db = SopstudieDatabase.instance;

  Future<List<Map<String, Object?>>> rechercher(String requete) async {
    if (kIsWeb) return []; // FIX WEB : Évite le crash de la recherche sur Docker

    final q = requete.trim();
    if (q.isEmpty) return [];

    final db = await _db.db;
    final like = "%${q.toLowerCase()}%";

    final sql = """
    SELECT * FROM (
      SELECT 'cours' AS type, c.id AS ref_id, c.nom AS titre, COALESCE(c.enseignant, '') AS sous_titre, '' AS extra
      FROM cours c WHERE LOWER(c.nom) LIKE ? OR LOWER(COALESCE(c.enseignant, '')) LIKE ?
      UNION ALL
      SELECT 'module' AS type, m.id AS ref_id, m.titre AS titre, 'Cours : ' || c.nom AS sous_titre, COALESCE(m.note, '') AS extra
      FROM modules m JOIN cours c ON c.id = m.id_cours
      WHERE LOWER(m.titre) LIKE ? OR LOWER(COALESCE(m.note, '')) LIKE ? OR LOWER(c.nom) LIKE ?
      UNION ALL
      SELECT 'devoir' AS type, d.id AS ref_id, d.titre AS titre, 'Cours : ' || c.nom AS sous_titre, COALESCE(d.details, '') AS extra
      FROM devoirs d JOIN cours c ON c.id = d.id_cours
      WHERE LOWER(d.titre) LIKE ? OR LOWER(COALESCE(d.details, '')) LIKE ? OR LOWER(c.nom) LIKE ?
    ) LIMIT 50
    """;

    final res = await db.rawQuery(sql, [like, like, like, like, like, like, like, like]);
    return res;
  }
}
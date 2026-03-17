import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/module_service.dart';

class ExportLogic {
  static String _csvEscape(String s) {
    final needsQuotes = s.contains(';') || s.contains('\n') || s.contains('"');
    final v = s.replaceAll('"', '""');
    return needsQuotes ? '"$v"' : v;
  }

  static String _ligne(List<String> cols) =>
      cols.map(_csvEscape).join(';'); // séparateur ; (France)

  static String _fmtDateMs(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return "$dd/$mm/$yyyy";
  }

  static Future<File> exporterCSV() async {
    final coursService = CoursService();
    final devoirService = DevoirService();
    final moduleService = ModuleService();

    final cours = await coursService.tout();
    final devoirs = await devoirService.tout();
    final modules = await moduleService.tout();

    final buffer = StringBuffer();

    // --- COURS ---
    buffer.writeln("### COURS");
    buffer.writeln(_ligne(["id", "nom", "enseignant", "couleur"]));
    for (final c in cours) {
      buffer.writeln(_ligne([
        (c.id ?? 0).toString(),
        c.nom,
        (c.enseignant ?? ""),
        c.couleur.toString(),
      ]));
    }
    buffer.writeln();

    // --- DEVOIRS ---
    buffer.writeln("### DEVOIRS");
    buffer.writeln(_ligne([
      "id",
      "id_cours",
      "titre",
      "details",
      "date_limite",
      "statut",
      "priorite",
      "duree_estimee"
    ]));
    for (final d in devoirs) {
      buffer.writeln(_ligne([
        (d.id ?? 0).toString(),
        d.idCours.toString(),
        d.titre,
        (d.details ?? ""),
        _fmtDateMs(d.dateLimite.millisecondsSinceEpoch),
        d.statut.toString(),
        d.priorite.toString(),
        d.dureeEstimee.toString(),
      ]));
    }
    buffer.writeln();

    // --- MODULES ---
    buffer.writeln("### MODULES");
    buffer.writeln(_ligne(["id", "id_cours", "titre", "statut", "note", "maj_le"]));
    for (final m in modules) {
      buffer.writeln(_ligne([
        (m.id ?? 0).toString(),
        m.idCours.toString(),
        m.titre,
        m.statut.toString(),
        (m.note ?? ""),
        _fmtDateMs(m.majLe.millisecondsSinceEpoch),
      ]));
    }

    final dir = await getApplicationDocumentsDirectory();
    final now = DateTime.now();
    final stamp =
        "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}";
    final file = File("${dir.path}/sopstudie_export_$stamp.csv");

    await file.writeAsString(buffer.toString(), flush: true);
    return file;
  }

  static Future<void> partagerFichier(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: "Export SOPSTUDIE (CSV)");
  }
}
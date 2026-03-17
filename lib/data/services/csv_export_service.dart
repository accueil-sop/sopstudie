import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/domain/models/module_cours.dart';

class CsvExportService {
  final _coursService = CoursService();
  final _devoirService = DevoirService();
  final _moduleService = ModuleService();

  Future<File> exporterDevoirs() async {
    final cours = await _coursService.tout();
    final mapCours = {for (final c in cours) c.id!: c};

    final devoirs = await _devoirService.tout();

    final csv = _csvDevoirs(devoirs, mapCours);

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/sopstudie_devoirs.csv");
    return file.writeAsString(csv);
  }

  Future<File> exporterModules() async {
    final cours = await _coursService.tout();
    final mapCours = {for (final c in cours) c.id!: c};

    final modules = await _moduleService.tout();

    final csv = _csvModules(modules, mapCours);

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/sopstudie_modules.csv");
    return file.writeAsString(csv);
  }

  String _csvDevoirs(List<Devoir> devoirs, Map<int, Cours> mapCours) {
    final b = StringBuffer();
    b.writeln("id;cours;titre;details;date_limite;statut;priorite;duree_estimee;cree_le");

    for (final d in devoirs) {
      final coursNom = mapCours[d.idCours]?.nom ?? "Cours supprimé";
      b.writeln([
        d.id ?? "",
        _esc(coursNom),
        _esc(d.titre),
        _esc(d.details ?? ""),
        _fmt(d.dateLimite),
        d.statut,
        d.priorite,
        d.dureeEstimee,
        _fmt(d.creeLe),
      ].join(";"));
    }

    return b.toString();
  }

  String _csvModules(List<ModuleCours> modules, Map<int, Cours> mapCours) {
    final b = StringBuffer();
    b.writeln("id;cours;titre;statut;note;maj_le");

    for (final m in modules) {
      final coursNom = mapCours[m.idCours]?.nom ?? "Cours supprimé";
      b.writeln([
        m.id ?? "",
        _esc(coursNom),
        _esc(m.titre),
        m.statut,
        _esc(m.note ?? ""),
        _fmt(m.majLe),
      ].join(";"));
    }

    return b.toString();
  }

  String _fmt(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  String _esc(String s) {
    // CSV simple ; si on trouve ; ou guillemets ou saut de ligne -> on quote
    final needQuote = s.contains(";") || s.contains('"') || s.contains("\n") || s.contains("\r");
    if (!needQuote) return s;
    final safe = s.replaceAll('"', '""');
    return '"$safe"';
  }
}
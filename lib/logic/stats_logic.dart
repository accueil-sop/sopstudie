import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/domain/models/module_cours.dart';

class StatsLogic {
  final DevoirService _devoirs = DevoirService();
  final ModuleService _modules = ModuleService();

  Future<StatsResume> charger() async {
    final devoirs = await _devoirs.tout();
    final modules = await _modules.tout();

    final totalDevoirs = devoirs.length;
    final rendus = devoirs.where((d) => d.statut == 2).length;
    final actifs = totalDevoirs - rendus;

    final totalModules = modules.length;
    final compris = modules.where((m) => m.statut == 2).length;
    final aRevoir = modules.where((m) => m.statut == 1).length;
    final nonCompris = modules.where((m) => m.statut == 0).length;

    final devoirsUrgents = _compterUrgents(devoirs);
    final chargeMinutes = _chargeMinutes(devoirs);

    final ratioDevoirs = totalDevoirs == 0 ? 0.0 : (rendus / totalDevoirs);
    final ratioModules = totalModules == 0 ? 0.0 : (compris / totalModules);

    return StatsResume(
      totalDevoirs: totalDevoirs,
      devoirsActifs: actifs,
      devoirsRendus: rendus,
      devoirsUrgents: devoirsUrgents,
      chargeMinutes: chargeMinutes,
      ratioDevoirs: ratioDevoirs,
      totalModules: totalModules,
      modulesCompris: compris,
      modulesARevoir: aRevoir,
      modulesNonCompris: nonCompris,
      ratioModules: ratioModules,
    );
  }

  int _chargeMinutes(List<Devoir> devoirs) {
    // Charge = somme des durées estimées des devoirs non rendus
    final actifs = devoirs.where((d) => d.statut != 2);
    int sum = 0;
    for (final d in actifs) {
      sum += (d.dureeEstimee <= 0 ? 0 : d.dureeEstimee);
    }
    return sum;
  }

  int _compterUrgents(List<Devoir> devoirs) {
    // Urgent = aujourd’hui ou en retard, uniquement non rendus
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int count = 0;
    for (final d in devoirs) {
      if (d.statut == 2) continue;
      final dl = DateTime(d.dateLimite.year, d.dateLimite.month, d.dateLimite.day);
      if (dl.isBefore(today) || dl.isAtSameMomentAs(today)) {
        count++;
      }
    }
    return count;
  }
}

class StatsResume {
  final int totalDevoirs;
  final int devoirsActifs;
  final int devoirsRendus;
  final int devoirsUrgents;
  final int chargeMinutes;
  final double ratioDevoirs;

  final int totalModules;
  final int modulesCompris;
  final int modulesARevoir;
  final int modulesNonCompris;
  final double ratioModules;

  StatsResume({
    required this.totalDevoirs,
    required this.devoirsActifs,
    required this.devoirsRendus,
    required this.devoirsUrgents,
    required this.chargeMinutes,
    required this.ratioDevoirs,
    required this.totalModules,
    required this.modulesCompris,
    required this.modulesARevoir,
    required this.modulesNonCompris,
    required this.ratioModules,
  });
}
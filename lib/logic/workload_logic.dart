import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class WorkloadResultat {
  final int deplaces;
  final Map<DateTime, List<Devoir>> repartition;

  WorkloadResultat({
    required this.deplaces,
    required this.repartition,
  });
}

class WorkloadLogic {
  static DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

  static Future<WorkloadResultat> equilibrerSemaine({
    int maxParJour = 2,
    int horizonJours = 7,
  }) async {
    final service = DevoirService();
    final devoirs = await service.tout();

    final actifs = devoirs.where((d) => d.statut != 2).toList()
      ..sort((a, b) => a.dateLimite.compareTo(b.dateLimite));

    final today = _jour(DateTime.now());

    // Prépare les jours de la semaine
    final jours = <DateTime>[];
    for (int i = 0; i < horizonJours; i++) {
      jours.add(today.add(Duration(days: i)));
    }

    final repartition = <DateTime, List<Devoir>>{
      for (final j in jours) j: []
    };

    // Place initialement selon la date limite
    for (final d in actifs) {
      final j = _jour(d.dateLimite);
      if (repartition.containsKey(j)) {
        repartition[j]!.add(d);
      }
    }

    int deplaces = 0;

    // Rééquilibrage
    for (final j in jours) {
      final list = repartition[j]!;
      if (list.length <= maxParJour) continue;

      final excedent = list.sublist(maxParJour);
      repartition[j] = list.sublist(0, maxParJour);

      for (final d in excedent) {
        // Trouver le prochain jour avec de la place
        final cible = jours.firstWhere(
              (jj) => repartition[jj]!.length < maxParJour,
          orElse: () => j,
        );

        if (cible != j) {
          repartition[cible]!.add(d);

          // MAJ DB
          await service.modifier(
            d.copyWith(dateLimite: cible),
          );
          deplaces++;
        }
      }
    }

    return WorkloadResultat(deplaces: deplaces, repartition: repartition);
  }
}
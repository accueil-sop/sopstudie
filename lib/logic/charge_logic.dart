import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/preferences_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class ChargeJour {
  final DateTime date;
  final List<Devoir> devoirs;
  final int minutesTotal;

  ChargeJour({
    required this.date,
    required this.devoirs,
    required this.minutesTotal,
  });
}

class ChargeLogic {
  static DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _minutes(Devoir d) {
    final v = d.dureeEstimee;
    if (v <= 0) return 45;
    return v;
  }

  static Future<List<ChargeJour>> semaine({int horizon = 7}) async {
    final service = DevoirService();
    final devoirs = await service.tout();

    final today = _jour(DateTime.now());

    final Map<DateTime, List<Devoir>> map = {
      for (int i = 0; i < horizon; i++) today.add(Duration(days: i)): []
    };

    for (final d in devoirs.where((e) => e.statut != 2)) {
      final j = _jour(d.dateLimite);
      if (map.containsKey(j)) {
        map[j]!.add(d);
      }
    }

    final res = <ChargeJour>[];
    for (final entry in map.entries) {
      final list = entry.value
        ..sort((a, b) => a.dateLimite.compareTo(b.dateLimite));
      final total = list.fold<int>(0, (acc, d) => acc + _minutes(d));
      res.add(ChargeJour(date: entry.key, devoirs: list, minutesTotal: total));
    }

    res.sort((a, b) => a.date.compareTo(b.date));
    return res;
  }

  /// Rééquilibrage basé sur la capacité journalière stockée en préférences.
  static Future<int> equilibrerSemaineParMinutes({
    int horizon = 7,
  }) async {
    final capMinutes = await PreferencesService.getCapMinutes();

    final service = DevoirService();
    final devoirs = await service.tout();

    final actifs = devoirs.where((d) => d.statut != 2 && d.id != null).toList()
      ..sort((a, b) => a.dateLimite.compareTo(b.dateLimite));

    final today = _jour(DateTime.now());
    final jours = <DateTime>[];
    for (int i = 0; i < horizon; i++) {
      jours.add(today.add(Duration(days: i)));
    }

    final Map<DateTime, List<Devoir>> repartition = {
      for (final j in jours) j: []
    };

    for (final d in actifs) {
      final j = _jour(d.dateLimite);
      if (repartition.containsKey(j)) repartition[j]!.add(d);
    }

    int minutesJour(DateTime j) =>
        repartition[j]!.fold<int>(0, (acc, d) => acc + _minutes(d));

    int deplaces = 0;

    for (final j in jours) {
      repartition[j]!.sort((a, b) => a.dateLimite.compareTo(b.dateLimite));

      while (minutesJour(j) > capMinutes && repartition[j]!.length >= 2) {
        final aDeplacer = repartition[j]!.removeLast();

        DateTime? cible;
        for (final jj in jours) {
          if (jj.isBefore(j)) continue;
          if (minutesJour(jj) + _minutes(aDeplacer) <= capMinutes) {
            cible = jj;
            break;
          }
        }

        cible ??= j.add(const Duration(days: 1));
        repartition.putIfAbsent(cible, () => []);
        repartition[cible]!.add(aDeplacer);

        await service.majDateLimite(aDeplacer.id!, cible);
        deplaces++;
      }
    }

    return deplaces;
  }
}
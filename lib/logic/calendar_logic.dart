import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class CalendarJour {
  final DateTime date;
  final List<Devoir> devoirs;

  CalendarJour({required this.date, required this.devoirs});
}

class CalendarLogic {
  static DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

  static Future<List<CalendarJour>> semaine({int horizon = 7}) async {
    final service = DevoirService();
    final devoirs = await service.tout();

    final today = _jour(DateTime.now());
    final jours = <CalendarJour>[];

    for (int i = 0; i < horizon; i++) {
      final d = today.add(Duration(days: i));
      jours.add(CalendarJour(date: d, devoirs: []));
    }

    for (final d in devoirs.where((e) => e.statut != 2)) {
      final j = _jour(d.dateLimite);
      for (final cj in jours) {
        if (_jour(cj.date) == j) {
          cj.devoirs.add(d);
          break;
        }
      }
    }

    // Tri interne par urgence
    for (final j in jours) {
      j.devoirs.sort((a, b) => a.dateLimite.compareTo(b.dateLimite));
    }

    return jours;
  }
}
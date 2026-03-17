import 'package:sopstudie/domain/models/devoir.dart';

class DashboardLogic {
  /// Retourne un “niveau d’urgence” basé sur la date limite.
  /// Plus le score est grand, plus c’est urgent.
  static int scoreUrgence(DateTime dateLimite) {
    final maintenant = DateTime.now();
    final dl = DateTime(dateLimite.year, dateLimite.month, dateLimite.day);

    final auj = DateTime(maintenant.year, maintenant.month, maintenant.day);
    final jours = dl.difference(auj).inDays;

    if (jours <= 0) return 100; // aujourd’hui ou en retard
    if (jours == 1) return 80;  // J-1
    if (jours <= 4) return 60;  // J-4
    if (jours <= 7) return 40;  // J-7
    return 10;                 // plus tard
  }

  static String etiquetteRappel(DateTime dateLimite) {
    final maintenant = DateTime.now();
    final dl = DateTime(dateLimite.year, dateLimite.month, dateLimite.day);
    final auj = DateTime(maintenant.year, maintenant.month, maintenant.day);

    final jours = dl.difference(auj).inDays;

    if (jours < 0) return "En retard";
    if (jours == 0) return "Aujourd’hui";
    if (jours == 1) return "J-1";
    if (jours == 4) return "J-4";
    if (jours == 7) return "J-7";
    return "Dans $jours jours";
  }

  /// Filtre : devoirs non rendus
  static bool estActif(Devoir d) => d.statut != 2;

  /// Tri : urgent d’abord
  static int comparer(Devoir a, Devoir b) {
    final sa = scoreUrgence(a.dateLimite);
    final sb = scoreUrgence(b.dateLimite);

    if (sb != sa) return sb.compareTo(sa);
    return a.dateLimite.compareTo(b.dateLimite);
  }
}

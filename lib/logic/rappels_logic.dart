import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class Rappel {
  final int idNotif;
  final String titre;
  final String corps;

  Rappel({
    required this.idNotif,
    required this.titre,
    required this.corps,
  });
}

class RappelsLogic {
  static DateTime _dateSansHeure(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _diffJours(DateTime cible, DateTime today) {
    final a = _dateSansHeure(cible);
    final b = _dateSansHeure(today);
    return a.difference(b).inDays;
  }

  // Élargissement des paliers de notification pour plus de précision
  static String _etiquette(int diff) {
    if (diff < 0) return "En retard ⚠️";
    if (diff == 0) return "C'est pour aujourd'hui !";
    if (diff == 1) return "Demain (J-1)";
    if (diff == 2) return "Dans 2 jours (J-2)";
    if (diff == 3) return "Dans 3 jours (J-3)"; // Ajout du palier J-3 demandé
    if (diff == 5) return "Dans 5 jours (J-5)";
    if (diff == 7) return "La semaine prochaine (J-7)";
    return "";
  }

  // Définition des jours où l'on déclenche une notification
  static bool _doitNotifier(int diff) {
    const joursCibles = [7, 5, 3, 2, 1, 0];
    return joursCibles.contains(diff) || diff < 0;
  }

  // Générateur de messages "Friendly" et pro
  static String _genererCorps(int diff, String titreDevoir) {
    if (diff < 0) return "Hé ! Tu as pris du retard sur : $titreDevoir. On s'y met ?";
    if (diff == 0) return "Dernière ligne droite ! C'est le moment de rendre : $titreDevoir.";
    if (diff == 1) return "Hé toi ! Plus que 24h pour finaliser : $titreDevoir. Courage !";
    if (diff == 3) return "Coucou ! Petit rappel : ton devoir « $titreDevoir » est dans 3 jours. Organise-toi bien !";
    return "N'oublie pas ton devoir : $titreDevoir. Échéance dans $diff jours.";
  }

  static Future<List<Rappel>> rappelsDuJour() async {
    final service = DevoirService();
    final devoirs = await service.tout();

    final now = DateTime.now();
    final today = _dateSansHeure(now);

    // On ne notifie que les devoirs non rendus (statut != 2)
    final actifs = devoirs.where((d) => d.statut != 2).toList();

    final rappels = <Rappel>[];

    for (final d in actifs) {
      final diff = _diffJours(d.dateLimite, today);

      if (!_doitNotifier(diff)) continue;

      final tag = _etiquette(diff);
      final idNotif = 100000 + (d.id ?? 0);

      // On utilise notre nouveau générateur de messages personnalisés
      final titre = "SOPSTUDIE • $tag";
      final corps = _genererCorps(diff, d.titre);

      rappels.add(Rappel(idNotif: idNotif, titre: titre, corps: corps));
    }

    return rappels;
  }
}
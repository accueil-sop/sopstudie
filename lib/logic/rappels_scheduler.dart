import 'package:timezone/timezone.dart' as tz;
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/notification_service.dart';
import 'package:sopstudie/data/services/preferences_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class RappelsScheduler {

  // --- HELPERS : PRÉCISION ET LOCALISATION ---

  static tz.TZDateTime _aHeureLocale(DateTime d, int heure) {
    return tz.TZDateTime(tz.local, d.year, d.month, d.day, heure, 0);
  }

  // Messages plus immersifs pour une étudiante en Multimédia
  static String _genererMessage(int code, Devoir d) {
    final titre = d.titre;
    final isUrgent = d.priorite == 2; // On récupère la priorité "Flamme"

    if (isUrgent && code <= 2) {
      return "🔥 ALERTE PRIORITAIRE : Ton projet '$titre' demande toute ton attention maintenant !";
    }

    switch (code) {
      case 0: return "C'est le jour J pour '$titre' ! Envoie ton travail, tu as géré. 🚀";
      case 1: return "Dernière ligne droite ! Plus que 24h pour finaliser '$titre'. Courage Cynthia !";
      case 2: return "Hé ! Ton TP '$titre' est dans 2 jours. On commence le rendu final ?";
      case 3: return "Petit rappel Sopstudie : '$titre' est dans 3 jours. Organise-toi bien ! ✨";
      case 5: return "N'oublie pas ton TP : $titre. Échéance dans 5 jours. Pas de stress !";
      case 7: return "Un nouveau défi t'attend dans une semaine : $titre. À noter dans ton agenda.";
      default: return "Rappel pour ton devoir : $titre";
    }
  }

  // --- LOGIQUE DE PROGRAMMATION ---

  static Future<void> programmerTous() async {
    final heure = await PreferencesService.getNotifHour();
    final service = DevoirService();
    final devoirs = await service.tout();

    // Nettoyage pro pour éviter les doublons sur ton Pixel 6
    await NotificationService.instance.annulerTout();

    final now = DateTime.now();

    for (final d in devoirs) {
      if (d.statut == 2 || d.id == null) continue;

      final baseId = d.id! * 10;
      final dates = {
        7: d.dateLimite.subtract(const Duration(days: 7)),
        5: d.dateLimite.subtract(const Duration(days: 5)),
        3: d.dateLimite.subtract(const Duration(days: 3)),
        2: d.dateLimite.subtract(const Duration(days: 2)),
        1: d.dateLimite.subtract(const Duration(days: 1)),
        0: d.dateLimite,
      };

      for (final entry in dates.entries) {
        final code = entry.key;
        final cible = _aHeureLocale(entry.value, heure);

        if (cible.isBefore(tz.TZDateTime.from(now, tz.local))) continue;

        await NotificationService.instance.programmer(
          id: baseId + code,
          titre: "SOPSTUDIE • ${(code == 0) ? "AUJOURD'HUI" : "J-$code"}",
          corps: _genererMessage(code, d),
          date: cible,
        );
      }
    }
  }

  // --- NOUVEAUTÉ : CONFIRMATION IMMÉDIATE ---
  // Pour rassurer l'utilisateur à Montbéliard que l'app travaille bien
  static Future<void> notifierCreation(Devoir d) async {
    if (d.id == null) return;

    await NotificationService.instance.programmerImmediat(
      id: d.id! + 999, // ID unique pour la confirmation
      titre: "TP enregistré avec succès ! ✅",
      corps: "Sopstudie veillera sur l'échéance de '${d.titre}'. Bosse bien !",
    );
  }
  static Future<void> programmerRappelUnique({
    required int id,
    required String titre,
    required String description,
    required DateTime date,
  }) async {
    // On utilise ton service existant pour programmer
    await NotificationService.instance.programmer(
      id: id,
      titre: titre,
      corps: description,
      date: tz.TZDateTime.from(date, tz.local),
    );
  }
}
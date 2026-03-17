import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  static const _kStreak = "streak_valeur";
  static const _kDernierJour = "streak_dernier_jour_ymd"; // "YYYY-MM-DD"

  String _ymd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
  }

  DateTime _parseYmd(String s) {
    final parts = s.split("-");
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    return DateTime(y, m, d);
  }

  /// Règle :
  /// - 1ère ouverture : streak = 1
  /// - même jour : inchangé
  /// - jour suivant : streak++
  /// - trou > 1 jour : streak = 1
  Future<int> enregistrerOuMaj() async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final lastStr = prefs.getString(_kDernierJour);
    final current = prefs.getInt(_kStreak) ?? 0;

    if (lastStr == null) {
      await prefs.setString(_kDernierJour, _ymd(today));
      await prefs.setInt(_kStreak, 1);
      return 1;
    }

    final last = _parseYmd(lastStr);
    final lastDay = DateTime(last.year, last.month, last.day);

    final diff = today.difference(lastDay).inDays;

    if (diff == 0) {
      return current == 0 ? 1 : current;
    }

    if (diff == 1) {
      final next = (current == 0 ? 1 : current + 1);
      await prefs.setString(_kDernierJour, _ymd(today));
      await prefs.setInt(_kStreak, next);
      return next;
    }

    // trou
    await prefs.setString(_kDernierJour, _ymd(today));
    await prefs.setInt(_kStreak, 1);
    return 1;
  }

  Future<int> lire() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kStreak) ?? 0;
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kStreak);
    await prefs.remove(_kDernierJour);
  }
}
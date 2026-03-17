import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kRappelHeure = "rappel_heure";
  static const _kRappelMinute = "rappel_minute";

  static const _kRappelsActifs = "rappels_actifs"; // bool
  static const _kRappelJ7 = "rappel_j7"; // bool
  static const _kRappelJ4 = "rappel_j4"; // bool
  static const _kRappelJ1 = "rappel_j1"; // bool

  Future<({int heure, int minute})> lireHeureRappel() async {
    final prefs = await SharedPreferences.getInstance();
    final h = prefs.getInt(_kRappelHeure) ?? 9;
    final m = prefs.getInt(_kRappelMinute) ?? 0;
    return (heure: h, minute: m);
  }

  Future<void> enregistrerHeureRappel({required int heure, required int minute}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kRappelHeure, heure);
    await prefs.setInt(_kRappelMinute, minute);
  }

  Future<bool> lireRappelsActifs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kRappelsActifs) ?? true;
  }

  Future<void> enregistrerRappelsActifs(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRappelsActifs, value);
  }

  Future<({bool j7, bool j4, bool j1})> lireJoursRappels() async {
    final prefs = await SharedPreferences.getInstance();
    final j7 = prefs.getBool(_kRappelJ7) ?? true;
    final j4 = prefs.getBool(_kRappelJ4) ?? true;
    final j1 = prefs.getBool(_kRappelJ1) ?? true;
    return (j7: j7, j4: j4, j1: j1);
  }

  Future<void> enregistrerJoursRappels({required bool j7, required bool j4, required bool j1}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRappelJ7, j7);
    await prefs.setBool(_kRappelJ4, j4);
    await prefs.setBool(_kRappelJ1, j1);
  }
}

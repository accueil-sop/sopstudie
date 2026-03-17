import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _keyCapMinutes = "cap_minutes";
  static const _keyNotifHour = "notif_hour";

  static Future<void> setCapMinutes(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCapMinutes, value);
  }

  static Future<int> getCapMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCapMinutes) ?? 180;
  }

  static Future<void> setNotifHour(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyNotifHour, value);
  }

  static Future<int> getNotifHour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyNotifHour) ?? 8;
  }
}
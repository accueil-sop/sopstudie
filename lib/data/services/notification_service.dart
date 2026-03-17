import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _init = false;

  Future<void> initialiser() async {
    if (_init) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const init = InitializationSettings(android: androidInit);

    await _plugin.initialize(init);
    _init = true;
  }

  Future<bool> demanderPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;

    final ok = await android.requestNotificationsPermission();
    return ok ?? false;
  }

  NotificationDetails _details() {
    const android = AndroidNotificationDetails(
      'sopstudie_rappels',
      'Rappels',
      channelDescription: 'Rappels de devoirs',
      importance: Importance.max,
      priority: Priority.high,
    );
    return const NotificationDetails(android: android);
  }

  Future<void> afficher({
    required int id,
    required String titre,
    required String corps,
  }) async {
    await _plugin.show(id, titre, corps, _details());
  }

  Future<void> programmer({
    required int id,
    required String titre,
    required String corps,
    required tz.TZDateTime date,
  }) async {
    await _plugin.zonedSchedule(
      id,
      titre,
      corps,
      date,
      _details(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );
  }

  Future<void> annulerTout() async {
    await _plugin.cancelAll();
  }
  Future<void> programmerImmediat({
    required int id,
    required String titre,
    required String corps,
  }) async {
    const desc = AndroidNotificationDetails(
      'sop_immediat', 'Confirmations',
      importance: Importance.max,
      priority: Priority.high,
    );
    await _plugin.show(id, titre, corps, const NotificationDetails(android: desc));
  }
}
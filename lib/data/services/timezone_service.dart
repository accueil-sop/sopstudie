import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class TimezoneService {
  static bool _init = false;

  static void initialiser() {
    if (_init) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.local);
    _init = true;
  }
}
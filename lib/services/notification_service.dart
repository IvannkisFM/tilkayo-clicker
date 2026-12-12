import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/strings.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _lastUpdate = Future.value();
  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> initialize() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      tz_data.initializeTimeZones();
      await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings(GameConstants.notificationIcon),
      ));
      await _android
          ?.createNotificationChannel(const AndroidNotificationChannel(
        GameConstants.reminderChannel,
        AppStrings.pushChannel,
        importance: Importance.defaultImportance,
      ));
      _ready = true;
    } on PlatformException catch (error) {
      debugPrint('Notification initialization: $error');
    }
  }

  Future<bool> areNotificationsAllowed() async {
    if (!_ready) return false;
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } on PlatformException catch (error) {
      debugPrint('Notification permission check: $error');
      return false;
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      return await _android?.requestNotificationsPermission() ?? false;
    } on PlatformException catch (error) {
      debugPrint('Notification permission request: $error');
      return false;
    }
  }

  Future<void> updateReminder(
      {required bool enabled, required String catName}) {
    _lastUpdate = _lastUpdate.then((_) async {
      if (!_ready) return;
      try {
        await _plugin.cancelAll();
        if (!enabled || !await areNotificationsAllowed()) return;
        final time = await _tomorrowAtReminderHour();
        final name = normalizeCatName(catName);
        if (await _android?.canScheduleExactNotifications() == true) {
          try {
            await _schedule(
                time, name, AndroidScheduleMode.exactAllowWhileIdle);
            return;
          } on PlatformException catch (error) {
            if (error.code != 'exact_alarms_not_permitted') rethrow;
          }
        }
        await _schedule(time, name, AndroidScheduleMode.inexactAllowWhileIdle);
      } on PlatformException catch (error) {
        debugPrint('Notification scheduling: $error');
      }
    });
    return _lastUpdate;
  }

  Future<tz.TZDateTime> _tomorrowAtReminderHour() async {
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
      final today = tz.TZDateTime.now(tz.local);
      return tz.TZDateTime(tz.local, today.year, today.month, today.day + 1,
          GameConstants.reminderHour);
    } on Exception catch (error) {
      debugPrint('Notification time zone: $error');
      final today = DateTime.now();
      final tomorrow = DateTime(
          today.year, today.month, today.day + 1, GameConstants.reminderHour);
      return tz.TZDateTime.from(tomorrow, tz.UTC);
    }
  }

  Future<void> _schedule(
          tz.TZDateTime time, String name, AndroidScheduleMode mode) =>
      _plugin.zonedSchedule(
        GameConstants.reminderId,
        AppStrings.pushTitle,
        AppStrings.pushBody(name),
        time,
        const NotificationDetails(
            android: AndroidNotificationDetails(
          GameConstants.reminderChannel,
          AppStrings.pushChannel,
          importance: Importance.defaultImportance,
        )),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: mode,
      );
}

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int dailyReminderId = 2000;
  static const int dailyReminderHour = 20;
  static const int dailyReminderMinute = 0;
  static const String timezoneName = 'Asia/Jakarta';
  static const String dailyReminderTitle = 'Saatnya Catat Keuangan!';
  static const String dailyReminderBody =
      'Yuk catat tabungan atau pengeluaranmu hari ini dan serang Monster Boros.';
  static const String _channelId = 'finquest_daily_reminder';
  static const String _channelName = 'Pengingat Harian FinQuest';
  static const String _channelDescription =
      'Pengingat harian sekitar pukul 20:00 WIB untuk mencatat tabungan dan pengeluaran.';

  /// Computes the next 20:00 WIB (`Asia/Jakarta`) timestamp after [now].
  @visibleForTesting
  static tz.TZDateTime nextEightPmWib({tz.TZDateTime? now}) {
    final wib = tz.getLocation(timezoneName);
    final reference = now == null ? tz.TZDateTime.now(wib) : tz.TZDateTime.from(now, wib);
    var scheduled = tz.TZDateTime(
      wib,
      reference.year,
      reference.month,
      reference.day,
      dailyReminderHour,
      dailyReminderMinute,
    );
    if (!scheduled.isAfter(reference)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(timezoneName));

      const androidSettings =
          AndroidInitializationSettings('ic_notification');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  /// Schedules a repeating daily reminder at approximately 20:00 WIB using
  /// inexact scheduling; returns false when notifications are not permitted.
  ///
  /// Set [requestPermission] to false to reschedule silently at startup or
  /// after a restore, where a permission prompt must not appear.
  Future<bool> enableDailyReminder({bool requestPermission = true}) async {
    await init();
    if (!_initialized) return false;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          final granted = requestPermission
              ? await androidPlugin.requestNotificationsPermission()
              : await androidPlugin.areNotificationsEnabled();
          if (granted == false) {
            return false;
          }
        }
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = requestPermission
            ? await iosPlugin?.requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              )
            : (await iosPlugin?.checkPermissions())?.isEnabled;
        if (granted == false) {
          return false;
        }
      }

      // Cancel any existing schedule with the same ID first to guarantee
      // idempotency across Android OEM implementations.
      await _plugin.cancel(id: dailyReminderId);

      final scheduledTime = nextEightPmWib();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: dailyReminderId,
        title: dailyReminderTitle,
        body: dailyReminderBody,
        scheduledDate: scheduledTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (e) {
      debugPrint('Failed to schedule daily reminder: $e');
      return false;
    }
  }

  Future<void> cancelDailyReminder() async {
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: dailyReminderId);
    } catch (e) {
      debugPrint('Failed to cancel daily reminder: $e');
    }
  }
}

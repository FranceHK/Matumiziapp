import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';

/// Local reminders, scheduled by the phone itself.
///
/// There is no server behind this app, so nothing here talks to the network:
/// every reminder is an alarm the OS holds on our behalf. The consequence is
/// that a notification's *text* cannot be computed at the moment it fires —
/// whatever numbers it mentions must be known while the app is open. That is
/// why [syncAll] recomputes and re-schedules everything on each launch.
class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  /// Stable ids so re-scheduling replaces rather than duplicates.
  static const int _dailyId = 1001;
  static const int _weeklyId = 1002;
  static const int _inactivityId = 1003;
  static const int budgetAlertId = 1004;

  static const _channel = AndroidNotificationChannel(
    'smartspend_reminders',
    'Vikumbusho',
    description: 'Vikumbusho vya kurekodi matumizi na muhtasari wa wiki',
    importance: Importance.defaultImportance,
  );

  bool _ready = false;

  /// Loads timezone data and creates the Android channel. Safe to call twice.
  Future<void> init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(
        tz.getLocation(await FlutterTimezone.getLocalTimezone()),
      );
    } catch (_) {
      // Unknown zone name — UTC still lets reminders fire, just less precisely.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    _ready = true;
  }

  /// Asks the OS for permission. Returns false if the user declined, so the
  /// caller can flip its switch back off instead of lying to them.
  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? true;
  }

  NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Re-applies every reminder from [settings]. Call on launch and whenever a
  /// reminder switch changes.
  ///
  /// [lastRecordedAt] is when the user last saved a transaction, used for the
  /// "you haven't recorded in a while" nudge.
  Future<void> syncAll(
    AppSettings settings, {
    DateTime? lastRecordedAt,
    String? weeklySummaryText,
  }) async {
    await init();

    if (settings.dailyReminderEnabled) {
      await _scheduleDaily();
    } else {
      await _plugin.cancel(_dailyId);
    }

    if (settings.weeklySummaryEnabled) {
      await _scheduleWeekly(weeklySummaryText);
    } else {
      await _plugin.cancel(_weeklyId);
    }

    if (settings.recordReminderEnabled) {
      await _scheduleInactivity(lastRecordedAt);
    } else {
      await _plugin.cancel(_inactivityId);
    }
  }

  /// 20:00 every day: the single most valuable reminder, because the reason
  /// people abandon expense trackers is forgetting to record at all.
  Future<void> _scheduleDaily() => _zoned(
    id: _dailyId,
    title: 'Umerekodi matumizi ya leo?',
    body: 'Chukua sekunde chache kuweka matumizi yako ya leo.',
    when: _nextTimeOfDay(hour: 20),
    match: DateTimeComponents.time,
  );

  /// Sunday 09:00 recap. The numbers come from the last time the app was open.
  Future<void> _scheduleWeekly(String? summary) => _zoned(
    id: _weeklyId,
    title: 'Muhtasari wa wiki',
    body: summary ?? 'Angalia ulivyotumia wiki iliyopita.',
    when: _nextWeekday(DateTime.sunday, hour: 9),
    match: DateTimeComponents.dayOfWeekAndTime,
  );

  /// Fires 8 hours after the last record — i.e. only when the user has *not*
  /// recorded for a while, which is what a reminder is actually for.
  Future<void> _scheduleInactivity(DateTime? lastRecordedAt) async {
    await _plugin.cancel(_inactivityId);
    final base = lastRecordedAt ?? DateTime.now();
    var when = tz.TZDateTime.from(base, tz.local).add(const Duration(hours: 8));
    final now = tz.TZDateTime.now(tz.local);
    // Already overdue (app opened long after the last record) — nudge in an
    // hour rather than firing instantly and feeling like a bug.
    if (!when.isAfter(now)) when = now.add(const Duration(hours: 1));
    await _zoned(
      id: _inactivityId,
      title: 'Bado hujarekodi',
      body: 'Ni masaa 8 tangu rekodi yako ya mwisho. Ongeza matumizi yako.',
      when: when,
    );
  }

  /// Immediate alert used when a saved transaction pushes a budget near its
  /// limit. Shown as a notification only; the form also shows it in-app.
  Future<void> showBudgetAlert(String body) async {
    await init();
    await _plugin.show(budgetAlertId, 'Tahadhari ya bajeti', body, _details);
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  Future<void> _zoned({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    DateTimeComponents? match,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      _details,
      // Inexact is deliberate: reminders don't need to-the-second delivery,
      // and exact alarms need an extra Android 12+ permission prompt.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: match,
    );
  }

  tz.TZDateTime _nextTimeOfDay({required int hour, int minute = 0}) {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
    return when;
  }

  tz.TZDateTime _nextWeekday(int weekday, {required int hour}) {
    var when = _nextTimeOfDay(hour: hour);
    while (when.weekday != weekday) {
      when = when.add(const Duration(days: 1));
    }
    return when;
  }
}

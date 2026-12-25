import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/prayer/data/prayer_calculator_service.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/settings/data/user_settings_repository.dart';

/// Top-level Workmanager entry point refreshing the rolling 14-day Adhan
/// alarm window in the background.
@pragma('vm:entry-point')
void adhanWorkmanagerDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != AdhanNotificationService.workmanagerTaskName) {
      return true;
    }

    final db = AppDatabase();
    try {
      final settingsRepo = UserSettingsRepository(db);
      final settings = await settingsRepo.getSettings();
      final service = AdhanNotificationService(
        calculator: const PrayerCalculatorService(),
      );
      await service.initialize(registerBackgroundTask: false);
      await service.scheduleRollingWindow(settings: settings);
      return true;
    } catch (_) {
      return false;
    } finally {
      await db.close();
    }
  });
}

/// Manages local exact Adhan prayer notifications, pre-prayer / Adhkar
/// reminders, and a Workmanager periodic 24-hour rescheduler.
class AdhanNotificationService {
  AdhanNotificationService({
    required this._calculator,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String workmanagerUniqueName = 'istiqamati_adhan_rescheduler';
  static const String workmanagerTaskName = 'reschedule_prayer_alarms';
  static const String adhanChannelId = 'istiqamati_adhan_channel';
  static const String adhkarChannelId = 'istiqamati_adhkar_channel';
  static const String routineChannelId = 'istiqamati_routine_channel';
  static const int rollingWindowDays = 14;

  final PrayerCalculatorService _calculator;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Initializes timezone data, local notifications, and periodic background
  /// rescheduling. Safe no-op in widget tests or unsupported platforms.
  Future<void> initialize({bool registerBackgroundTask = true}) async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    if (!_isMobilePlatform) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initSettings);

    if (registerBackgroundTask) {
      try {
        await Workmanager().initialize(adhanWorkmanagerDispatcher);
        await Workmanager().registerPeriodicTask(
          workmanagerUniqueName,
          workmanagerTaskName,
          frequency: const Duration(hours: 24),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        );
      } catch (_) {
        // Ignore in environments where Workmanager cannot initialize.
      }
    }

    _initialized = true;
  }

  /// Schedules a rolling 14-day window of exact prayer alarms plus optional
  /// morning and evening Adhkar reminders.
  Future<int> scheduleRollingWindow({
    required UserSettingsRow settings,
    int days = rollingWindowDays,
  }) async {
    if (!_isMobilePlatform) return 0;
    if (!_initialized) {
      await initialize(registerBackgroundTask: false);
    }

    await _cancelRollingWindowNotifications();

    final lat = settings.latitude ?? CityLocation.algiersDefault.latitude;
    final lng = settings.longitude ?? CityLocation.algiersDefault.longitude;
    final cityName = settings.cityName ?? CityLocation.algiersDefault.name;
    final method = PrayerCalculationMethodId.fromDbValue(
      settings.calculationMethod,
    );
    final madhab = PrayerMadhab.fromDbValue(settings.madhab);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canExact =
        (await androidPlugin?.canScheduleExactNotifications()) ?? false;
    final scheduleMode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    final schedule = _calculator.calculateRange(
      startDate: now,
      days: days,
      latitude: lat,
      longitude: lng,
      methodId: method,
      madhab: madhab,
      cityName: cityName,
      customFajrAngle: settings.customFajrAngle,
      customIshaAngle: settings.customIshaAngle,
    );

    const adhanDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        adhanChannelId,
        'Prayer Times (Adhan)',
        channelDescription: 'Exact daily prayer time notifications',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );

    const adhkarDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        adhkarChannelId,
        'Daily Adhkar Reminders',
        channelDescription: 'Morning and evening remembrance reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );

    const routineDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        routineChannelId,
        'Istiqama Routine & Fasting Reminders',
        channelDescription:
            'Optional evening-before Sunnah fast and custom habit reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );

    const hijriService = HijriCalendarService();
    var scheduledCount = 0;

    var currentScheduleMode = scheduleMode;

    for (var dayIndex = 0; dayIndex < schedule.length; dayIndex++) {
      final day = schedule[dayIndex];
      final prayerEntries = <(int, PrayerType, bool)>[
        (0, PrayerType.fajr, settings.fajrReminder),
        (1, PrayerType.dhuhr, settings.dhuhrReminder),
        (2, PrayerType.asr, settings.asrReminder),
        (3, PrayerType.maghrib, settings.maghribReminder),
        (4, PrayerType.isha, settings.ishaReminder),
      ];

      for (final (slot, prayer, enabled) in prayerEntries) {
        if (!enabled) continue;
        final fireAt = day.timeFor(prayer);
        if (!fireAt.isAfter(now)) continue;

        final id = 1000 + dayIndex * 10 + slot;
        final (title, body) = _localizedPrayerCopy(
          settings.locale,
          prayer,
          cityName,
        );
        final modeResult = await _safeZonedSchedule(
          id: id,
          title: title,
          body: body,
          fireAt: fireAt,
          notificationDetails: adhanDetails,
          scheduleMode: currentScheduleMode,
          payload: 'prayer:${prayer.key}',
        );
        if (modeResult != null) {
          currentScheduleMode = modeResult;
          scheduledCount++;
        }
      }

      if (settings.adhkarMorningReminder) {
        final morningAt = day.fajr.add(const Duration(minutes: 15));
        if (morningAt.isAfter(now)) {
          final modeResult = await _safeZonedSchedule(
            id: 1000 + dayIndex * 10 + 5,
            title: _adhkarTitle(settings.locale, morning: true),
            body: _adhkarBody(settings.locale, morning: true),
            fireAt: morningAt,
            notificationDetails: adhkarDetails,
            scheduleMode: currentScheduleMode,
            payload: 'adhkar:morning',
          );
          if (modeResult != null) {
            currentScheduleMode = modeResult;
            scheduledCount++;
          }
        }
      }

      if (settings.adhkarEveningReminder) {
        final eveningAt = day.asr.add(const Duration(minutes: 15));
        if (eveningAt.isAfter(now)) {
          final modeResult = await _safeZonedSchedule(
            id: 1000 + dayIndex * 10 + 6,
            title: _adhkarTitle(settings.locale, morning: false),
            body: _adhkarBody(settings.locale, morning: false),
            fireAt: eveningAt,
            notificationDetails: adhkarDetails,
            scheduleMode: currentScheduleMode,
            payload: 'adhkar:evening',
          );
          if (modeResult != null) {
            currentScheduleMode = modeResult;
            scheduledCount++;
          }
        }
      }

      if (settings.fastingReminder) {
        final dayDate = DateTime(day.date.year, day.date.month, day.date.day);
        final tomorrow = DateTime(dayDate.year, dayDate.month, dayDate.day + 1);
        final tomorrowHijri = hijriService.toHijri(
          tomorrow,
          offsetDays: settings.hijriOffset,
        );
        final isWhite = hijriService.isWhiteDay(tomorrowHijri.day);
        final isMon = tomorrow.weekday == DateTime.monday;
        final isThu = tomorrow.weekday == DateTime.thursday;
        if (isWhite || isMon || isThu) {
          final fireAt = DateTime(dayDate.year, dayDate.month, dayDate.day, 21);
          if (fireAt.isAfter(now)) {
            final modeResult = await _safeZonedSchedule(
              id: 2000 + dayIndex,
              title: _fastingEveTitle(settings.locale),
              body: _fastingEveBody(
                settings.locale,
                isWhiteDay: isWhite,
                isMonday: isMon,
                isThursday: isThu,
                hijriDay: tomorrowHijri.day,
              ),
              fireAt: fireAt,
              notificationDetails: routineDetails,
              scheduleMode: currentScheduleMode,
              payload: 'routine:fasting',
            );
            if (modeResult != null) {
              currentScheduleMode = modeResult;
              scheduledCount++;
            }
          }
        }
      }
    }

    return scheduledCount;
  }

  /// Cancels only rolling prayer/adhkar/fasting alarms (`id < 3000`) while
  /// preserving user-configured daily routine reminders (`id >= 3000`).
  Future<void> _cancelRollingWindowNotifications() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        if (req.id >= 1000 && req.id < 3000) {
          await _plugin.cancel(id: req.id);
        }
      }
    } catch (_) {
      // Fallback if pendingNotificationRequests is unavailable on platform.
      for (var dayIndex = 0; dayIndex < rollingWindowDays; dayIndex++) {
        for (var slot = 0; slot <= 6; slot++) {
          await _plugin.cancel(id: 1000 + dayIndex * 10 + slot);
        }
        await _plugin.cancel(id: 2000 + dayIndex);
      }
    }
  }

  /// Schedules a single alarm safely, skipping timestamps that have elapsed
  /// mid-loop and downgrading to inexact alarms if Android revokes exact alarm
  /// permission. Returns the effective [AndroidScheduleMode] if scheduled.
  Future<AndroidScheduleMode?> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode scheduleMode,
    required String payload,
  }) async {
    final scheduledDate = tz.TZDateTime.from(fireAt, tz.local);
    final minFuture = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(seconds: 2));
    if (!scheduledDate.isAfter(minFuture)) {
      return null;
    }

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: scheduleMode,
        payload: payload,
      );
      return scheduleMode;
    } on PlatformException catch (e) {
      if (scheduleMode == AndroidScheduleMode.exactAllowWhileIdle &&
          (e.code == 'exact_alarms_not_permitted' ||
              (e.message?.contains('exact') ?? false))) {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
        return AndroidScheduleMode.inexactAllowWhileIdle;
      }
      rethrow;
    }
  }

  /// Schedules a daily repeating local reminder for a custom/Sunnah routine.
  Future<void> scheduleRoutineReminder({
    required int routineId,
    required String title,
    required int hour,
    required int minute,
    required String locale,
  }) async {
    if (!_isMobilePlatform) return;
    if (!_initialized) {
      await initialize(registerBackgroundTask: false);
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const routineDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        routineChannelId,
        'Istiqama Routine & Fasting Reminders',
        channelDescription:
            'Optional evening-before Sunnah fast and custom habit reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );

    final reminderLabel = switch (locale) {
      'ar' => 'تذكير الورد اليومي',
      'fr' => 'Rappel de routine Istiqama',
      _ => 'Istiqama Routine Reminder',
    };

    await _plugin.zonedSchedule(
      id: 3000 + routineId,
      title: reminderLabel,
      body: title,
      scheduledDate: scheduled,
      notificationDetails: routineDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'routine:$routineId',
    );
  }

  /// Cancels any scheduled daily reminder for the given [routineId].
  Future<void> cancelRoutineReminder(int routineId) async {
    if (!_isMobilePlatform) return;
    if (!_initialized) {
      await initialize(registerBackgroundTask: false);
    }
    await _plugin.cancel(id: 3000 + routineId);
  }

  /// Checks notification, exact alarm, and battery optimization status.
  Future<NotificationReliabilityStatus> checkReliability() async {
    if (kIsWeb || !Platform.isAndroid) {
      final iosEnabled =
          !kIsWeb &&
          Platform.isIOS &&
          (await Permission.notification.isGranted);
      return NotificationReliabilityStatus(
        notificationsEnabled: kIsWeb || !Platform.isIOS ? true : iosEnabled,
        exactAlarmsAllowed: true,
        batteryOptimizationIgnored: true,
        isPlatformSupported: !kIsWeb && Platform.isIOS,
      );
    }

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final notifEnabled =
        (await androidPlugin?.areNotificationsEnabled()) ??
        await Permission.notification.isGranted;
    final exactAllowed =
        (await androidPlugin?.canScheduleExactNotifications()) ??
        await Permission.scheduleExactAlarm.isGranted;
    final batteryIgnored = await Permission.ignoreBatteryOptimizations.isGranted;

    return NotificationReliabilityStatus(
      notificationsEnabled: notifEnabled,
      exactAlarmsAllowed: exactAllowed,
      batteryOptimizationIgnored: batteryIgnored,
      isPlatformSupported: true,
    );
  }

  Future<bool> requestNotificationPermission() async {
    if (kIsWeb) return true;
    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return (await androidPlugin?.requestNotificationsPermission()) ?? false;
    }
    if (Platform.isIOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return (await iosPlugin?.requestPermissions(
            alert: true,
            sound: true,
          )) ??
          false;
    }
    return true;
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return (await androidPlugin?.requestExactAlarmsPermission()) ?? false;
  }

  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    final status = await Permission.ignoreBatteryOptimizations.request();
    return status.isGranted;
  }

  Future<bool> openSystemAppSettings() => openAppSettings();

  (String, String) _localizedPrayerCopy(
    String locale,
    PrayerType prayer,
    String city,
  ) {
    final name = switch (locale) {
      'ar' => prayer.arabicName,
      'fr' => switch (prayer) {
        PrayerType.fajr => 'Fajr',
        PrayerType.sunrise => 'Chourouk',
        PrayerType.dhuhr => 'Dhuhr',
        PrayerType.asr => 'Asr',
        PrayerType.maghrib => 'Maghrib',
        PrayerType.isha => 'Isha',
      },
      _ => switch (prayer) {
        PrayerType.fajr => 'Fajr',
        PrayerType.sunrise => 'Sunrise',
        PrayerType.dhuhr => 'Dhuhr',
        PrayerType.asr => 'Asr',
        PrayerType.maghrib => 'Maghrib',
        PrayerType.isha => 'Isha',
      },
    };
    return switch (locale) {
      'ar' => ('حان وقت صلاة $name', city),
      'fr' => ("C'est l'heure de $name", city),
      _ => ('Time for $name', city),
    };
  }

  String _adhkarTitle(String locale, {required bool morning}) {
    return switch (locale) {
      'ar' => morning ? 'أذكار الصباح' : 'أذكار المساء',
      'fr' => morning ? 'Adhkar du matin' : 'Adhkar du soir',
      _ => morning ? 'Morning Adhkar' : 'Evening Adhkar',
    };
  }

  String _adhkarBody(String locale, {required bool morning}) {
    return switch (locale) {
      'ar' => morning ? 'ابدأ يومك بذكر الله' : 'اختم نهارك بذكر الله',
      'fr' =>
        morning
            ? "Commencez votre journée par le rappel d'Allah"
            : "Terminez votre après-midi par le rappel d'Allah",
      _ =>
        morning
            ? 'Begin your morning with the remembrance of Allah'
            : 'End your afternoon with the remembrance of Allah',
    };
  }

  String _fastingEveTitle(String locale) {
    return switch (locale) {
      'ar' => 'تذكير صيام التطوع غداً',
      'fr' => 'Rappel de jeûne surérogatoire demain',
      _ => 'Sunnah Fast Tomorrow',
    };
  }

  String _fastingEveBody(
    String locale, {
    required bool isWhiteDay,
    required bool isMonday,
    required bool isThursday,
    required int hijriDay,
  }) {
    if (locale == 'ar') {
      if (isWhiteDay) {
        return 'غداً من الأيام البيض ($hijriDay هـ). لا تنسَ نية الصيام والسحور.';
      }
      return isMonday
          ? 'غداً الإثنين — صيام سنة. تقبل الله طاعتك.'
          : 'غداً الخميس — صيام سنة. تقبل الله طاعتك.';
    }
    if (locale == 'fr') {
      if (isWhiteDay) {
        return 'Demain est un jour blanc ($hijriDay hégirien). Pensez au souhour et à l\'intention.';
      }
      return isMonday
          ? 'Demain est lundi — jeûne surérogatoire.'
          : 'Demain est jeudi — jeûne surérogatoire.';
    }
    if (isWhiteDay) {
      return 'Tomorrow is White Day $hijriDay Hijri. Prepare for Suhoor and intention.';
    }
    return isMonday
        ? 'Tomorrow is Monday — Sunnah fast.'
        : 'Tomorrow is Thursday — Sunnah fast.';
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';

enum ReminderPermissionState { granted, denied, exactAlarmDenied, unavailable }

class ReminderDueNotice {
  const ReminderDueNotice({required this.title, required this.payload});

  final String title;
  final String payload;
}

/// Local notification adapter for Android and foreground browser reminders.
/// Scheduling is intentionally kept behind this service so a future remote
/// reminder source can replace it without changing the domain model.
class ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final List<_ScheduledReminder> _webReminders = [];
  final Set<String> _firedWebReminders = {};
  Timer? _webTimer;
  bool _initialized = false;
  bool _available = false;
  bool _syncing = false;
  bool _syncAgain = false;
  OrganizationSnapshot? _latestSnapshot;
  String? launchPayload;
  String languageCode = 'en';
  ValueChanged<String>? onNotificationTap;
  ValueChanged<ReminderDueNotice>? onInAppReminder;

  bool get isWeb => kIsWeb;
  bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get supportsNotifications => _available;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      timezone_data.initializeTimeZones();
      if (isAndroid) {
        await _configureAndroidTimezone();
      }
      final initialized = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) onNotificationTap?.call(payload);
        },
      );
      _available = initialized == true;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(
              const AndroidNotificationChannel(
                'secondbrain_reminders',
                'Second Brain reminders',
                description: 'Reminders for tasks and events',
                importance: Importance.max,
                playSound: true,
                enableVibration: true,
              ),
            );
      }
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        _available = _available && web != null;
      }
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        launchPayload = launch?.notificationResponse?.payload;
      }
      if (kIsWeb) {
        _webTimer = Timer.periodic(
          const Duration(seconds: 15),
          (_) => unawaited(_deliverDueWebReminders()),
        );
      }
    } catch (error) {
      _available = false;
      debugPrint('Reminder notifications are unavailable: $error');
    }
  }

  Future<void> _configureAndroidTimezone() async {
    try {
      final timezoneName = await const MethodChannel(
        'com.mehdii08.second_brain/device_timezone',
      ).invokeMethod<String>('getLocalTimezone');
      if (timezoneName == null || timezoneName.isEmpty) {
        throw StateError('Android did not return its local timezone.');
      }
      timezone.setLocalLocation(timezone.getLocation(timezoneName));
    } catch (error) {
      // A timezone lookup must not block Android's notification permission
      // request. Keep the current device offset as a safe fallback.
      final now = DateTime.now();
      timezone.setLocalLocation(
        timezone.Location(
          'Local/${now.timeZoneName}',
          [-8640000000000000],
          [0],
          [
            timezone.TimeZone(
              now.timeZoneOffset,
              isDst: false,
              abbreviation: now.timeZoneName,
            ),
          ],
        ),
      );
      debugPrint(
        'Could not load Android timezone; using current offset: $error',
      );
    }
  }

  Future<ReminderPermissionState> permissionState() async {
    if (!_available) return ReminderPermissionState.unavailable;
    try {
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (web == null || !WebFlutterLocalNotificationsPlugin.isSupported) {
          return ReminderPermissionState.unavailable;
        }
        return web.permissionStatus == WebNotificationPermission.granted
            ? ReminderPermissionState.granted
            : ReminderPermissionState.denied;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (android == null) return ReminderPermissionState.unavailable;
        final enabled = await android.areNotificationsEnabled();
        if (enabled != true) return ReminderPermissionState.denied;
        if (await android.canScheduleExactNotifications() == false) {
          return ReminderPermissionState.exactAlarmDenied;
        }
        return ReminderPermissionState.granted;
      }
    } catch (_) {
      return ReminderPermissionState.unavailable;
    }
    return ReminderPermissionState.unavailable;
  }

  /// Called in direct response to the user selecting a reminder.
  Future<ReminderPermissionState> requestPermission() async {
    if (!_available) return ReminderPermissionState.unavailable;
    try {
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (web == null || !WebFlutterLocalNotificationsPlugin.isSupported) {
          return ReminderPermissionState.unavailable;
        }
        final granted = await web.requestNotificationsPermission();
        return granted == true
            ? ReminderPermissionState.granted
            : ReminderPermissionState.denied;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (android == null) return ReminderPermissionState.unavailable;
        final requested = await android.requestNotificationsPermission();
        final enabled = requested ?? await android.areNotificationsEnabled();
        if (enabled != true) return ReminderPermissionState.denied;
        if (await android.canScheduleExactNotifications() == false) {
          final exactGranted = await android.requestExactAlarmsPermission();
          if (exactGranted != true) {
            return ReminderPermissionState.exactAlarmDenied;
          }
        }
        return await permissionState();
      }
    } catch (_) {
      return ReminderPermissionState.unavailable;
    }
    return ReminderPermissionState.unavailable;
  }

  Future<void> openNotificationSettings() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return;
      if (await permissionState() == ReminderPermissionState.exactAlarmDenied) {
        await android.requestExactAlarmsPermission();
      } else {
        await android.openAppNotificationSettings();
      }
    }
  }

  Future<ReminderPermissionState> refreshPermissionAndReschedule() async {
    final state = await permissionState();
    if (state == ReminderPermissionState.granted && _latestSnapshot != null) {
      await synchronize(_latestSnapshot!);
    }
    return state;
  }

  Future<void> synchronize(OrganizationSnapshot snapshot) async {
    if (!_available && !kIsWeb) return;
    _latestSnapshot = snapshot;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncAgain = false;
        final latest = _latestSnapshot;
        if (latest != null) await _synchronizeNow(latest);
      } while (_syncAgain);
    } catch (error) {
      // Notification failures must never block saving or opening local data.
      debugPrint('Could not update Second Brain reminders: $error');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _synchronizeNow(OrganizationSnapshot snapshot) async {
    final candidates = _buildSchedule(snapshot);
    if (kIsWeb) {
      _webReminders
        ..clear()
        ..addAll(candidates);
      await _deliverDueWebReminders();
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.payload?.startsWith('SBREMINDER|') == true) {
        await _plugin.cancel(id: request.id);
      }
    }
    if (await permissionState() != ReminderPermissionState.granted) return;
    final seenIds = <int>{};
    final selected = candidates..sort((a, b) => a.when.compareTo(b.when));
    for (final candidate in selected.take(400)) {
      var id = _stableId(candidate.key);
      while (!seenIds.add(id)) {
        id = (id + 1) & 0x7fffffff;
      }
      await _plugin.zonedSchedule(
        id: id,
        title: candidate.title,
        body: candidate.body,
        scheduledDate: timezone.TZDateTime.from(candidate.when, timezone.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'secondbrain_reminders',
            'Second Brain reminders',
            channelDescription: 'Reminders for tasks and events',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: candidate.payload,
      );
    }
  }

  List<_ScheduledReminder> _buildSchedule(OrganizationSnapshot snapshot) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final through = today.add(const Duration(days: 366));
    final projectNames = {
      for (final project in snapshot.projects)
        if (!project.isArchived) project.id: project.name,
    };
    final allProjects = {for (final p in snapshot.projects) p.id: p};
    final candidates = <_ScheduledReminder>[];

    final activeTasks = snapshot.tasks.where((task) {
      if (task.reminderOffsetsMinutes.isEmpty || task.dueDate == null) {
        return false;
      }
      if (task.status == TaskStatus.done || task.status == TaskStatus.skipped) {
        return false;
      }
      final projectId = task.projectId;
      return projectId == null || allProjects[projectId]?.isArchived != true;
    }).toList();

    final projectTaskIds = activeTasks
        .where((task) => task.parentTaskId == null)
        .map((task) => task.id)
        .toSet();
    for (final occurrence in projectTaskOccurrences(
      tasks: activeTasks.where((task) => task.parentTaskId == null),
      exceptions: snapshot.occurrences,
      from: today,
      through: through,
    )) {
      if (occurrence.status == TaskStatus.done ||
          occurrence.status == TaskStatus.skipped) {
        continue;
      }
      final task = occurrence.series;
      final time = task.dueTime ?? '09:00';
      final projectName = task.projectId == null
          ? (languageCode == 'fa' ? 'صندوق ورودی' : 'Inbox')
          : projectNames[task.projectId] ?? '';
      _addOffsets(
        candidates,
        itemId: task.id,
        kind: 'task',
        occurrenceDate: occurrence.occurrenceDate,
        title: occurrence.title,
        placement: projectName,
        date: occurrence.date,
        time: time,
        offsets: task.reminderOffsetsMinutes,
      );
    }

    // Subtasks cannot repeat, but may have their own date and reminder.
    for (final task in activeTasks.where(
      (task) => task.parentTaskId != null && !projectTaskIds.contains(task.id),
    )) {
      final projectName = task.projectId == null
          ? (languageCode == 'fa' ? 'صندوق ورودی' : 'Inbox')
          : projectNames[task.projectId] ?? '';
      _addOffsets(
        candidates,
        itemId: task.id,
        kind: 'task',
        occurrenceDate: task.dueDate!,
        title: task.title,
        placement: projectName,
        date: task.dueDate!,
        time: task.dueTime ?? '09:00',
        offsets: task.reminderOffsetsMinutes,
      );
    }

    final activeEvents = snapshot.events.where((event) {
      if (event.reminderOffsetsMinutes.isEmpty) return false;
      final projectId = event.projectId;
      return projectId == null || allProjects[projectId]?.isArchived != true;
    }).toList();
    for (final occurrence in projectEventOccurrences(
      events: activeEvents,
      exceptions: snapshot.occurrences,
      from: today,
      through: through,
    )) {
      final event = occurrence.series;
      final projectName = event.projectId == null
          ? (languageCode == 'fa' ? 'صندوق ورودی' : 'Inbox')
          : projectNames[event.projectId] ?? '';
      _addOffsets(
        candidates,
        itemId: event.id,
        kind: 'event',
        occurrenceDate: occurrence.occurrenceDate,
        title: occurrence.title,
        placement: projectName,
        date: occurrence.startDate,
        time: event.allDay ? '09:00' : event.startTime ?? '09:00',
        offsets: event.reminderOffsetsMinutes,
      );
    }
    return candidates
        .where((candidate) => candidate.when.isAfter(now))
        .toList();
  }

  void _addOffsets(
    List<_ScheduledReminder> target, {
    required String itemId,
    required String kind,
    required String occurrenceDate,
    required String title,
    required String placement,
    required String date,
    required String time,
    required List<int> offsets,
  }) {
    final unique = offsets.where((value) => value >= 0).toSet();
    final partsDate = date.split('-').map(int.parse).toList();
    final partsTime = time.split(':').map(int.parse).toList();
    final due = DateTime(
      partsDate[0],
      partsDate[1],
      partsDate[2],
      partsTime[0],
      partsTime[1],
    );
    for (final offset in unique) {
      final key = '$kind|$itemId|$occurrenceDate|$offset';
      final at = due.subtract(Duration(minutes: offset));
      target.add(
        _ScheduledReminder(
          key: key,
          when: at,
          title: title,
          body: '${_dateTimeLabel(at)} · $placement',
          payload: 'SBREMINDER|$kind|$itemId|$occurrenceDate',
        ),
      );
    }
  }

  Future<void> _deliverDueWebReminders() async {
    if (!kIsWeb) return;
    final now = DateTime.now();
    final web = _plugin
        .resolvePlatformSpecificImplementation<
          WebFlutterLocalNotificationsPlugin
        >();
    final isGranted =
        _available &&
        web?.permissionStatus == WebNotificationPermission.granted;
    final due = _webReminders
        .where(
          (reminder) =>
              !reminder.when.isAfter(now) &&
              !_firedWebReminders.contains(reminder.key),
        )
        .toList();
    for (final reminder in due) {
      _firedWebReminders.add(reminder.key);
      if (isGranted) {
        try {
          await _plugin.show(
            id: _stableId(reminder.key),
            title: reminder.title,
            body: reminder.body,
            notificationDetails: const NotificationDetails(
              web: WebNotificationDetails(requireInteraction: true),
            ),
            payload: reminder.payload,
          );
          continue;
        } catch (error) {
          debugPrint('Browser notification could not be shown: $error');
        }
      }
      onInAppReminder?.call(
        ReminderDueNotice(title: reminder.title, payload: reminder.payload),
      );
    }
  }

  String _dateTimeLabel(DateTime value) {
    final local = value.toLocal();
    final date =
        '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  int _stableId(String value) {
    var hash = 0x811c9dc5;
    for (final codeUnit in value.codeUnits) {
      hash = ((hash ^ codeUnit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? math.max(1, value.length) : hash;
  }

  void dispose() {
    _webTimer?.cancel();
  }
}

class _ScheduledReminder {
  const _ScheduledReminder({
    required this.key,
    required this.when,
    required this.title,
    required this.body,
    required this.payload,
  });

  final String key;
  final DateTime when;
  final String title;
  final String body;
  final String payload;
}

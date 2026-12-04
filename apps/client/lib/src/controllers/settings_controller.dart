import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this.repository);

  final SettingsRepository repository;
  String? languageCode;
  String calendarSystem = 'gregorian';
  DateTime? lastBackupAt;

  Future<void> initialize() async {
    languageCode = await repository.loadLanguageCode();
    final backupRepository = repository;
    final calendarRepository = repository;
    final storedCalendarSystem =
        calendarRepository is CalendarSettingsRepository
        ? await (calendarRepository as CalendarSettingsRepository)
              .loadCalendarSystem()
        : null;
    calendarSystem = storedCalendarSystem == 'jalali' ? 'jalali' : 'gregorian';
    lastBackupAt = backupRepository is BackupSettingsRepository
        ? await (backupRepository as BackupSettingsRepository)
              .loadLastBackupAt()
        : null;
    notifyListeners();
  }

  Future<void> setLanguageCode(String? value) async {
    await repository.saveLanguageCode(value);
    languageCode = value;
    notifyListeners();
  }

  Future<void> setCalendarSystem(String value) async {
    if (value != 'gregorian' && value != 'jalali') {
      throw ArgumentError.value(value, 'value', 'Unsupported calendar system');
    }
    final calendarRepository = repository;
    if (calendarRepository is! CalendarSettingsRepository) {
      throw UnsupportedError('Saving calendar settings is not supported.');
    }
    await (calendarRepository as CalendarSettingsRepository).saveCalendarSystem(
      value,
    );
    calendarSystem = value;
    notifyListeners();
  }

  Future<void> setLastBackupAt(DateTime value) async {
    final timestamp = value.toUtc();
    final backupRepository = repository;
    if (backupRepository is! BackupSettingsRepository) {
      throw UnsupportedError('Saving backup dates is not supported.');
    }
    await (backupRepository as BackupSettingsRepository).saveLastBackupAt(
      timestamp,
    );
    lastBackupAt = timestamp;
    notifyListeners();
  }
}

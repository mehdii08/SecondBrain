import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this.repository);

  final SettingsRepository repository;
  String? languageCode;
  String calendarSystem = 'gregorian';
  String themeMode = 'system';
  double textScale = 1;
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
    final appearanceRepository = repository;
    final storedThemeMode = appearanceRepository is AppearanceSettingsRepository
        ? await (appearanceRepository as AppearanceSettingsRepository)
              .loadThemeMode()
        : null;
    themeMode = switch (storedThemeMode) {
      'light' => 'light',
      'dark' => 'dark',
      _ => 'system',
    };
    final storedTextScale = appearanceRepository is AppearanceSettingsRepository
        ? await (appearanceRepository as AppearanceSettingsRepository)
              .loadTextScale()
        : null;
    textScale = _supportedTextScales.contains(storedTextScale)
        ? storedTextScale!
        : 1;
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

  static const _supportedTextScales = [1.0, 1.15, 1.3];

  Future<void> setThemeMode(String value) async {
    if (!const ['system', 'light', 'dark'].contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported theme mode');
    }
    final appearanceRepository = repository;
    if (appearanceRepository is! AppearanceSettingsRepository) {
      throw UnsupportedError('Saving appearance settings is not supported.');
    }
    await (appearanceRepository as AppearanceSettingsRepository).saveThemeMode(
      value,
    );
    themeMode = value;
    notifyListeners();
  }

  Future<void> setTextScale(double value) async {
    if (!_supportedTextScales.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported text scale');
    }
    final appearanceRepository = repository;
    if (appearanceRepository is! AppearanceSettingsRepository) {
      throw UnsupportedError('Saving appearance settings is not supported.');
    }
    await (appearanceRepository as AppearanceSettingsRepository).saveTextScale(
      value,
    );
    textScale = value;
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

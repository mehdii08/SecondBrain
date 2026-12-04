import 'package:sembast/sembast.dart';

abstract class SettingsRepository {
  Future<String?> loadLanguageCode();
  Future<void> saveLanguageCode(String? languageCode);
}

abstract interface class BackupSettingsRepository {
  Future<DateTime?> loadLastBackupAt();
  Future<void> saveLastBackupAt(DateTime dateTime);
}

abstract interface class CalendarSettingsRepository {
  Future<String?> loadCalendarSystem();
  Future<void> saveCalendarSystem(String calendarSystem);
}

abstract interface class AppearanceSettingsRepository {
  Future<String?> loadThemeMode();
  Future<void> saveThemeMode(String themeMode);
  Future<double?> loadTextScale();
  Future<void> saveTextScale(double textScale);
}

class SembastSettingsRepository
    implements
        SettingsRepository,
        BackupSettingsRepository,
        CalendarSettingsRepository,
        AppearanceSettingsRepository {
  SembastSettingsRepository(this.database);

  final Database database;
  final _settings = stringMapStoreFactory.store('settings');

  @override
  Future<String?> loadLanguageCode() async {
    final values = await _settings.record('preferences').get(database);
    return values?['languageCode'] as String?;
  }

  @override
  Future<void> saveLanguageCode(String? languageCode) async {
    final record = _settings.record('preferences');
    final values = await record.get(database) ?? <String, Object?>{};
    await record.put(database, {...values, 'languageCode': languageCode});
  }

  @override
  Future<DateTime?> loadLastBackupAt() async {
    final values = await _settings.record('preferences').get(database);
    final value = values?['lastBackupAt'];
    return value is String ? DateTime.tryParse(value) : null;
  }

  @override
  Future<void> saveLastBackupAt(DateTime dateTime) async {
    final record = _settings.record('preferences');
    final values = await record.get(database) ?? <String, Object?>{};
    await record.put(database, {
      ...values,
      'lastBackupAt': dateTime.toUtc().toIso8601String(),
    });
  }

  @override
  Future<String?> loadCalendarSystem() async {
    final values = await _settings.record('preferences').get(database);
    return values?['calendarSystem'] as String?;
  }

  @override
  Future<void> saveCalendarSystem(String calendarSystem) async {
    final record = _settings.record('preferences');
    final values = await record.get(database) ?? <String, Object?>{};
    await record.put(database, {...values, 'calendarSystem': calendarSystem});
  }

  @override
  Future<String?> loadThemeMode() async {
    final values = await _settings.record('preferences').get(database);
    return values?['themeMode'] as String?;
  }

  @override
  Future<void> saveThemeMode(String themeMode) async {
    final record = _settings.record('preferences');
    final values = await record.get(database) ?? <String, Object?>{};
    await record.put(database, {...values, 'themeMode': themeMode});
  }

  @override
  Future<double?> loadTextScale() async {
    final values = await _settings.record('preferences').get(database);
    final value = values?['textScale'];
    return value is num ? value.toDouble() : null;
  }

  @override
  Future<void> saveTextScale(double textScale) async {
    final record = _settings.record('preferences');
    final values = await record.get(database) ?? <String, Object?>{};
    await record.put(database, {...values, 'textScale': textScale});
  }
}

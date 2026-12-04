import 'package:sembast/sembast.dart';

abstract class SettingsRepository {
  Future<String?> loadLanguageCode();
  Future<void> saveLanguageCode(String? languageCode);
}

abstract interface class BackupSettingsRepository {
  Future<DateTime?> loadLastBackupAt();
  Future<void> saveLastBackupAt(DateTime dateTime);
}

class SembastSettingsRepository
    implements SettingsRepository, BackupSettingsRepository {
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
}

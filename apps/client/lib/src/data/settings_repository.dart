import 'package:sembast/sembast.dart';

abstract class SettingsRepository {
  Future<String?> loadLanguageCode();
  Future<void> saveLanguageCode(String? languageCode);
}

class SembastSettingsRepository implements SettingsRepository {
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
    await _settings.record('preferences').put(database, {
      'languageCode': languageCode,
    });
  }
}

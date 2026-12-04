import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this.repository);

  final SettingsRepository repository;
  String? languageCode;
  DateTime? lastBackupAt;

  Future<void> initialize() async {
    languageCode = await repository.loadLanguageCode();
    final backupRepository = repository;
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

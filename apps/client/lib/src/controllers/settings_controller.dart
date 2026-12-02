import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this.repository);

  final SettingsRepository repository;
  String? languageCode;

  Future<void> initialize() async {
    languageCode = await repository.loadLanguageCode();
    notifyListeners();
  }

  Future<void> setLanguageCode(String? value) async {
    await repository.saveLanguageCode(value);
    languageCode = value;
    notifyListeners();
  }
}

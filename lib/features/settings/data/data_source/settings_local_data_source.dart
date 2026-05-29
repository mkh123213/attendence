import 'package:shared_preferences/shared_preferences.dart';

class SettingsLocalDataSource {
  final SharedPreferences _prefs;

  SettingsLocalDataSource(this._prefs);

  bool getIsDark() => _prefs.getBool('is_dark') ?? true;
  Future<void> setIsDark(bool value) => _prefs.setBool('is_dark', value);

  bool getIsArabic() => _prefs.getBool('is_arabic') ?? false;
  Future<void> setIsArabic(bool value) => _prefs.setBool('is_arabic', value);
}

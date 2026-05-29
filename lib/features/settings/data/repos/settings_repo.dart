import '../data_source/settings_local_data_source.dart';

class SettingsRepo {
  final SettingsLocalDataSource _dataSource;

  SettingsRepo(this._dataSource);

  bool getIsDark() => _dataSource.getIsDark();
  Future<void> setIsDark(bool value) => _dataSource.setIsDark(value);

  bool getIsArabic() => _dataSource.getIsArabic();
  Future<void> setIsArabic(bool value) => _dataSource.setIsArabic(value);
}

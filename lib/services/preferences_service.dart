import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _darkModeKey = 'darkMode';
  static const _profileNameKey = 'profileName';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<bool> loadDarkMode() async =>
      await _preferences.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool enabled) =>
      _preferences.setBool(_darkModeKey, enabled);

  Future<String> loadProfileName() async =>
      await _preferences.getString(_profileNameKey) ?? 'Student';

  Future<void> saveProfileName(String name) =>
      _preferences.setString(_profileNameKey, name.trim());
}

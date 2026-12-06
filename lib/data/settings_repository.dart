import 'package:shared_preferences/shared_preferences.dart';

/// Saved user preferences.
abstract class SettingsRepository {
  /// 'en', 'pt', or null to follow the device language.
  Future<String?> languageCode();

  Future<void> setLanguageCode(String? code);
}

/// Preferences stored on the device with SharedPreferences.
class SharedPrefsSettingsRepository implements SettingsRepository {
  static const _languageKey = 'languageCode';

  @override
  Future<String?> languageCode() async => (await SharedPreferences.getInstance()).getString(_languageKey);

  @override
  Future<void> setLanguageCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    code == null ? await prefs.remove(_languageKey) : await prefs.setString(_languageKey, code);
  }
}

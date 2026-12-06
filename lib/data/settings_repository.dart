/// Saved user preferences.
abstract class SettingsRepository {
  /// 'en', 'pt', or null to follow the device language.
  Future<String?> languageCode();

  Future<void> setLanguageCode(String? code);
}

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_fetch/data/settings_repository.dart';
import 'package:u_fetch/state/settings_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('follows the device until a language is chosen', () async {
    final settings = SettingsController(SharedPrefsSettingsRepository());
    await settings.load();
    expect(settings.locale, isNull);
  });

  test('a chosen language is saved and restored on the next start', () async {
    await SettingsController(SharedPrefsSettingsRepository()).setLanguage('pt');

    final restarted = SettingsController(SharedPrefsSettingsRepository());
    await restarted.load();
    expect(restarted.locale, const Locale('pt'));

    await restarted.setLanguage(null);
    expect(await SharedPrefsSettingsRepository().languageCode(), isNull);
  });

  test('news language follows the interface language', () {
    expect(SettingsController.newsLanguageFor(const Locale('pt', 'BR')), 'pt');
    expect(SettingsController.newsLanguageFor(const Locale('en')), 'en');
    expect(SettingsController.newsLanguageFor(const Locale('fr')), 'en');
  });
}

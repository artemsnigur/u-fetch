import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

/// App language. Until the user picks one, [locale] is null and MaterialApp follows the device
/// language when it is Portuguese or English (English otherwise, the first supported locale).
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  static const supportedLocales = [Locale('en'), Locale('pt')];

  final SettingsRepository _repository;
  String? _languageCode;

  /// Reads the saved choice; called before the first frame so the app starts in the right language.
  Future<void> load() async {
    _languageCode = await _repository.languageCode();
    notifyListeners();
  }

  /// 'en', 'pt', or null when following the device.
  String? get languageCode => _languageCode;

  Locale? get locale => _languageCode == null ? null : Locale(_languageCode!);

  /// Changes the interface language at once and saves it; null goes back to the device language.
  Future<void> setLanguage(String? code) async {
    _languageCode = code;
    notifyListeners();
    await _repository.setLanguageCode(code);
  }

  /// News language for the current interface locale (GNews 'pt' or 'en').
  static String newsLanguageFor(Locale appLocale) => appLocale.languageCode == 'pt' ? 'pt' : 'en';
}

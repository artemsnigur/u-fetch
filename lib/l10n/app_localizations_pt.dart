// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'U-Fetch';

  @override
  String get navHome => 'Início';

  @override
  String get navCategories => 'Categorias';

  @override
  String get navFavourites => 'Favoritos';

  @override
  String get navSettings => 'Definições';

  @override
  String get navSearch => 'Pesquisar';

  @override
  String get newsListTitle => 'Notícias';

  @override
  String get articleDetailsTitle => 'Artigo';

  @override
  String shellPlaceholder(String section) {
    return 'Ecrã de $section';
  }
}

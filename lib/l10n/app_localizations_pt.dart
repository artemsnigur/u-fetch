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

  @override
  String get homeSubtitle => 'Destaques e notícias por categoria';

  @override
  String get featuredNews => 'Em destaque';

  @override
  String get latestNews => 'Últimas notícias';

  @override
  String get refresh => 'Atualizar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get loadingNews => 'A carregar notícias…';

  @override
  String get emptyNewsTitle => 'Nenhum artigo encontrado';

  @override
  String get emptyNewsMessage =>
      'Deslize para baixo ou atualize para procurar notícias.';

  @override
  String get errorNoInternet =>
      'Sem ligação à internet. Verifique a rede e tente novamente.';

  @override
  String get errorTimeout => 'O pedido expirou. Tente novamente.';

  @override
  String get errorQuotaExceeded =>
      'Limite diário de notícias atingido. Tente mais tarde.';

  @override
  String get errorUnauthorized =>
      'A chave da API de notícias está em falta ou é inválida.';

  @override
  String get errorServer =>
      'O serviço de notícias está temporariamente indisponível.';

  @override
  String get errorInvalidResponse =>
      'Resposta inesperada do serviço de notícias.';

  @override
  String get errorUnexpected => 'Ocorreu um erro ao carregar as notícias.';
}

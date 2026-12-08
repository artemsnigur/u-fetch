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

  @override
  String get addToFavourites => 'Guardar nos favoritos';

  @override
  String get removeFromFavourites => 'Remover dos favoritos';

  @override
  String get addedToFavourites => 'Adicionado aos favoritos';

  @override
  String get removedFromFavourites => 'Removido dos favoritos';

  @override
  String get favouriteSaveError =>
      'Não foi possível atualizar os favoritos. Tente novamente.';

  @override
  String get openOriginalArticle => 'Abrir artigo original';

  @override
  String get readFullArticle => 'Ler artigo completo';

  @override
  String get openOriginalError => 'Não foi possível abrir a ligação do artigo.';

  @override
  String get partialContentNotice =>
      'Apenas uma pré-visualização está disponível na fonte. Abra o artigo original para ler o texto completo.';

  @override
  String byAuthor(String author) {
    return 'Por $author';
  }

  @override
  String get emptyFavouritesTitle => 'Sem artigos guardados';

  @override
  String get emptyFavouritesMessage =>
      'Toque na estrela de qualquer artigo para o guardar e ler offline.';

  @override
  String get articleNotFound => 'Artigo indisponível';

  @override
  String get articleNotFoundMessage =>
      'Não foram fornecidos detalhes do artigo.';

  @override
  String get manageCategories => 'Gerir';

  @override
  String get done => 'Concluído';

  @override
  String get addTopic => 'Adicionar tema';

  @override
  String get addTopicTitle => 'Adicionar tema personalizado';

  @override
  String get addTopicHint => 'Palavra-chave (ex.: robótica)';

  @override
  String get topicRequiredError => 'Introduza uma palavra-chave.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get add => 'Adicionar';

  @override
  String get deleteTopic => 'Eliminar tema';

  @override
  String keywordCategorySubtitle(String query) {
    return 'Palavra-chave: $query';
  }

  @override
  String get emptyCategoriesTitle => 'Sem categorias visíveis';

  @override
  String get emptyCategoriesMessage =>
      'Ative categorias em Gerir ou adicione um tema personalizado.';

  @override
  String get categoryUpdateError =>
      'Não foi possível atualizar as categorias. Tente novamente.';

  @override
  String get searchHint => 'Pesquisar notícias por palavra-chave…';

  @override
  String get clearSearch => 'Limpar pesquisa';

  @override
  String get searchLanguageLabel => 'Idioma';

  @override
  String get searchLangAll => 'Todos';

  @override
  String get browseCategories => 'Explorar por categoria';

  @override
  String get searchPromptTitle => 'Pesquisar notícias';

  @override
  String get searchPromptMessage =>
      'Escreva uma palavra-chave acima ou escolha uma categoria.';

  @override
  String get searchNoResultsTitle => 'Sem resultados';

  @override
  String searchNoResultsMessage(String query) {
    return 'Nenhum artigo correspondeu a \"$query\". Tente outra palavra-chave ou idioma.';
  }

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get languageSystem => 'Seguir idioma do dispositivo';

  @override
  String languageSystemSubtitle(String language) {
    return 'Atual: $language';
  }

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get settingsNewsLanguageNote =>
      'Os destaques e categorias seguem o idioma selecionado. Idiomas não suportados usam Inglês.';

  @override
  String get settingsSaveError =>
      'Não foi possível guardar a definição. Tente novamente.';
}

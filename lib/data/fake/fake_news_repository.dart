import '../../models/article.dart';
import '../news_repository.dart';

/// Sample articles for building screens without the GNews key or quota.
/// Searching for "error" throws [NewsErrorKind.noInternet], to try the error state.
class FakeNewsRepository implements NewsRepository {
  FakeNewsRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  @override
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false}) async {
    await Future<void>.delayed(delay);
    return [
      for (final s in _samples)
        if (s.lang == lang && (topic == null || topic == 'general' || s.topic == topic)) s.article,
    ];
  }

  @override
  Future<List<Article>> search(String query, {String? lang, bool refresh = false}) async {
    await Future<void>.delayed(delay);
    final q = query.trim().toLowerCase();
    if (q == 'error') throw const NewsException(NewsErrorKind.noInternet);
    return [
      for (final s in _samples)
        if ((lang == null || s.lang == lang) &&
            '${s.article.title} ${s.article.description} ${s.article.content}'.toLowerCase().contains(q))
          s.article,
    ];
  }
}

class _Sample {
  const _Sample(this.topic, this.lang, this.article);

  final String topic;
  final String lang;
  final Article article;
}

_Sample _sample(int n, String topic, String lang, String title, String description,
    {String? author, bool image = true, bool truncated = true}) {
  final url = 'https://example.com/news/$lang/$n';
  final text = '$description This is sample text for the U-Fetch layout; real articles come from GNews.';
  return _Sample(
    topic,
    lang,
    Article(
      id: Article.idFromUrl(url),
      title: title,
      description: description,
      content: truncated ? '$text ... [${1200 + n * 37} chars]' : text,
      imageUrl: image ? 'https://picsum.photos/seed/ufetch$n/800/450' : null,
      sourceName: lang == 'pt' ? 'Jornal Exemplo' : 'Example Times',
      sourceUrl: 'https://example.com',
      author: author,
      publishedAt: DateTime.utc(2026, 12, 6, 18).subtract(Duration(hours: n * 3)),
      url: url,
    ),
  );
}

final _samples = [
  _sample(1, 'world', 'en', 'Leaders meet to agree on new climate targets',
      'Delegations from forty countries met to discuss emission cuts for the next decade.'),
  _sample(2, 'politics', 'en', 'Parliament debates the new housing law',
      'The politics of housing returned to the centre of the debate as the bill reached a vote.',
      author: 'Jane Doe'),
  _sample(3, 'business', 'en', 'Markets close higher after inflation data',
      'Stocks rose across Europe after inflation slowed for the third month in a row.'),
  _sample(4, 'technology', 'en', 'New phone chips promise longer battery life',
      'Manufacturers say the next generation of processors uses a third less energy.', image: false),
  _sample(5, 'entertainment', 'en', 'Film festival announces this year\'s winners',
      'An independent drama took the main prize at the festival on Saturday night.'),
  _sample(6, 'sports', 'en', 'Late goal decides the derby',
      'A header in the last minute gave the home side the win in a tense derby.', truncated: false),
  _sample(7, 'science', 'en', 'Telescope captures the oldest galaxy yet',
      'Astronomers report light that left its source 13.5 billion years ago.'),
  _sample(8, 'health', 'en', 'Study links short walks to better sleep',
      'Researchers found that ten minutes of walking after dinner improved sleep quality.'),
  _sample(9, 'world', 'pt', 'Cimeira europeia discute energia e segurança',
      'Os chefes de Estado reuniram-se em Bruxelas para discutir o preço da energia.'),
  _sample(10, 'politics', 'pt', 'Orçamento do Estado aprovado na generalidade',
      'A política orçamental dominou o debate parlamentar antes da votação final.', author: 'Ana Silva'),
  _sample(11, 'business', 'pt', 'Exportações portuguesas crescem no terceiro trimestre',
      'As vendas ao exterior subiram impulsionadas pelo setor automóvel e pelo turismo.'),
  _sample(12, 'technology', 'pt', 'Startup de Coimbra lança aplicação de mobilidade',
      'A nova aplicação junta autocarros, bicicletas e trotinetes num só bilhete.'),
  _sample(13, 'entertainment', 'pt', 'Festival de cinema regressa ao centro histórico',
      'Durante uma semana, as praças da cidade recebem sessões ao ar livre.', image: false),
  _sample(14, 'sports', 'pt', 'Académica vence e sobe na classificação',
      'Um golo na segunda parte garantiu os três pontos frente ao líder.'),
  _sample(15, 'science', 'pt', 'Investigadores portugueses descobrem nova espécie marinha',
      'A espécie foi encontrada a mil metros de profundidade ao largo dos Açores.', truncated: false),
  _sample(16, 'health', 'pt', 'Centros de saúde alargam horário no inverno',
      'A medida pretende reduzir a afluência às urgências durante a época da gripe.'),
];

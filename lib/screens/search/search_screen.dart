import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/news_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/news_category.dart';
import '../../routes.dart';
import '../../state/categories_controller.dart';
import '../../widgets/article_card.dart';
import '../../widgets/status_views.dart';

/// Keyword search screen with language filter chips and quick category browsing.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const double _maxContentWidth = 760;

  final _queryController = TextEditingController();
  String? _selectedLang;
  String _lastQuery = '';
  List<Article> _results = const [];
  bool _isLoading = false;
  Object? _error;
  int _requestId = 0;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _runSearch({bool refresh = false}) async {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _lastQuery = '';
        _results = const [];
        _error = null;
        _isLoading = false;
      });
      return;
    }

    final repo = context.read<NewsRepository>();
    final requestId = ++_requestId;
    final queryChanged = query != _lastQuery;

    setState(() {
      _lastQuery = query;
      _isLoading = true;
      if (queryChanged || _results.isEmpty) {
        _results = const [];
        _error = null;
      }
    });

    try {
      final items = await repo.search(
        query,
        lang: _selectedLang,
        refresh: refresh,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = items;
        _error = null;
        _isLoading = false;
      });
    } catch (caught) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        if (_results.isEmpty) _error = caught;
      });
      if (_results.isNotEmpty) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        final message = newsErrorMessage(AppLocalizations.of(context), caught);
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  void _selectLanguage(String? code) {
    if (_selectedLang == code) return;
    setState(() => _selectedLang = code);
    if (_queryController.text.trim().isNotEmpty) {
      _runSearch();
    }
  }

  void _clearSearch() {
    _queryController.clear();
    _requestId++;
    setState(() {
      _lastQuery = '';
      _results = const [];
      _error = null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = _watchCategories(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navSearch),
        bottom: _isLoading && _results.isNotEmpty
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () => _runSearch(refresh: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildControls(context, l10n)),
            const SliverToBoxAdapter(child: Divider(height: 1)),
            ..._buildResultSlivers(context, l10n, categories),
          ],
        ),
      ),
    );
  }

  List<NewsCategory> _watchCategories(BuildContext context) {
    try {
      return context.watch<CategoriesController>().visible;
    } on ProviderNotFoundException {
      return const [];
    }
  }

  Widget _buildControls(BuildContext context, AppLocalizations l10n) {
    final languageOptions = [
      (null, l10n.searchLangAll),
      ('en', l10n.languageEnglish),
      ('pt', l10n.languagePortuguese),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _queryController,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _runSearch(),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_queryController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: l10n.clearSearch,
                          onPressed: _clearSearch,
                        ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        tooltip: l10n.navSearch,
                        onPressed: _runSearch,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.searchLanguageLabel}:',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  for (final (code, label) in languageOptions)
                    ChoiceChip(
                      label: Text(label),
                      selected: _selectedLang == code,
                      onSelected: (_) => _selectLanguage(code),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildResultSlivers(
    BuildContext context,
    AppLocalizations l10n,
    List<NewsCategory> categories,
  ) {
    if (_lastQuery.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _buildPromptAndCategories(context, l10n, categories),
        ),
      ];
    }
    if (_isLoading && _results.isEmpty) {
      return const [
        SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
      ];
    }
    if (_error != null && _results.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(
            error: _error!,
            onRetry: () => _runSearch(refresh: true),
          ),
        ),
      ];
    }
    if (_results.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.search_off,
            title: l10n.searchNoResultsTitle,
            message: l10n.searchNoResultsMessage(_lastQuery),
            onRefresh: () => _runSearch(refresh: true),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        sliver: SliverList.builder(
          itemCount: _results.length,
          itemBuilder: (context, index) {
            final article = _results[index];
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    index == _results.length - 1 ? 0 : 10,
                  ),
                  child: ArticleCard(
                    article: article,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.article,
                      arguments: article,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  Widget _buildPromptAndCategories(
    BuildContext context,
    AppLocalizations l10n,
    List<NewsCategory> categories,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmptyView(
                icon: Icons.search,
                title: l10n.searchPromptTitle,
                message: l10n.searchPromptMessage,
              ),
              if (categories.isNotEmpty) ...[
                const SizedBox(height: 8),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.browseCategories,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in categories)
                      ActionChip(
                        label: Text(category.name(languageCode)),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.newsList,
                          arguments: category,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

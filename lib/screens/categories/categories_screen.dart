import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/news_category.dart';
import '../../routes.dart';
import '../../state/categories_controller.dart';
import '../../widgets/status_views.dart';

/// Categories tab for browsing news themes, toggling visibility, and adding custom keyword topics.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  static const double _maxContentWidth = 760;

  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<CategoriesController>();
    final items = _editing ? controller.all : controller.visible;

    return Column(
      children: [
        _buildToolbar(context, l10n, controller),
        Expanded(
          child: items.isEmpty
              ? EmptyView(
                  icon: Icons.category_outlined,
                  title: l10n.emptyCategoriesTitle,
                  message: l10n.emptyCategoriesMessage,
                )
              : _editing
                  ? _buildManageList(context, l10n, controller, items)
                  : _buildBrowseList(context, l10n, items),
        ),
      ],
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    AppLocalizations l10n,
    CategoriesController controller,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showAddTopicDialog(context, controller),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addTopic),
                ),
                _editing
                    ? FilledButton.tonalIcon(
                        onPressed: () => setState(() => _editing = false),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.done),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => setState(() => _editing = true),
                        icon: const Icon(Icons.tune),
                        label: Text(l10n.manageCategories),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrowseList(
    BuildContext context,
    AppLocalizations l10n,
    List<NewsCategory> items,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 560;
        final rowCount = twoColumns ? (items.length / 2).ceil() : items.length;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: rowCount,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (!twoColumns) {
              return _constrained(
                _CategoryCard(
                  category: items[index],
                  languageCode: languageCode,
                  onTap: () => _openCategory(context, items[index]),
                ),
              );
            }
            final left = items[index * 2];
            final rightIndex = index * 2 + 1;
            final right = rightIndex < items.length ? items[rightIndex] : null;
            return _constrained(
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _CategoryCard(
                        category: left,
                        languageCode: languageCode,
                        onTap: () => _openCategory(context, left),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: right == null
                          ? const SizedBox.shrink()
                          : _CategoryCard(
                              category: right,
                              languageCode: languageCode,
                              onTap: () => _openCategory(context, right),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildManageList(
    BuildContext context,
    AppLocalizations l10n,
    CategoriesController controller,
    List<NewsCategory> items,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final category = items[index];
        final isCustom = category.id.startsWith('custom-');
        return _constrained(
          Card(
            child: ListTile(
              leading: Icon(_iconForCategory(category)),
              title: Text(category.name(languageCode)),
              subtitle: category.query != null
                  ? Text(l10n.keywordCategorySubtitle(category.query!))
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isCustom)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.deleteTopic,
                      onPressed: () => _runAction(
                        context,
                        () => controller.delete(category),
                      ),
                    ),
                  Switch(
                    value: category.visible,
                    onChanged: (visible) => _runAction(
                      context,
                      () => controller.setVisible(category, visible),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _constrained(Widget child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: child,
        ),
      );

  void _openCategory(BuildContext context, NewsCategory category) {
    Navigator.pushNamed(context, AppRoutes.newsList, arguments: category);
  }

  Future<void> _showAddTopicDialog(
    BuildContext context,
    CategoriesController controller,
  ) async {
    final keyword = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTopicDialog(),
    );
    if (keyword == null || keyword.isEmpty || !context.mounted) return;
    await _runAction(context, () => controller.addKeyword(keyword));
  }

  Future<void> _runAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await action();
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.categoryUpdateError)));
    }
  }
}

class _AddTopicDialog extends StatefulWidget {
  const _AddTopicDialog();

  @override
  State<_AddTopicDialog> createState() => _AddTopicDialogState();
}

class _AddTopicDialogState extends State<_AddTopicDialog> {
  final _textController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_textController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.addTopicTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _textController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l10n.addTopicHint),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? l10n.topicRequiredError
              : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.languageCode,
    required this.onTap,
  });

  final NewsCategory category;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconForCategory(category),
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.name(languageCode),
                      style: theme.textTheme.titleMedium,
                    ),
                    if (category.query != null)
                      Text(
                        l10n.keywordCategorySubtitle(category.query!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconForCategory(NewsCategory category) => switch (category.id) {
      'general' => Icons.public,
      'world' => Icons.language,
      'politics' => Icons.account_balance_outlined,
      'business' => Icons.trending_up,
      'technology' => Icons.memory,
      'entertainment' => Icons.movie_outlined,
      'sports' => Icons.sports_soccer,
      'science' => Icons.science_outlined,
      'health' => Icons.health_and_safety_outlined,
      _ => Icons.label_outline,
    };

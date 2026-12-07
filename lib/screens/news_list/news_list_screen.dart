import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/news_category.dart';
import '../../widgets/shell_placeholder.dart';

/// News list screen for a chosen [category] (implemented in U1).
class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key, this.category});

  final NewsCategory? category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final title = category?.name(languageCode) ?? l10n.newsListTitle;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ShellPlaceholder(icon: Icons.newspaper_outlined, section: title),
    );
  }
}

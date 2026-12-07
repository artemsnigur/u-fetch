import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../widgets/shell_placeholder.dart';

/// Article details screen for [article] (implemented in U2).
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, this.article});

  final Article? article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = article?.title ?? l10n.articleDetailsTitle;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ShellPlaceholder(icon: Icons.article_outlined, section: title),
    );
  }
}

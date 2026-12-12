import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/settings_controller.dart';

/// Settings tab for choosing the interface and news language (PT, EN, or device default).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const double _maxContentWidth = 760;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsController>();
    final activeCode = Localizations.localeOf(context).languageCode;
    final activeLanguageName =
        activeCode == 'pt' ? l10n.languagePortuguese : l10n.languageEnglish;
    final theme = Theme.of(context);

    final options = <(String?, String, String?)>[
      (null, l10n.languageSystem, l10n.languageSystemSubtitle(activeLanguageName)),
      ('en', l10n.languageEnglish, null),
      ('pt', l10n.languagePortuguese, null),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.settingsLanguageSection,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: RadioGroup<String?>(
                    groupValue: settings.languageCode,
                    onChanged: (value) => _setLanguage(context, settings, value),
                    child: Column(
                      children: [
                        for (var i = 0; i < options.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          RadioListTile<String?>(
                            value: options[i].$1,
                            title: Text(options[i].$2),
                            subtitle: options[i].$3 == null
                                ? null
                                : Text(options[i].$3!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.translate,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.settingsNewsLanguageNote,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _setLanguage(
    BuildContext context,
    SettingsController settings,
    String? code,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await settings.setLanguage(code);
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.settingsSaveError)));
    }
  }
}

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Centered placeholder content used by screens not yet implemented.
class ShellPlaceholder extends StatelessWidget {
  const ShellPlaceholder({super.key, required this.icon, required this.section});

  final IconData icon;
  final String section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              l10n.shellPlaceholder(section),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

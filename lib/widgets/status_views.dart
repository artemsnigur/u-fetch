import 'package:material_ui/material_ui.dart';

import '../data/news_repository.dart';
import '../l10n/app_localizations.dart';

/// Maps a repository error (typically [NewsException]) to a localized user message.
String newsErrorMessage(AppLocalizations l10n, Object error) {
  if (error is NewsException) {
    return switch (error.kind) {
      NewsErrorKind.noInternet => l10n.errorNoInternet,
      NewsErrorKind.timeout => l10n.errorTimeout,
      NewsErrorKind.quotaExceeded => l10n.errorQuotaExceeded,
      NewsErrorKind.unauthorized => l10n.errorUnauthorized,
      NewsErrorKind.server => l10n.errorServer,
      NewsErrorKind.invalidResponse => l10n.errorInvalidResponse,
    };
  }
  return l10n.errorUnexpected;
}

/// Centered spinner shown while a screen loads its initial data.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = message ?? l10n.loadingNews;
    return _StatusFrame(
      visual: const CircularProgressIndicator(),
      title: label,
    );
  }
}

/// Centered empty-state view when a request succeeds with zero items.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.icon = Icons.newspaper_outlined,
    this.title,
    this.message,
    this.onRefresh,
  });

  final IconData icon;
  final String? title;
  final String? message;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return _StatusFrame(
      visual: ExcludeSemantics(child: Icon(icon, size: 48, color: color)),
      title: title ?? l10n.emptyNewsTitle,
      subtitle: message ?? l10n.emptyNewsMessage,
      action: onRefresh == null
          ? null
          : OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.refresh),
            ),
    );
  }
}

/// Centered error view displaying a localized message and retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: _StatusFrame(
        visual: ExcludeSemantics(
          child: Icon(_iconForError(error), size: 48, color: theme.colorScheme.error),
        ),
        title: newsErrorMessage(l10n, error),
        action: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retry),
        ),
      ),
    );
  }

  IconData _iconForError(Object error) {
    if (error is NewsException) {
      return switch (error.kind) {
        NewsErrorKind.noInternet => Icons.cloud_off_outlined,
        NewsErrorKind.timeout => Icons.hourglass_empty_outlined,
        _ => Icons.error_outline,
      };
    }
    return Icons.error_outline;
  }
}

class _StatusFrame extends StatelessWidget {
  const _StatusFrame({
    required this.visual,
    required this.title,
    this.subtitle,
    this.action,
  });

  final Widget visual;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              visual,
              const SizedBox(height: 16),
              Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: 16),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

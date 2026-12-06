import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../tokens.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusKewajiban status;

  String get _label => switch (status) {
    StatusKewajiban.belumBayar => 'Belum Bayar',
    StatusKewajiban.sebagian => 'Sebagian',
    StatusKewajiban.lunas => 'Lunas',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (background, foreground) = switch (status) {
      StatusKewajiban.lunas => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      StatusKewajiban.sebagian => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      StatusKewajiban.belumBayar => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };

    return Semantics(
      label: 'Status: $_label',
      container: true,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              _label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

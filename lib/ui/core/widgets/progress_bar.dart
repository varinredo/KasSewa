import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../progress.dart';
import '../tokens.dart';

/// Progress linear proporsi terbayar dari total (DESIGN.md §4.1).
///
/// Dipakai di Beranda. Persen diumumkan sebagai
/// `<persen>% terbayar dari <nominal>` (A11Y-14).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.terbayar, required this.total});

  final int terbayar;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progres = hitungProgres(terbayar: terbayar, total: total);
    return Semantics(
      label: '${progres.persen}% terbayar dari ${formatRupiah(total)}',
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: progres.value,
              minHeight: AppSpacing.sm,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${progres.persen}%',
            style: AppTypography.tabularFigures(
              theme.textTheme.labelSmall ?? const TextStyle(),
            ),
          ),
        ],
      ),
    );
  }
}

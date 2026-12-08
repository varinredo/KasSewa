import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../progress.dart';
import '../tokens.dart';

/// Progress melingkar proporsi terbayar dari total (DESIGN.md §4.1).
///
/// Dipakai di detail Tagihan. Persen diumumkan sebagai
/// `<persen>% terbayar dari <nominal>` (A11Y-14).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.terbayar,
    required this.total,
    this.diameter = 64,
  });

  final int terbayar;
  final int total;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progres = hitungProgres(terbayar: terbayar, total: total);
    return Semantics(
      label: '${progres.persen}% terbayar dari ${formatRupiah(total)}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.square(
              dimension: diameter,
              child: CircularProgressIndicator(
                value: progres.value,
                strokeWidth: AppSpacing.sm,
              ),
            ),
            Text(
              '${progres.persen}%',
              style: AppTypography.tabularFigures(
                theme.textTheme.labelSmall ?? const TextStyle(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

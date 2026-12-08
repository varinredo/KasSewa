import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../tokens.dart';

/// Nominal uang tanpa input (DESIGN.md §4.1).
///
/// [label] adalah konteks untuk pembaca layar, mis. `Sisa` sehingga diumumkan
/// sebagai `Sisa Rp 250.000`. [hero] hanya untuk satu nominal per layar.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.label,
    this.hero = false,
    this.textAlign,
  });

  final int amount;
  final String? label;
  final bool hero;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = hero
        ? theme.textTheme.headlineMedium
        : theme.textTheme.bodyMedium;
    final text = Text(
      formatRupiah(amount),
      textAlign: textAlign,
      style: AppTypography.tabularFigures(base ?? const TextStyle()),
    );
    if (label == null) return text;
    return Semantics(
      label: '$label ${formatRupiah(amount)}',
      excludeSemantics: true,
      child: text,
    );
  }
}

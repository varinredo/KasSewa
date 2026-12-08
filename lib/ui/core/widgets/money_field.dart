import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../ribuan_input_formatter.dart';
import '../tokens.dart';

/// Input nominal rupiah (DESIGN.md §4.1, CMP-06).
///
/// Nilai internal integer rupiah, tampilan ribuan, maksimal 9 digit, hanya
/// digit (tempel dinormalisasi), dan validator wajib lebih dari 0.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.helperText,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.enabled = true,
    this.hero = false,
  });

  static const int maxDigits = 9;

  /// Nominal terbesar yang muat di [maxDigits].
  static final int maksNominal = int.parse('9' * maxDigits);

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<int?>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final bool enabled;

  /// Nominal utama form memakai role hero `headlineMedium` (DESIGN.md §3.2).
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      enabled: enabled,
      style: AppTypography.tabularFigures(
        (hero ? theme.textTheme.headlineMedium : theme.textTheme.bodyMedium) ??
            const TextStyle(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: const [RibuanInputFormatter(maxDigits: maxDigits)],
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixText: 'Rp ',
      ),
      validator: validator ?? _validasiWajib,
      onChanged: (text) => onChanged?.call(parseRupiah(text)),
      onSaved: onSaved,
    );
  }

  static String? _validasiWajib(String? value) {
    final nominal = parseRupiah(value ?? '');
    if (nominal == null || nominal <= 0) {
      return 'Nominal harus lebih dari 0.';
    }
    if (nominal > maksNominal) {
      return 'Nominal maksimal 9 digit.';
    }
    return null;
  }
}

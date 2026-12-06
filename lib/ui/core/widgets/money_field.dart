import 'package:material_ui/material_ui.dart';

import '../formatters.dart';
import '../ribuan_input_formatter.dart';
import '../tokens.dart';

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.helperText,
    this.validator,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      style: AppTypography.tabularFigures(
        theme.textTheme.bodyLarge ?? const TextStyle(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: const [RibuanInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixText: 'Rp ',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
      ),
      validator: validator ?? _validasiWajib,
      onChanged: (text) => onChanged?.call(parseRupiah(text)),
    );
  }

  static String? _validasiWajib(String? value) {
    final nominal = parseRupiah(value ?? '');
    if (nominal == null || nominal <= 0) {
      return 'Nominal wajib diisi dan lebih dari 0';
    }
    return null;
  }
}

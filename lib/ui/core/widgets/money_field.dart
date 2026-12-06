import 'package:material_ui/material_ui.dart';

import '../formatters.dart';
import '../ribuan_input_formatter.dart';

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.helperText,
    this.enabled = true,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.autofocus = false,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  final ValueChanged<int?>? onChanged;
  final ValueChanged<int?>? onSaved;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      textInputAction: textInputAction,
      keyboardType: TextInputType.number,
      inputFormatters: const [RibuanInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixText: 'Rp ',
        border: const OutlineInputBorder(),
      ),
      validator: validator ?? _validasiWajib,
      onChanged: (text) => onChanged?.call(parseRupiah(text)),
      onSaved: (text) => onSaved?.call(parseRupiah(text ?? '')),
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

import 'package:flutter/services.dart';

import 'formatters.dart';

class RibuanInputFormatter extends TextInputFormatter {
  const RibuanInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final value = int.tryParse(normalized);
    if (value == null) return oldValue;
    final formatted = formatRibuan(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

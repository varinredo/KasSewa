import 'package:flutter/services.dart';

import 'formatters.dart';

class RibuanInputFormatter extends TextInputFormatter {
  const RibuanInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final value = int.tryParse(normalized);
    if (value == null) return oldValue;
    final formatted = formatRibuan(value);

    final rawCursor = newValue.selection.isValid
        ? newValue.selection.baseOffset.clamp(0, raw.length).toInt()
        : raw.length;
    final digitsBeforeCursor = raw
        .substring(0, rawCursor)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    final droppedLeadingZeros = digits.length - normalized.length;
    final targetDigits = (digitsBeforeCursor - droppedLeadingZeros)
        .clamp(0, normalized.length)
        .toInt();

    var offset = 0;
    var seen = 0;
    while (offset < formatted.length && seen < targetDigits) {
      if (_isDigit(formatted.codeUnitAt(offset))) seen += 1;
      offset += 1;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static bool _isDigit(int codeUnit) => codeUnit >= 0x30 && codeUnit <= 0x39;
}

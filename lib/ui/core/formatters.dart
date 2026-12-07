String formatRibuan(int amount) {
  final negative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final positionFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${negative ? '-' : ''}$buffer';
}

String formatRupiah(int amount) {
  final negative = amount < 0;
  final prefix = negative ? '-Rp ' : 'Rp ';
  return '$prefix${formatRibuan(amount.abs())}';
}

int? parseRupiah(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  final negative = trimmed.startsWith('-');
  final unsigned = negative ? trimmed.substring(1).trimLeft() : trimmed;
  final withoutPrefix = unsigned.replaceFirst(RegExp(r'^[Rr][Pp]\s*'), '');
  final digits = withoutPrefix.replaceAll(RegExp(r'[\s.,]'), '');
  if (digits.isEmpty) return null;

  final value = int.tryParse(digits);
  if (value == null) return null;
  return negative ? -value : value;
}

DateTime tanggalSaja(DateTime date) =>
    DateTime(date.year, date.month, date.day);

String formatJam(int jam, int menit) =>
    '${jam.toString().padLeft(2, '0')}:${menit.toString().padLeft(2, '0')}';

String formatTanggal(DateTime date) {
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final d = DateTime(date.year, date.month, date.day);
  return '${d.day} ${bulan[d.month - 1]} ${d.year}';
}

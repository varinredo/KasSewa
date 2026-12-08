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

const List<String> _bulan = [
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

String formatTanggal(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  return '${d.day} ${_bulan[d.month - 1]} ${d.year}';
}

/// Rentang tanggal sesuai CPY-07: `7–13 Des 2026`, atau
/// `28 Des 2026 – 3 Jan 2027` bila beda bulan/tahun.
String formatRentangTanggal(DateTime mulai, DateTime selesai) {
  final a = DateTime(mulai.year, mulai.month, mulai.day);
  final b = DateTime(selesai.year, selesai.month, selesai.day);
  if (a.year == b.year && a.month == b.month) {
    return '${a.day}–${b.day} ${_bulan[a.month - 1]} ${a.year}';
  }
  return '${formatTanggal(a)} – ${formatTanggal(b)}';
}

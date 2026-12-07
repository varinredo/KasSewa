import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kassewa/ui/core/formatters.dart';
import 'package:kassewa/ui/core/ribuan_input_formatter.dart';

void main() {
  group('formatRibuan', () {
    test('memberi pemisah ribuan tanpa prefix mata uang', () {
      expect(formatRibuan(0), '0');
      expect(formatRibuan(999), '999');
      expect(formatRibuan(1000), '1.000');
      expect(formatRibuan(1234567), '1.234.567');
    });
  });

  group('formatRupiah', () {
    test('memberi prefix Rp dan pemisah ribuan', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(600000), 'Rp 600.000');
      expect(formatRupiah(1234567), 'Rp 1.234.567');
    });

    test('menaruh tanda minus sebelum prefix', () {
      expect(formatRupiah(-2500), '-Rp 2.500');
    });
  });

  group('parseRupiah', () {
    test('mengabaikan pemisah ribuan dan prefix Rp', () {
      expect(parseRupiah('Rp 1.234.567'), 1234567);
      expect(parseRupiah('1.234.567'), 1234567);
      expect(parseRupiah(' 600000 '), 600000);
      expect(parseRupiah('0'), 0);
    });

    test('mengembalikan null untuk input kosong atau bukan angka', () {
      expect(parseRupiah(''), isNull);
      expect(parseRupiah('   '), isNull);
      expect(parseRupiah('abc'), isNull);
      expect(parseRupiah('12a3'), isNull);
    });

    test('melakukan round-trip untuk nominal negatif', () {
      expect(parseRupiah(formatRupiah(-2500)), -2500);
      expect(parseRupiah('-Rp 2.500'), -2500);
    });
  });

  group('formatTanggal', () {
    test('memakai format CPY-06', () {
      expect(formatTanggal(DateTime(2026, 12, 7)), '7 Des 2026');
    });
  });

  group('formatRentangTanggal', () {
    test('memakai satu bulan dan tahun saat sama', () {
      expect(
        formatRentangTanggal(DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
        '7–13 Des 2026',
      );
    });

    test('menulis kedua tanggal saat beda bulan', () {
      expect(
        formatRentangTanggal(DateTime(2026, 12, 28), DateTime(2027, 1, 3)),
        '28 Des 2026 – 3 Jan 2027',
      );
    });
  });

  group('RibuanInputFormatter', () {
    const formatter = RibuanInputFormatter();

    test('mempertahankan posisi kursor saat menyisipkan di tengah', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '1.234.567',
          selection: TextSelection.collapsed(offset: 2),
        ),
        const TextEditingValue(
          text: '12345678',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );

      expect(result.text, '12.345.678');
      expect(result.selection.baseOffset, 2);
    });

    test('menempatkan kursor di akhir saat mengetik di akhir input', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '1.234.567',
          selection: TextSelection.collapsed(offset: 9),
        ),
        const TextEditingValue(
          text: '1.234.5678',
          selection: TextSelection.collapsed(offset: 10),
        ),
      );

      expect(result.text, '12.345.678');
      expect(result.selection.baseOffset, result.text.length);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:kassewa/ui/core/formatters.dart';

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
  });
}

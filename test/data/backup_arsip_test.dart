import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/data/files/backup_arsip.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';

void main() {
  group('arsip backup zip', () {
    final perjanjian = PerjanjianSewa(
      id: 'p1',
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );

    test('round-trip memuat backup.json dan memulihkan file foto', () {
      final backup = BackupData(
        perjanjianAktif: perjanjian,
        pembayaran: [
          Pembayaran(
            id: 'pay1',
            perjanjianId: 'p1',
            tanggalBayar: DateTime(2026, 1, 5),
            nominal: 600000,
            buktiFoto: const ['/lama/bayar.jpg'],
          ),
        ],
        catatanServis: [
          CatatanServis(
            id: 's1',
            tanggalServis: DateTime(2026, 1, 6),
            jenis: 'Ganti oli',
            biaya: 50000,
            buktiFoto: const ['/lama/servis.jpg'],
          ),
        ],
        buktiFoto: const ['/lama/bayar.jpg', '/lama/servis.jpg'],
      );
      final isiFoto = <String, Uint8List>{
        '/lama/bayar.jpg': Uint8List.fromList([1, 2, 3]),
        '/lama/servis.jpg': Uint8List.fromList([4, 5, 6]),
      };

      final bytes = encodeBackupArsip(
        backup,
        bacaFoto: (path) => isiFoto[path],
      );

      final ditempatkan = <String, Uint8List>{};
      final hasil = decodeBackupArsip(
        bytes,
        tempatkanFoto: (namaEntri, data) {
          ditempatkan[namaEntri] = data;
          return '/baru/$namaEntri';
        },
      );

      expect(hasil.backup.perjanjianAktif?.id, 'p1');
      expect(hasil.backup.pembayaran.single.nominal, 600000);
      expect(hasil.backup.pembayaran.single.buktiFoto, [
        '/baru/bukti_foto/bayar.jpg',
      ]);
      expect(hasil.backup.catatanServis.single.id, 's1');
      expect(hasil.backup.catatanServis.single.buktiFoto, [
        '/baru/bukti_foto/servis.jpg',
      ]);
      expect(
        hasil.backup.buktiFoto,
        containsAll([
          '/baru/bukti_foto/bayar.jpg',
          '/baru/bukti_foto/servis.jpg',
        ]),
      );
      expect(ditempatkan['bukti_foto/bayar.jpg'], [1, 2, 3]);
      expect(ditempatkan['bukti_foto/servis.jpg'], [4, 5, 6]);

      // backup.json menyimpan rujukan portabel, bukan path perangkat asal.
      final arsip = ZipDecoder().decodeBytes(bytes);
      final json = utf8.decode(arsip.findFile('backup.json')!.content);
      expect(json, contains('bukti_foto/bayar.jpg'));
      expect(json, isNot(contains('/lama/bayar.jpg')));
    });

    test('backup tanpa foto dan tanpa Servis tetap bisa dipulihkan', () {
      final backup = BackupData(perjanjianAktif: perjanjian);

      final bytes = encodeBackupArsip(
        backup,
        bacaFoto: (_) => fail('tidak ada foto yang perlu dibaca'),
      );
      final hasil = decodeBackupArsip(bytes);

      expect(hasil.backup.perjanjianAktif?.id, 'p1');
      expect(hasil.backup.catatanServis, isEmpty);
      expect(hasil.backup.buktiFoto, isEmpty);
      expect(hasil.foto, isEmpty);
    });

    test('arsip tidak valid ditolak dengan FormatException', () {
      expect(
        () => decodeBackupArsip(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<FormatException>()),
      );

      final tanpaJson = ZipEncoder().encode(
        Archive()..addFile(ArchiveFile.string('lain.txt', 'bukan backup')),
      );
      expect(
        () => decodeBackupArsip(Uint8List.fromList(tanpaJson)),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

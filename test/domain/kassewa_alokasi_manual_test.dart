import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Alokasi manual + kelebihan bayar', () {
    late InMemoryKasSewaRepository repository;
    late FakeClock clock;
    late KasSewaService service;

    setUp(() {
      repository = InMemoryKasSewaRepository();
      clock = FakeClock(DateTime(2026, 1, 15));
      service = KasSewaService(repository: repository, clock: clock);
    });

    Future<String> setup() async {
      final p = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      return p.id;
    }

    test(
      'override manual: alokasi ke periode 2, periode 1 tetap belum bayar',
      () async {
        final pid = await setup();
        await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 16),
          nominal: 600000,
          alokasi: [
            Alokasi(
              id: '',
              pembayaranId: '',
              kewajibanId: '${pid}_p2',
              nominal: 600000,
            ),
          ],
        );

        final ks = await service.ambilKewajiban();
        ks.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
        expect(ks[0].totalDialokasikan, 0);
        expect(ks[0].status, StatusKewajiban.belumBayar);
        expect(ks[1].totalDialokasikan, 600000);
        expect(ks[1].status, StatusKewajiban.lunas);
      },
    );

    test('overpayment dialokasikan ke periode berikutnya membuat periode 4 lebih awal', () async {
      final pid = await setup();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 1200000,
        alokasi: [
          Alokasi(
            id: '',
            pembayaranId: '',
            kewajibanId: '${pid}_p1',
            nominal: 600000,
          ),
          Alokasi(
            id: '',
            pembayaranId: '',
            kewajibanId: '${pid}_p4',
            nominal: 600000,
          ),
        ],
      );

      final ks = await service.ambilKewajiban();
      ks.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
      expect(ks.length, 4);
      expect(ks[3].nomorPeriode, 4);
      expect(ks[3].totalDialokasikan, 600000);
      expect(ks[3].status, StatusKewajiban.lunas);
    });

    test(
      'tanpa alokasi ke periode masa depan, jumlah periode tetap 3',
      () async {
        final pid = await setup();
        await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 16),
          nominal: 600000,
          alokasi: [
            Alokasi(
              id: '',
              pembayaranId: '',
              kewajibanId: '${pid}_p1',
              nominal: 600000,
            ),
          ],
        );

        final ks = await service.ambilKewajiban();
        expect(ks.length, 3);
      },
    );

    test(
      'edit alokasi ke periode berikutnya membuat periode 4 dan status benar',
      () async {
        final pid = await setup();
        final p = await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 16),
          nominal: 600000,
        );
        await service.editPembayaran(
          id: p.id,
          alokasi: [
            Alokasi(
              id: '',
              pembayaranId: p.id,
              kewajibanId: '${pid}_p4',
              nominal: 600000,
            ),
          ],
        );

        final ks = await service.ambilKewajiban();
        ks.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
        expect(ks.length, 4);
        expect(ks[3].nomorPeriode, 4);
        expect(ks[3].totalDialokasikan, 600000);
        expect(ks[3].sisa, 0);
        expect(ks[3].status, StatusKewajiban.lunas);
      },
    );
  });
}

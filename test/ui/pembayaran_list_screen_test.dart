import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_list_screen.dart';

import '../helpers/fakes.dart';

void main() {
  Future<KasSewaService> setupService() async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    return service;
  }

  Future<void> pumpLayar(WidgetTester tester, KasSewaService service) async {
    await tester.pumpWidget(
      MaterialApp(home: PembayaranListScreen(service: service)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'baris expand punya semantik button/expanded dan target 48 (A11Y-13)',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final service = await setupService();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 600000,
      );
      await pumpLayar(tester, service);

      final baris = find
          .ancestor(
            of: find.text('10 Jan 2026'),
            matching: find.byType(InkWell),
          )
          .first;

      expect(tester.getSize(baris).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(baris),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(baris).label,
        startsWith('Detail Pembayaran 10 Jan 2026'),
      );

      await tester.tap(find.text('Detail'));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(baris),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
      );
      semantics.dispose();
    },
  );

  testWidgets('header menampilkan total Pembayaran secara tabular', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 11),
      nominal: 400000,
    );
    await pumpLayar(tester, service);

    expect(find.text('Total dibayar'), findsOneWidget);
    expect(find.text('Rp 1.000.000'), findsOneWidget);
  });

  testWidgets('kartu menampilkan tanggal, nominal, teralokasi, sisa, catatan', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
      catatan: 'Transfer bank',
    );
    await pumpLayar(tester, service);

    expect(find.text('10 Jan 2026'), findsOneWidget);
    expect(find.text('Teralokasi'), findsOneWidget);
    expect(find.text('Sisa'), findsOneWidget);
    expect(find.text('Rp 600.000'), findsWidgets);
    expect(find.text('Rp 0'), findsOneWidget);
    expect(find.text('Catatan: Transfer bank'), findsOneWidget);
  });

  testWidgets('expand/collapse menampilkan rincian Alokasi per Kewajiban', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpLayar(tester, service);

    expect(find.text('Rincian'), findsNothing);

    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Rincian'), findsOneWidget);
    expect(find.text('Periode 1'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Card), matching: find.text('Rp 600.000')),
      findsWidgets,
    );

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Rincian'), findsNothing);
  });

  testWidgets('rincian Alokasi diurutkan menurut nomor Periode', (
    tester,
  ) async {
    final service = await setupService();
    final kewajiban = await service.ambilKewajiban();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 300000,
      alokasi: [
        Alokasi(
          id: 'a2',
          pembayaranId: '',
          kewajibanId: kewajiban[1].id,
          nominal: 100000,
        ),
        Alokasi(
          id: 'a1',
          pembayaranId: '',
          kewajibanId: kewajiban[0].id,
          nominal: 200000,
        ),
      ],
    );
    await pumpLayar(tester, service);

    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();

    final periode1 = tester.getTopLeft(find.text('Periode 1'));
    final periode2 = tester.getTopLeft(find.text('Periode 2'));
    expect(periode1.dy, lessThan(periode2.dy));
  });

  testWidgets('FAB membuka form catat Pembayaran', (tester) async {
    final service = await setupService();
    await pumpLayar(tester, service);

    await tester.tap(find.byTooltip('Catat Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Catat Pembayaran'), findsOneWidget);
  });

  testWidgets('empty state menawarkan CTA Catat Pembayaran', (tester) async {
    final service = await setupService();
    await pumpLayar(tester, service);

    expect(find.text('Belum ada Pembayaran'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Catat Pembayaran'),
      findsOneWidget,
    );
  });

  testWidgets('Edit membuka form dengan nominal dan Alokasi terisi', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
      catatan: 'Transfer bank',
    );
    await pumpLayar(tester, service);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Edit Pembayaran'), findsOneWidget);
    expect(find.text('Transfer bank'), findsOneWidget);

    final fields = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    expect(
      tester.widget<TextFormField>(fields.first).controller!.text,
      '600.000',
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      '600.000',
    );
  });

  testWidgets('Hapus memakai dialog konfirmasi dan menyegarkan daftar', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpLayar(tester, service);

    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Pembayaran?'), findsOneWidget);
    expect(
      find.text(
        'Pembayaran 10 Jan 2026 sebesar Rp 600.000 beserta rinciannya akan dihapus. Tindakan ini tidak dapat dibatalkan.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Pembayaran?'), findsNothing);
    expect(await service.ambilRiwayatPembayaran(), hasLength(1));

    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(await service.ambilRiwayatPembayaran(), isEmpty);
    expect(find.text('Belum ada Pembayaran'), findsOneWidget);
  });

  testWidgets('Bagikan sisa tidak tampil saat seluruh nominal teralokasi', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpLayar(tester, service);

    expect(find.text('Sisa'), findsOneWidget);
    expect(find.text('Rp 0'), findsOneWidget);
    expect(find.text('Bagikan sisa'), findsNothing);
  });

  testWidgets('Bagikan sisa mengalokasikan sisa dan menyegarkan daftar', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 900000,
      alokasi: const [],
    );
    await pumpLayar(tester, service);

    expect(find.text('Rp 900.000'), findsWidgets);
    expect(find.text('Bagikan sisa'), findsOneWidget);
    final jumlahPeriode = (await service.ambilKewajiban()).length;

    await tester.tap(find.text('Bagikan sisa'));
    await tester.pumpAndSettle();

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    expect(tersimpan.sisaBelumDialokasikan, 0);
    expect((await service.ambilKewajiban()).length, jumlahPeriode);
    expect(find.text('Bagikan sisa'), findsNothing);
    expect(find.text('Rp 0'), findsOneWidget);
    expect(find.text('Sisa berhasil dibagikan.'), findsOneWidget);
  });

  testWidgets('Bagikan sisa tanpa Tagihan terbuka tidak mengklaim sukses', (
    tester,
  ) async {
    final service = await setupService();
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 10),
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 1800000,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 11),
      nominal: 100000,
      alokasi: const [],
    );
    await pumpLayar(tester, service);

    await tester.tap(find.text('Bagikan sisa'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada Tagihan terbuka.'), findsOneWidget);
    expect(find.text('Sisa berhasil dibagikan.'), findsNothing);
    expect(find.text('Rp 100.000'), findsWidgets);
  });

  testWidgets('gagal memuat nama Kewajiban bisa dicoba lagi', (tester) async {
    final repo = _GagalKewajibanRepository();
    final service = KasSewaService(
      repository: repo,
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    repo.gagal = true;
    await pumpLayar(tester, service);

    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat nama Kewajiban.'), findsOneWidget);

    repo.gagal = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat nama Kewajiban.'), findsNothing);
    expect(find.text('Periode 1'), findsOneWidget);
  });
}

class _GagalKewajibanRepository extends InMemoryKasSewaRepository {
  bool gagal = false;

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId) {
    if (gagal) throw StateError('gagal memuat Kewajiban');
    return super.ambilKewajibanUntukPerjanjian(perjanjianId);
  }
}

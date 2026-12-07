import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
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

  testWidgets('expand/collapse menampilkan rincian Alokasi per Kewajiban', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpLayar(tester, service);

    expect(find.text('Rincian Alokasi'), findsNothing);

    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Rincian Alokasi'), findsOneWidget);
    expect(find.text('Periode 1'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Card), matching: find.text('Rp 600.000')),
      findsWidgets,
    );

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Rincian Alokasi'), findsNothing);
  });

  testWidgets('kartu menampilkan catatan Pembayaran', (tester) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
      catatan: 'Transfer bank',
    );
    await pumpLayar(tester, service);

    expect(find.text('Catatan: Transfer bank'), findsOneWidget);
  });

  testWidgets('FAB membuka form catat Pembayaran', (tester) async {
    final service = await setupService();
    await pumpLayar(tester, service);

    await tester.tap(find.byTooltip('Catat Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Catat Pembayaran'), findsOneWidget);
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

  testWidgets('Alokasikan sisa tidak tampil saat seluruh nominal teralokasi', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpLayar(tester, service);

    expect(find.text('Sisa: Rp 0'), findsOneWidget);
    expect(find.text('Alokasikan sisa'), findsNothing);
  });

  testWidgets('Alokasikan sisa mengalokasikan sisa dan menyegarkan daftar', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 900000,
      alokasi: const [],
    );
    await pumpLayar(tester, service);

    expect(find.text('Sisa: Rp 900.000'), findsOneWidget);
    expect(find.text('Alokasikan sisa'), findsOneWidget);
    await tester.tap(find.text('Alokasikan sisa'));
    await tester.pumpAndSettle();

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    expect(tersimpan.sisaBelumDialokasikan, 0);
    expect(find.text('Alokasikan sisa'), findsNothing);
    expect(find.text('Sisa: Rp 0'), findsOneWidget);
    expect(find.text('Teralokasi: Rp 900.000'), findsOneWidget);
  });

  testWidgets(
    'Alokasikan sisa tanpa Kewajiban terbuka tidak mengklaim sukses',
    (tester) async {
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

      await tester.tap(find.text('Alokasikan sisa'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tidak ada Kewajiban terbuka untuk dialokasikan.'),
        findsOneWidget,
      );
      expect(find.text('Sisa Pembayaran berhasil dialokasikan'), findsNothing);
      expect(find.text('Sisa: Rp 100.000'), findsOneWidget);
    },
  );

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

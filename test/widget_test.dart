import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('menampilkan setup state saat belum ada Perjanjian Sewa', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada Perjanjian Sewa'), findsOneWidget);
    expect(find.text('Buat Perjanjian Sewa'), findsOneWidget);
  });

  testWidgets('menampilkan kewajiban periode berjalan dan tunggakan', (
    WidgetTester tester,
  ) async {
    final repo = InMemoryKasSewaRepository();
    final service = KasSewaService(
      repository: repo,
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode berjalan'), findsOneWidget);
    expect(find.textContaining('21 Jan 2026'), findsWidgets);
    expect(find.textContaining('Rp 600.000'), findsWidgets);
    expect(find.textContaining('Belum Bayar'), findsOneWidget);
    expect(find.textContaining('Rp 1.200.000'), findsOneWidget);
  });

  testWidgets('bottom navigation menampilkan lima tab dan berpindah layar', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    final navigationBar = find.byType(NavigationBar);
    expect(navigationBar, findsOneWidget);
    for (final label in [
      'Beranda',
      'Tagihan',
      'Pembayaran',
      'Servis',
      'Pengaturan',
    ]) {
      expect(
        find.descendant(of: navigationBar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.widgetWithText(AppBar, 'KasSewa'), findsOneWidget);

    await _ketukTab(tester, 'Tagihan');
    expect(find.widgetWithText(AppBar, 'Tagihan'), findsOneWidget);

    await _ketukTab(tester, 'Pembayaran');
    expect(find.widgetWithText(AppBar, 'Pembayaran'), findsOneWidget);

    await _ketukTab(tester, 'Servis');
    expect(find.widgetWithText(AppBar, 'Servis'), findsOneWidget);

    await _ketukTab(tester, 'Pengaturan');
    expect(find.widgetWithText(AppBar, 'Pengaturan'), findsOneWidget);

    await _ketukTab(tester, 'Beranda');
    expect(find.widgetWithText(AppBar, 'KasSewa'), findsOneWidget);
  });

  testWidgets('tab yang dipilih memuat ulang data', (
    WidgetTester tester,
  ) async {
    final repo = _CountingRepository();
    final service = KasSewaService(
      repository: repo,
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    final pembacaanAwal = repo.pembacaanPembayaran;
    await _ketukTab(tester, 'Pembayaran');
    // Shell juga membaca dashboard untuk badge, jadi hitung pertambahan.
    expect(repo.pembacaanPembayaran, greaterThan(pembacaanAwal));
    expect(find.text('Belum ada Pembayaran'), findsOneWidget);

    await _ketukTab(tester, 'Tagihan');
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );

    final sebelumKembali = repo.pembacaanPembayaran;
    await _ketukTab(tester, 'Pembayaran');
    expect(repo.pembacaanPembayaran, greaterThan(sebelumKembali));
    expect(find.textContaining('Rp 600.000'), findsWidgets);
    expect(find.text('Belum ada Pembayaran'), findsNothing);

    final sebelumPilihUlang = repo.pembacaanPembayaran;
    await _ketukTab(tester, 'Pembayaran');
    expect(repo.pembacaanPembayaran, greaterThan(sebelumPilihUlang));
  });

  testWidgets('hapus Pembayaran meminta konfirmasi', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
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

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await _ketukTab(tester, 'Pembayaran');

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

  testWidgets('menampilkan Beranda nonaktif tanpa CTA setup', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 10),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Perjanjian Sewa Nonaktif'), findsOneWidget);
    expect(find.text('Riwayat Kewajiban'), findsOneWidget);
    expect(find.text('Riwayat Pembayaran'), findsOneWidget);
    expect(find.text('Buat Perjanjian Sewa'), findsNothing);
  });
}

Future<void> _ketukTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

class _CountingRepository extends InMemoryKasSewaRepository {
  int pembacaanPembayaran = 0;

  @override
  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(String perjanjianId) {
    pembacaanPembayaran += 1;
    return super.ambilPembayaranUntukPerjanjian(perjanjianId);
  }
}

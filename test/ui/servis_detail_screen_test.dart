import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/servis/servis_detail_screen.dart';
import 'package:kassewa/ui/features/servis/servis_screen.dart';

import '../helpers/fakes.dart';

void main() {
  Future<KasSewaService> buatService() async {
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

  Future<void> pumpServis(WidgetTester tester, KasSewaService service) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: ServisScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> bukaDetail(WidgetTester tester) async {
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
  }

  Finder dalamDetail(Finder matching) =>
      find.descendant(of: find.byType(ServisDetailScreen), matching: matching);

  testWidgets(
    'Detail Servis menampilkan semua field, foto, dan Tagihan terkait',
    (tester) async {
      final service = await buatService();
      final kewajiban = (await service.ambilKewajiban()).first;
      await service.tambahCatatanServis(
        tanggalServis: DateTime(2026, 1, 10),
        jenis: 'Ganti oli',
        biaya: 100000,
        keterangan: 'Oli mesin diganti',
        buktiFoto: const ['/tmp/foto-1.jpg'],
        kewajiban: kewajiban,
      );

      await pumpServis(tester, service);
      await bukaDetail(tester);

      expect(find.widgetWithText(AppBar, 'Detail Servis'), findsOneWidget);
      expect(dalamDetail(find.text('Ganti oli')), findsOneWidget);
      expect(
        dalamDetail(find.text('10 Jan 2026 · Rp 100.000')),
        findsOneWidget,
      );
      expect(dalamDetail(find.text('Keterangan')), findsOneWidget);
      expect(dalamDetail(find.text('Oli mesin diganti')), findsOneWidget);
      expect(dalamDetail(find.text('Foto')), findsOneWidget);
      expect(dalamDetail(find.byType(Image)), findsOneWidget);
      expect(dalamDetail(find.text('Tagihan terkait')), findsOneWidget);
      expect(dalamDetail(find.text('Periode 1')), findsOneWidget);
      expect(dalamDetail(find.text('Rp 100.000')), findsOneWidget);
      expect(dalamDetail(find.text('Edit')), findsOneWidget);
      expect(dalamDetail(find.text('Hapus')), findsOneWidget);
    },
  );

  testWidgets('Detail tanpa foto dan Tagihan menyembunyikan section', (
    tester,
  ) async {
    final service = await buatService();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Cuci mobil',
      biaya: 50000,
    );

    await pumpServis(tester, service);
    await bukaDetail(tester);

    expect(dalamDetail(find.text('Foto')), findsNothing);
    expect(dalamDetail(find.text('Tagihan terkait')), findsNothing);
    expect(dalamDetail(find.text('Keterangan')), findsNothing);
  });

  testWidgets('Edit biaya Servis memperbarui Penyesuaian terkait', (
    tester,
  ) async {
    final service = await buatService();
    final kewajiban = (await service.ambilKewajiban()).first;
    final catatan = await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 100000,
      kewajiban: kewajiban,
    );

    await pumpServis(tester, service);
    await bukaDetail(tester);

    await tester.tap(dalamDetail(find.text('Edit')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Edit Servis'), findsOneWidget);
    final biayaField = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    expect(
      tester.widget<TextFormField>(biayaField).controller!.text,
      '100.000',
    );

    await tester.enterText(biayaField, '250000');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Servis'));
    await tester.pumpAndSettle();

    expect(dalamDetail(find.text('10 Jan 2026 · Rp 250.000')), findsOneWidget);

    final p = (await service.ambilPenyesuaian(kewajibanId: kewajiban.id))
        .single;
    expect(p.servisId, catatan.id);
    expect(p.nominal, 250000);
    expect(p.tanggalPenyesuaian, DateTime(2026, 1, 10));
  });

  testWidgets('Hapus Servis memakai konfirmasi Penyesuaian dan status', (
    tester,
  ) async {
    final service = await buatService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 8),
      nominal: 600000,
    );
    final kewajiban = (await service.ambilKewajiban()).first;
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 100000,
      kewajiban: kewajiban,
    );

    await pumpServis(tester, service);
    await bukaDetail(tester);

    await tester.tap(dalamDetail(find.text('Hapus')));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Servis?'), findsOneWidget);
    expect(find.textContaining('Penyesuaian terkait'), findsOneWidget);
    expect(find.textContaining('Status Tagihan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.byType(ServisDetailScreen), findsNothing);
    expect(find.text('Servis dihapus.'), findsOneWidget);
    expect(await service.ambilRiwayatServis(), isEmpty);

    final k = (await service.ambilKewajiban()).first;
    expect(k.status, StatusKewajiban.lunas);
    expect(k.totalJatuhTempo, 600000);
  });

  testWidgets('Konfirmasi hapus menyebut Tagihan Lunas bisa terbuka lagi', (
    tester,
  ) async {
    final service = await buatService();
    final kewajiban = (await service.ambilKewajiban()).first;
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 100000,
      kewajiban: kewajiban,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 12),
      nominal: 700000,
    );

    await pumpServis(tester, service);
    await bukaDetail(tester);

    await tester.tap(dalamDetail(find.text('Hapus')));
    await tester.pumpAndSettle();

    expect(find.textContaining('sudah Lunas'), findsOneWidget);
    expect(find.textContaining('Sebagian atau Belum Bayar'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(ServisDetailScreen), findsOneWidget);
  });

  testWidgets('Saat Sewa nonaktif Servis read-only', (tester) async {
    final service = await buatService();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 100000,
    );
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 15),
    );

    await pumpServis(tester, service);

    expect(find.byTooltip('Catat Servis'), findsNothing);

    await bukaDetail(tester);
    expect(dalamDetail(find.text('Edit')), findsNothing);
    expect(dalamDetail(find.text('Hapus')), findsNothing);
    expect(dalamDetail(find.text('Ganti oli')), findsOneWidget);
  });

  testWidgets(
    'Saat Sewa nonaktif tanpa Servis, CTA Catat Servis disembunyikan',
    (tester) async {
      final service = await buatService();
      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 15),
      );

      await pumpServis(tester, service);

      expect(find.byTooltip('Catat Servis'), findsNothing);
      expect(find.text('Belum ada Servis'), findsOneWidget);
      expect(find.text('Catat Servis'), findsNothing);
    },
  );
}

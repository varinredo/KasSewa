import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/domain/services/foto_bukti_gateway.dart';
import 'package:kassewa/ui/core/widgets/confirm_dialog.dart';
import 'package:kassewa/ui/core/widgets/filter_chip.dart' as ui;
import 'package:kassewa/ui/core/widgets/foto_bukti_field.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/core/widgets/money_text.dart';
import 'package:kassewa/ui/core/widgets/progress_ring.dart';
import 'package:kassewa/ui/core/widgets/status_chip.dart';
import 'package:kassewa/ui/features/kewajiban/kewajiban_list_screen.dart';
import 'package:kassewa/ui/features/kewajiban/penyesuaian_dialog.dart';

import '../helpers/fakes.dart';

class _FakeFotoBuktiGateway implements FotoBuktiGateway {
  final List<SumberFoto> diambil = [];
  final List<String> dihapus = [];
  String? hasil;

  @override
  Future<String?> ambil(SumberFoto sumber) async {
    diambil.add(sumber);
    return hasil;
  }

  @override
  Future<void> hapus(String path) async {
    dihapus.add(path);
  }

  @override
  Future<void> bersihkanTidakTerpakai(Set<String> referenced) async {}
}

void main() {
  Finder moneyText(int amount) =>
      find.byWidgetPredicate((w) => w is MoneyText && w.amount == amount);

  Finder fieldNominalPenyesuaian() => find.descendant(
    of: find.byType(MoneyField),
    matching: find.byType(TextFormField),
  );

  Finder tombolDialog(String label) => find.descendant(
    of: find.byType(PenyesuaianDialog),
    matching: find.widgetWithText(FilledButton, label),
  );

  Future<void> isiPenyesuaian(
    WidgetTester tester, {
    required String nominal,
    required String alasan,
    String? catatan,
  }) async {
    await tester.enterText(fieldNominalPenyesuaian(), nominal);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alasan'),
      alasan,
    );
    if (catatan != null) {
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Catatan (opsional)'),
        catatan,
      );
    }
  }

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

  Future<void> pumpScreen(
    WidgetTester tester,
    KasSewaService service, {
    FotoBuktiGateway? fotoGateway,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KewajibanListScreen(service: service, fotoGateway: fotoGateway),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('header Total sisa menjumlah seluruh Tagihan', (tester) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    expect(find.text('Total sisa'), findsOneWidget);
    expect(moneyText(1800000), findsOneWidget);

    await tester.tap(find.widgetWithText(ui.FilterChip, 'Lunas'));
    await tester.pumpAndSettle();
    // Header tetap total seluruh Tagihan, bukan hasil filter.
    expect(moneyText(1800000), findsOneWidget);
  });

  testWidgets('filter menyaring Tagihan dan reset mengembalikan daftar', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    await pumpScreen(tester, service);

    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsOneWidget);

    await tester.tap(find.widgetWithText(ui.FilterChip, 'Belum Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Periode 1'), findsNothing);
    expect(find.text('Periode 2'), findsOneWidget);

    await tester.tap(find.widgetWithText(ui.FilterChip, 'Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsNothing);
  });

  testWidgets('filter kosong menampilkan pesan dan Reset filter', (
    tester,
  ) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    await tester.tap(find.widgetWithText(ui.FilterChip, 'Lunas'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada Tagihan untuk filter ini.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Reset filter'), findsOneWidget);
    expect(find.text('Periode 1'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Reset filter'));
    await tester.pumpAndSettle();

    expect(find.text('Periode 1'), findsOneWidget);
    expect(
      tester
          .widget<ui.FilterChip>(find.widgetWithText(ui.FilterChip, 'Semua'))
          .selected,
      isTrue,
    );
  });

  testWidgets('kartu memuat Periode, status, rentang, JT, Nominal, dan Sisa', (
    tester,
  ) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, 'Belum Bayar'), findsWidgets);
    expect(find.text('1–7 Jan 2026'), findsOneWidget);
    expect(find.text('Jatuh tempo 7 Jan 2026'), findsOneWidget);
    expect(find.text('Nominal'), findsWidgets);
    expect(find.text('Sisa'), findsWidgets);
    expect(moneyText(600000), findsWidgets);
  });

  testWidgets(
    'baris expand mengumumkan Detail Periode N dengan state expanded (A11Y-13)',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final service = await setupService();
      await pumpScreen(tester, service);

      Finder barisExpand() => find
          .ancestor(of: find.text('Periode 1'), matching: find.byType(InkWell))
          .first;

      expect(tester.getSize(barisExpand()).height, greaterThanOrEqualTo(48));

      expect(
        tester.getSemantics(barisExpand()),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(barisExpand()).label,
        startsWith('Detail Periode 1'),
      );

      await tester.tap(find.text('Detail').first);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(barisExpand()),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
      );
      semantics.dispose();
    },
  );

  testWidgets('expand/collapse menampilkan Penyesuaian', (tester) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    await service.tambahPenyesuaian(
      kewajiban: ks.first,
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'Diskon test',
      catatan: 'Catatan diskon',
    );

    await pumpScreen(tester, service);

    expect(find.text('Diskon test'), findsNothing);

    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon test'), findsOneWidget);
    expect(find.text('Catatan diskon'), findsOneWidget);
    expect(find.text('Potongan'), findsOneWidget);
    expect(moneyText(50000), findsOneWidget);
    expect(find.byTooltip('Edit Penyesuaian'), findsOneWidget);
    expect(find.byTooltip('Hapus Penyesuaian'), findsOneWidget);
    // DESIGN §4.1: ProgressRing ada di detail Tagihan.
    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.terbayar, 0);
    expect(ring.total, 550000);

    await tester.tap(find.text('Tutup').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon test'), findsNothing);
  });

  testWidgets('Tagihan tanpa Penyesuaian bisa dibuka tanpa error', (
    tester,
  ) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada Penyesuaian'), findsOneWidget);
  });

  testWidgets('validasi Penyesuaian tampil inline di dialog', (tester) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();

    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Nominal harus lebih dari 0.'), findsOneWidget);
    expect(find.text('Alasan wajib diisi.'), findsOneWidget);
    expect(find.byType(PenyesuaianDialog), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(PenyesuaianDialog), findsNothing);
  });

  testWidgets('Potongan dibatasi total Tagihan', (tester) async {
    final service = await setupService();
    await pumpScreen(tester, service);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();
    await isiPenyesuaian(tester, nominal: '700000', alasan: 'Diskon besar');
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Potongan melebihi total Tagihan.'), findsOneWidget);
    expect(find.byType(PenyesuaianDialog), findsOneWidget);

    final k = (await service.ambilKewajiban()).first;
    expect(await service.ambilPenyesuaian(kewajibanId: k.id), isEmpty);
  });

  testWidgets('tambah Penyesuaian Potongan memperbarui total dan status', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 8),
      nominal: 550000,
    );
    final ks = await service.ambilKewajiban();

    await pumpScreen(tester, service);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();

    await isiPenyesuaian(tester, nominal: '50000', alasan: 'Diskon');
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(StatusChip, 'Lunas'), findsWidgets);
    expect(find.text('Diskon'), findsOneWidget);
    expect(moneyText(1200000), findsOneWidget);

    final tersimpan = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
    expect(tersimpan.single.tipe, TipePenyesuaian.potongan);
    expect(tersimpan.single.nominal, 50000);
    expect(tersimpan.single.alasan, 'Diskon');
  });

  testWidgets('tambah Penyesuaian Biaya tambahan dengan catatan', (
    tester,
  ) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();

    await pumpScreen(tester, service);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Biaya tambahan'));
    await tester.pump();
    await isiPenyesuaian(
      tester,
      nominal: '25000',
      alasan: 'Denda',
      catatan: 'Telat 2 hari',
    );
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(moneyText(625000), findsWidgets);
    expect(find.text('Denda'), findsOneWidget);
    expect(find.text('Telat 2 hari'), findsOneWidget);
    expect(moneyText(1825000), findsOneWidget);

    final tersimpan = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
    expect(tersimpan.single.tipe, TipePenyesuaian.biayaTambahan);
    expect(tersimpan.single.nominal, 25000);
    expect(tersimpan.single.catatan, 'Telat 2 hari');
  });

  testWidgets('edit Penyesuaian terisi nilai lama dan menyimpan perubahan', (
    tester,
  ) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    final awal = await service.tambahPenyesuaian(
      kewajiban: ks.first,
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'Diskon awal',
      catatan: 'Catatan lama',
    );

    await pumpScreen(tester, service);
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Penyesuaian'));
    await tester.pumpAndSettle();

    final nominalField = fieldNominalPenyesuaian();
    expect(
      tester.widget<TextFormField>(nominalField).controller!.text,
      '50.000',
    );
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Alasan'))
          .controller!
          .text,
      'Diskon awal',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Catatan (opsional)'),
          )
          .controller!
          .text,
      'Catatan lama',
    );

    await isiPenyesuaian(tester, nominal: '40000', alasan: 'Diskon revisi');
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Diskon revisi'), findsOneWidget);

    final tersimpan = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
    expect(tersimpan.single.id, awal.id);
    expect(tersimpan.single.alasan, 'Diskon revisi');
    expect(tersimpan.single.nominal, 40000);
  });

  testWidgets('hapus Penyesuaian memakai dialog konfirmasi', (tester) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    await service.tambahPenyesuaian(
      kewajiban: ks.first,
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'Diskon awal',
    );

    await pumpScreen(tester, service);
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon awal'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus Penyesuaian'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Penyesuaian?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Diskon awal'), findsOneWidget);
    expect(
      await service.ambilPenyesuaian(kewajibanId: ks.first.id),
      hasLength(1),
    );

    await tester.tap(find.byTooltip('Hapus Penyesuaian'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Diskon awal'), findsNothing);
    expect(find.text('Belum ada Penyesuaian'), findsOneWidget);
    expect(await service.ambilPenyesuaian(kewajibanId: ks.first.id), isEmpty);
  });

  testWidgets('Tagihan Lunas meminta konfirmasi dan status bisa terbuka lagi', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 8),
      nominal: 600000,
    );
    await pumpScreen(tester, service);
    expect(find.widgetWithText(StatusChip, 'Lunas'), findsWidgets);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biaya tambahan'));
    await tester.pump();
    await isiPenyesuaian(tester, nominal: '25000', alasan: 'Denda');
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('dapat membukanya kembali'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(ConfirmDialog),
        matching: find.widgetWithText(TextButton, 'Batal'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PenyesuaianDialog), findsOneWidget);

    final k = (await service.ambilKewajiban()).first;
    expect(await service.ambilPenyesuaian(kewajibanId: k.id), isEmpty);

    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ConfirmDialog),
        matching: find.widgetWithText(FilledButton, 'Simpan'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PenyesuaianDialog), findsNothing);
    expect(find.widgetWithText(StatusChip, 'Sebagian'), findsOneWidget);
  });

  testWidgets('Penyesuaian dari Servis tidak bisa diedit/dihapus di Tagihan', (
    tester,
  ) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 100000,
      kewajiban: ks.first,
    );

    await pumpScreen(tester, service);
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();

    expect(find.text('Servis: Ganti oli'), findsOneWidget);
    expect(find.byTooltip('Edit Penyesuaian'), findsNothing);
    expect(find.byTooltip('Hapus Penyesuaian'), findsNothing);
  });

  testWidgets('aksi Penyesuaian disembunyikan saat Sewa Nonaktif', (
    tester,
  ) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    await service.tambahPenyesuaian(
      kewajiban: ks.first,
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'Diskon awal',
    );
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 15),
    );

    await pumpScreen(tester, service);

    expect(find.text('Sesuaikan'), findsNothing);
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon awal'), findsOneWidget);
    expect(find.byTooltip('Edit Penyesuaian'), findsNothing);
    expect(find.byTooltip('Hapus Penyesuaian'), findsNothing);
  });

  testWidgets('dialog Penyesuaian memakai FotoBuktiField maks 3', (
    tester,
  ) async {
    final service = await setupService();
    final gateway = _FakeFotoBuktiGateway()..hasil = '/tmp/bukti-1.png';
    await pumpScreen(tester, service, fotoGateway: gateway);

    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();

    final field = tester.widget<FotoBuktiField>(find.byType(FotoBuktiField));
    expect(field.maxFotos, 3);

    await tester.ensureVisible(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();
    expect(gateway.diambil, [SumberFoto.galeri]);
    expect(find.byTooltip('Hapus foto 1'), findsOneWidget);

    await isiPenyesuaian(tester, nominal: '50000', alasan: 'Servis AC');
    await tester.tap(tombolDialog('Simpan'));
    await tester.pumpAndSettle();

    final k = (await service.ambilKewajiban()).first;
    final tersimpan = await service.ambilPenyesuaian(kewajibanId: k.id);
    expect(tersimpan.single.buktiFoto, ['/tmp/bukti-1.png']);
  });
}

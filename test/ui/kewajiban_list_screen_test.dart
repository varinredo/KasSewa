import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/core/widgets/status_chip.dart';
import 'package:kassewa/ui/features/kewajiban/kewajiban_list_screen.dart';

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

  testWidgets('filter chips menyaring daftar Kewajiban', (tester) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsOneWidget);
    expect(find.text('Periode 3'), findsOneWidget);

    await tester.tap(find.text('Belum Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Periode 1'), findsNothing);
    expect(find.text('Periode 2'), findsOneWidget);
    expect(find.text('Periode 3'), findsOneWidget);

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsNothing);

    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsOneWidget);
    expect(find.text('Periode 3'), findsOneWidget);
  });

  testWidgets('expand/collapse menampilkan Penyesuaian', (tester) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();
    await service.tambahPenyesuaian(
      kewajiban: ks.first,
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'Diskon test',
    );

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Diskon test'), findsNothing);

    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon test'), findsOneWidget);
    expect(find.text('Potongan'), findsOneWidget);

    await tester.tap(find.text('Tutup').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskon test'), findsNothing);
  });

  testWidgets('Kewajiban tanpa Penyesuaian bisa dibuka tanpa error', (
    tester,
  ) async {
    final service = await setupService();
    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada Penyesuaian'), findsOneWidget);
  });

  testWidgets('validasi Penyesuaian tampil inline di dialog', (tester) async {
    final service = await setupService();
    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Penyesuaian').first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Nominal wajib diisi dan lebih dari 0'), findsOneWidget);
    expect(find.text('Alasan wajib diisi'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Tambah Penyesuaian'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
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

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sisa: Rp 50.000'), findsOneWidget);

    await tester.tap(find.text('Tambah Penyesuaian').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      '50000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alasan'),
      'Diskon',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Sisa: Rp 0'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, 'Lunas'), findsOneWidget);
    expect(find.text('Diskon'), findsOneWidget);

    final tersimpan = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
    expect(tersimpan.single.tipe, TipePenyesuaian.potongan);
    expect(tersimpan.single.nominal, 50000);
    expect(tersimpan.single.alasan, 'Diskon');
  });

  testWidgets('tambah Penyesuaian Biaya Tambahan dengan catatan', (
    tester,
  ) async {
    final service = await setupService();
    final ks = await service.ambilKewajiban();

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Penyesuaian').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Biaya Tambahan'));
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      '25000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alasan'),
      'Denda',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Catatan (opsional)'),
      'Telat 2 hari',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Nominal: Rp 625.000'), findsOneWidget);
    expect(find.text('Denda'), findsOneWidget);
    expect(find.text('Telat 2 hari'), findsOneWidget);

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

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Penyesuaian'));
    await tester.pumpAndSettle();

    final nominalField = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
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

    await tester.enterText(nominalField, '40000');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alasan'),
      'Diskon revisi',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Diskon revisi'), findsOneWidget);
    expect(find.text('Nominal: Rp 560.000'), findsOneWidget);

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

    await tester.pumpWidget(
      MaterialApp(home: KewajibanListScreen(service: service)),
    );
    await tester.pumpAndSettle();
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
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/foto_bukti_field.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/servis/servis_form_screen.dart';
import 'package:kassewa/ui/features/servis/servis_screen.dart';

import '../helpers/fakes.dart';

void main() {
  Future<KasSewaService> buatService({bool denganPerjanjian = true}) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    if (denganPerjanjian) {
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
    }
    return service;
  }

  Future<void> bukaForm(WidgetTester tester, KasSewaService service) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: ServisScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Catat Servis'));
    await tester.pumpAndSettle();
  }

  Future<void> isiField(
    WidgetTester tester, {
    String jenis = 'Ganti oli',
    String biaya = '100000',
  }) async {
    await tester.enterText(find.byType(TextFormField).first, jenis);
    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      biaya,
    );
    await tester.pump();
  }

  Future<void> tekanSimpan(WidgetTester tester) async {
    final tombol = find.widgetWithText(FilledButton, 'Simpan Servis');
    await tester.ensureVisible(tombol);
    await tester.pumpAndSettle();
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  testWidgets('validasi jenis dan biaya wajib diisi', (tester) async {
    final service = await buatService();
    await bukaForm(tester, service);

    await tekanSimpan(tester);

    expect(find.text('Jenis servis wajib diisi.'), findsOneWidget);
    expect(find.text('Biaya harus lebih dari 0.'), findsOneWidget);
    expect(await service.ambilRiwayatServis(), isEmpty);
  });

  testWidgets('tanpa Tagihan switch penautan nonaktif dan simpan tetap jalan', (
    tester,
  ) async {
    final service = await buatService(denganPerjanjian: false);
    await bukaForm(tester, service);

    final switchWidget = tester.widget<Switch>(find.byType(Switch));
    expect(switchWidget.onChanged, isNull);
    expect(find.text('Pilih Periode'), findsNothing);

    await isiField(tester);
    await tekanSimpan(tester);

    final riwayat = await service.ambilRiwayatServis();
    expect(riwayat, hasLength(1));
    expect(await service.ambilPenyesuaian(), isEmpty);
  });

  testWidgets('foto bukti maksimal 3 lewat FotoBuktiField', (tester) async {
    final service = await buatService();
    await bukaForm(tester, service);

    final foto = tester.widget<FotoBuktiField>(find.byType(FotoBuktiField));
    expect(foto.maxFotos, 3);
  });

  testWidgets('back dengan isian berubah meminta konfirmasi buang', (
    tester,
  ) async {
    final service = await buatService();
    await bukaForm(tester, service);

    await tester.enterText(find.byType(TextFormField).first, 'Ganti oli');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Buang pengisian?'), findsOneWidget);
    expect(find.text('Data belum tersimpan.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(ServisFormScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Buang'));
    await tester.pumpAndSettle();

    expect(find.byType(ServisFormScreen), findsNothing);
    expect(await service.ambilRiwayatServis(), isEmpty);
  });

  testWidgets('back tanpa perubahan langsung keluar', (tester) async {
    final service = await buatService();
    await bukaForm(tester, service);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Buang pengisian?'), findsNothing);
    expect(find.byType(ServisFormScreen), findsNothing);
  });

  testWidgets('memilih Tagihan Lunas meminta konfirmasi lalu menyimpan', (
    tester,
  ) async {
    final service = await buatService();
    final awal = (await service.ambilKewajiban()).first;
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 8),
      nominal: 600000,
    );
    expect(
      (await service.ambilKewajiban()).first.status,
      StatusKewajiban.lunas,
    );

    await bukaForm(tester, service);
    await isiField(tester);

    final switchFinder = find.byType(Switch);
    await tester.ensureVisible(switchFinder);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    final pilihPeriode = find.text('Pilih Periode');
    await tester.ensureVisible(pilihPeriode);
    await tester.tap(pilihPeriode);
    await tester.pumpAndSettle();

    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Lunas'), findsOneWidget);

    await tester.tap(find.text('Periode 1'));
    await tester.pumpAndSettle();

    expect(find.textContaining('terbuka kembali'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjutkan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode 1'), findsOneWidget);

    await tekanSimpan(tester);

    expect(find.text('Servis tersimpan'), findsOneWidget);
    final penyesuaian = await service.ambilPenyesuaian(kewajibanId: awal.id);
    expect(penyesuaian, hasLength(1));
    expect(penyesuaian.single.alasan, 'Servis: Ganti oli');
    expect(penyesuaian.single.nominal, 100000);
  });
}

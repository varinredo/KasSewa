import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/services/izin_notifikasi.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/date_field.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/setup/setup_screen.dart';

import '../helpers/fakes.dart';

final DateTime _tetap = DateTime(2026, 1, 15);

KasSewaService _service(InMemoryKasSewaRepository repo) =>
    KasSewaService(repository: repo, clock: FakeClock(_tetap));

/// Mendorong [SetupScreen] di atas route host agar perilaku pop/discard bisa
/// diuji seperti di Beranda.
Future<void> _bukaSetup(
  WidgetTester tester,
  KasSewaService service, {
  VoidCallback? onSelesai,
  IzinNotifikasiGateway? izinNotifikasi,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SetupScreen(
                    service: service,
                    onSelesai: onSelesai ?? () {},
                    clock: FakeClock(_tetap),
                    izinNotifikasi: izinNotifikasi,
                  ),
                ),
              ),
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka'));
  await tester.pumpAndSettle();
}

Future<void> _pilihTanggal(WidgetTester tester, int hari) async {
  await tester.tap(find.byType(DateField));
  await tester.pumpAndSettle();
  await tester.tap(find.text('$hari'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pilih'));
  await tester.pumpAndSettle();
}

Future<void> _keLangkahTarif(WidgetTester tester) async {
  await _pilihTanggal(tester, 1);
  await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('langkah 1 menampilkan tiga titik progress tanpa Lewati', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _bukaSetup(tester, _service(InMemoryKasSewaRepository()));

    expect(find.text('Sewa mobilmu'), findsOneWidget);
    expect(find.text('Isi data dasar dulu.'), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 1 dari 3'), findsOneWidget);
    expect(find.text('Lewati'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Lanjut'), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('tanggal mulai wajib diisi sebelum lanjut', (tester) async {
    await _bukaSetup(tester, _service(InMemoryKasSewaRepository()));

    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Tanggal mulai wajib diisi.'), findsOneWidget);
    expect(find.text('Sewa mobilmu'), findsOneWidget);
  });

  testWidgets('langkah tarif default Rp 600.000 dan wajib lebih dari 0', (
    tester,
  ) async {
    await _bukaSetup(tester, _service(InMemoryKasSewaRepository()));
    await _keLangkahTarif(tester);

    expect(find.text('Tarif sewa'), findsOneWidget);
    expect(find.text('Tarif per Periode'), findsWidgets);
    expect(find.text('600.000'), findsOneWidget);
    expect(find.text('7 hari pertama: 1–7 Jan 2026'), findsOneWidget);

    final tarifField = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(tarifField, '');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Tarif harus lebih dari 0.'), findsOneWidget);
    expect(find.text('Tarif sewa'), findsOneWidget);
  });

  testWidgets('tanggal mulai lampau menampilkan preview catch-up', (
    tester,
  ) async {
    await _bukaSetup(tester, _service(InMemoryKasSewaRepository()));
    await _keLangkahTarif(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Pengingat'), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 3 dari 3'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.text('3 Periode · total Rp 1.800.000'), findsOneWidget);
  });

  testWidgets('back di tengah alur meminta konfirmasi buang', (tester) async {
    final repo = InMemoryKasSewaRepository();
    await _bukaSetup(tester, _service(repo));
    await _keLangkahTarif(tester);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Buang pengisian?'), findsOneWidget);
    expect(find.text('Data belum tersimpan.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Tarif sewa'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Buang'));
    await tester.pumpAndSettle();

    expect(find.text('Tarif sewa'), findsNothing);
    expect(await repo.ambilPerjanjianAktif(), isNull);
  });

  testWidgets('system back di tengah alur meminta konfirmasi buang', (
    tester,
  ) async {
    await _bukaSetup(tester, _service(InMemoryKasSewaRepository()));
    await _keLangkahTarif(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Buang pengisian?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Buang'));
    await tester.pumpAndSettle();
    expect(find.text('Tarif sewa'), findsNothing);
  });

  testWidgets(
    'izin notifikasi ditolak: pesan inline, pengingat nonaktif, alur tetap selesai',
    (tester) async {
      final repo = InMemoryKasSewaRepository();
      var selesai = false;
      await _bukaSetup(
        tester,
        _service(repo),
        onSelesai: () => selesai = true,
        izinNotifikasi: _FakeIzinNotifikasi(StatusIzinNotifikasi.ditolak),
      );
      await _keLangkahTarif(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
      await tester.pumpAndSettle();

      expect(
        find.text('Izin notifikasi ditolak. Pengingat dinonaktifkan.'),
        findsOneWidget,
      );
      final switchTile = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switchTile.value, isFalse);
      expect(await repo.ambilPerjanjianAktif(), isNull);
      expect(selesai, isFalse);

      await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
      await tester.pumpAndSettle();

      expect(selesai, isTrue);
      expect(await repo.ambilPerjanjianAktif(), isNotNull);
      expect((await repo.ambilPengaturanPengingat())?.aktif, isFalse);
    },
  );

  testWidgets('Mulai membuat Sewa dan menampilkan SnackBar Sewa dibuat', (
    tester,
  ) async {
    final repo = InMemoryKasSewaRepository();
    var selesai = false;
    await _bukaSetup(
      tester,
      _service(repo),
      onSelesai: () => selesai = true,
      izinNotifikasi: _FakeIzinNotifikasi(StatusIzinNotifikasi.diizinkan),
    );
    await _keLangkahTarif(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
    await tester.pumpAndSettle();

    expect(selesai, isTrue);
    expect(find.text('Sewa dibuat'), findsOneWidget);
    final perjanjian = await repo.ambilPerjanjianAktif();
    expect(perjanjian, isNotNull);
    expect(perjanjian!.tarifPerPeriode, 600000);
    expect(perjanjian.tanggalMulai, DateTime(2026, 1, 1));
    expect((await repo.ambilPengaturanPengingat())?.aktif, isTrue);
  });

  testWidgets('Lewati hanya ada di langkah 3 dan mematikan pengingat', (
    tester,
  ) async {
    final repo = InMemoryKasSewaRepository();
    await _bukaSetup(tester, _service(repo));
    await _keLangkahTarif(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(await repo.ambilPerjanjianAktif(), isNotNull);
    expect((await repo.ambilPengaturanPengingat())?.aktif, isFalse);
  });

  testWidgets('alur onboarding dari Beranda membuat Sewa', (tester) async {
    final repo = InMemoryKasSewaRepository();
    final service = _service(repo);
    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Perjanjian Sewa'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();

    // Matikan pengingat agar alur tidak meminta izin platform di test.
    await tester.tap(find.text('Aktifkan pengingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
    await tester.pumpAndSettle();

    expect(await repo.ambilPerjanjianAktif(), isNotNull);
    expect(find.text('Sewa dibuat'), findsOneWidget);
    expect(find.text('Belum ada Perjanjian Sewa'), findsNothing);
  });
}

class _FakeIzinNotifikasi implements IzinNotifikasiGateway {
  _FakeIzinNotifikasi(this.status);

  final StatusIzinNotifikasi status;

  @override
  Future<StatusIzinNotifikasi> minta() async => status;

  @override
  Future<void> bukaPengaturanSistem() async {}
}

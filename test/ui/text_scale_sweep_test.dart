import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/kas_sewa_app.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/features/kewajiban/kewajiban_list_screen.dart';
import 'package:kassewa/ui/features/kewajiban/penyesuaian_dialog.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_form_screen.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_list_screen.dart';
import 'package:kassewa/ui/features/servis/servis_detail_screen.dart';
import 'package:kassewa/ui/features/servis/servis_form_screen.dart';
import 'package:kassewa/ui/features/servis/servis_screen.dart';
import 'package:kassewa/ui/features/settings/settings_screen.dart';
import 'package:kassewa/ui/features/setup/setup_screen.dart';

import '../helpers/fakes.dart';

/// Sapuan text scale 200% (DESIGN.md A11Y-06): ukuran layar ponsel kecil,
/// teks dua kali, tidak boleh ada overflow di layar utama.
void main() {
  const ukuranPonsel = Size(360, 640);

  void aturTeksDuaKali(WidgetTester tester) {
    tester.view.physicalSize = ukuranPonsel;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> pumpLayar(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(theme: KasSewaTheme.light, home: child),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<KasSewaService> serviceAktif() async {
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
    return service;
  }

  testWidgets('semua tab AppShell muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, KasSewaApp(service: service));

    for (final tab in [
      'Tagihan',
      'Pembayaran',
      'Servis',
      'Pengaturan',
      'Beranda',
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Beranda Sewa Nonaktif muat pada text scale 200%', (
    tester,
  ) async {
    aturTeksDuaKali(tester);
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 15),
    );

    await pumpLayar(tester, KasSewaApp(service: service));
  });

  testWidgets('Onboarding tiga langkah muat pada text scale 200%', (
    tester,
  ) async {
    aturTeksDuaKali(tester);
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await pumpLayar(tester, SetupScreen(service: service, onSelesai: () {}));

    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form Catat Pembayaran muat pada text scale 200%', (
    tester,
  ) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, PembayaranFormScreen(service: service));
  });

  testWidgets('Daftar Pembayaran muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, PembayaranListScreen(service: service));
  });

  testWidgets('Daftar Servis muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 350000,
    );
    await pumpLayar(tester, ServisScreen(service: service));
  });

  testWidgets('Form Catat Servis muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, ServisFormScreen(service: service));
  });

  testWidgets('Detail Servis muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    final kewajiban = await service.ambilKewajiban();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 10),
      jenis: 'Ganti oli',
      biaya: 350000,
      keterangan: 'Oli sintetis',
      kewajiban: kewajiban.first,
    );
    final servis = (await service.ambilRiwayatServis()).first;
    await pumpLayar(
      tester,
      ServisDetailScreen(service: service, servis: servis),
    );
  });

  testWidgets('Tagihan + dialog Penyesuaian muat pada text scale 200%', (
    tester,
  ) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, KewajibanListScreen(service: service));

    await tester.ensureVisible(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sesuaikan').first);
    await tester.pumpAndSettle();
    expect(find.byType(PenyesuaianDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pengaturan muat pada text scale 200%', (tester) async {
    aturTeksDuaKali(tester);
    final service = await serviceAktif();
    await pumpLayar(tester, SettingsScreen(service: service));
  });

  testWidgets('Tagihan dengan status Sebagian muat pada text scale 200%', (
    tester,
  ) async {
    aturTeksDuaKali(tester);
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 8),
      nominal: 250000,
    );
    final kewajiban = await service.ambilKewajiban();
    expect(kewajiban.first.status, StatusKewajiban.sebagian);

    await pumpLayar(tester, KewajibanListScreen(service: service));
  });
}

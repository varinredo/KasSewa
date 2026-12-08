import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/kas_sewa_app.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/status_chip.dart';
import 'package:kassewa/ui/features/kewajiban/kewajiban_list_screen.dart';

import '../helpers/fakes.dart';

void main() {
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

  testWidgets('StatusChip mengekspos label semantik', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: StatusChip(status: StatusKewajiban.lunas)),
      ),
    );
    expect(find.bySemanticsLabel('Status: Lunas'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('aksi utama memiliki target sentuh minimal 48x48', (
    tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    final button = tester.getSize(
      find.widgetWithText(FilledButton, 'Buat Sewa'),
    );
    expect(button.width, greaterThanOrEqualTo(48));
    expect(button.height, greaterThanOrEqualTo(48));
  });

  testWidgets('text scaling 2.0 tidak overflow pada semua tab', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final service = await serviceAktif();
    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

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

  testWidgets('reduce motion membuat durasi expand nol (MOT-04)', (
    tester,
  ) async {
    final service = await serviceAktif();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: KewajibanListScreen(service: service),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final animasi = tester.widget<AnimatedSize>(
      find.byType(AnimatedSize).first,
    );
    expect(animasi.duration, Duration.zero);
  });
}

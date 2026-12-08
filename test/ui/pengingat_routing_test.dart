import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/kas_sewa_app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/section_card.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('tap pengingat membuka tab Tagihan dan meng-expand Periode', (
    tester,
  ) async {
    final scheduler = FakePengingatScheduler();
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
      scheduler: scheduler,
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    final periode2 = (await service.ambilKewajiban()).firstWhere(
      (k) => k.nomorPeriode == 2,
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    // Mulai di Beranda.
    expect(find.widgetWithText(AppBar, 'KasSewa'), findsOneWidget);

    scheduler.ketukan.add(periode2.id);
    await tester.pumpAndSettle();

    // Tab Tagihan aktif.
    expect(find.widgetWithText(AppBar, 'Tagihan'), findsOneWidget);

    // Kartu Periode 2 ter-expand: detail Penyesuaian tampil dan label Tutup.
    final kartu2 = find.ancestor(
      of: find.text('Periode 2'),
      matching: find.byType(SectionCard),
    );
    expect(kartu2, findsOneWidget);
    expect(
      find.descendant(of: kartu2, matching: find.text('Tutup')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: kartu2, matching: find.text('Penyesuaian')),
      findsOneWidget,
    );

    // Kartu lain tetap tertutup.
    final kartu1 = find.ancestor(
      of: find.text('Periode 1'),
      matching: find.byType(SectionCard),
    );
    expect(
      find.descendant(of: kartu1, matching: find.text('Detail')),
      findsOneWidget,
    );
  });

  testWidgets('app start menyinkronkan pengingat ke scheduler', (tester) async {
    final scheduler = FakePengingatScheduler();
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 7)),
      scheduler: scheduler,
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    scheduler.dijadwalkan.clear();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(scheduler.dijadwalkan.map((k) => k.nomorPeriode), contains(1));
  });
}

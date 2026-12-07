import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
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
}

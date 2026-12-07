import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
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

  Future<void> pumpServis(WidgetTester tester, KasSewaService service) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: ServisScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('daftar menampilkan total biaya dan kartu Servis', (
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
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 12),
      jenis: 'Cuci mobil',
      biaya: 50000,
    );

    await pumpServis(tester, service);

    expect(find.text('Total biaya'), findsOneWidget);
    expect(find.text('Rp 150.000'), findsOneWidget);
    expect(find.text('Ganti oli'), findsOneWidget);
    expect(find.text('10 Jan 2026'), findsOneWidget);
    expect(find.text('Rp 100.000'), findsOneWidget);
    expect(find.text('→ Periode 1'), findsOneWidget);
    expect(find.text('Cuci mobil'), findsOneWidget);
    expect(find.text('Detail'), findsNWidgets(2));
  });

  testWidgets('Servis terbaru tampil di atas (SCR-67)', (tester) async {
    final service = await buatService();
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 5),
      jenis: 'Servis lama',
      biaya: 10000,
    );
    await service.tambahCatatanServis(
      tanggalServis: DateTime(2026, 1, 12),
      jenis: 'Servis baru',
      biaya: 20000,
    );

    await pumpServis(tester, service);

    final offsetLama = tester.getTopLeft(find.text('Servis lama'));
    final offsetBaru = tester.getTopLeft(find.text('Servis baru'));
    expect(offsetBaru.dy, lessThan(offsetLama.dy));
  });

  testWidgets('FAB Catat Servis ada dan AppBar tanpa tombol +', (tester) async {
    final service = await buatService();
    await pumpServis(tester, service);

    expect(find.byTooltip('Catat Servis'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.add),
      ),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Catat Servis'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Catat Servis'), findsOneWidget);
  });

  testWidgets('empty state menjelaskan dan memberi CTA Catat Servis', (
    tester,
  ) async {
    final service = await buatService();
    await pumpServis(tester, service);

    expect(find.text('Belum ada Servis'), findsOneWidget);
    expect(find.text('Total biaya'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Catat Servis'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Catat Servis'), findsOneWidget);
  });
}

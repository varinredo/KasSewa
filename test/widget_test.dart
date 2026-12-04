import 'package:flutter_test/flutter_test.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('menampilkan setup state saat belum ada Perjanjian Sewa', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada Perjanjian Sewa'), findsOneWidget);
    expect(find.text('Buat Perjanjian Sewa'), findsOneWidget);
  });

  testWidgets('menampilkan kewajiban periode berjalan dan tunggakan', (
    WidgetTester tester,
  ) async {
    final repo = InMemoryKasSewaRepository();
    final service = KasSewaService(
      repository: repo,
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode berjalan'), findsOneWidget);
    expect(find.textContaining('21 Jan 2026'), findsWidgets);
    expect(find.textContaining('Rp 600.000'), findsWidgets);
    expect(find.textContaining('Belum Bayar'), findsOneWidget);
    expect(find.textContaining('Rp 1.200.000'), findsOneWidget);
  });
}


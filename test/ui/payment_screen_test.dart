import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/features/payment/payment_screen.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';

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

  testWidgets('FIFO mengisi alokasi dan menyimpan', (tester) async {
    final service = await setupService();
    await tester.pumpWidget(MaterialApp(home: PaymentScreen(service: service)));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.first, '900000');
    await tester.pump();

    await tester.tap(find.text('Isi otomatis (FIFO)'));
    await tester.pump();

    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Pembayaran'));
    await tester.pumpAndSettle();

    final ks = await service.ambilKewajiban();
    expect(ks[0].status, StatusKewajiban.lunas);
    expect(ks[1].status, StatusKewajiban.sebagian);
  });

  testWidgets('filter hanya Kewajiban dengan sisa > 0', (tester) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );

    await tester.pumpWidget(MaterialApp(home: PaymentScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Periode 1'), findsNothing);
    expect(find.text('Periode 2'), findsOneWidget);
  });

  testWidgets('validasi over-allocation inline', (tester) async {
    final service = await setupService();
    await tester.pumpWidget(MaterialApp(home: PaymentScreen(service: service)));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.first, '600000');
    await tester.pump();
    await tester.enterText(fields.at(1), '700000');
    await tester.pump();

    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Pembayaran'));
    await tester.pump();

    expect(find.textContaining('melebihi'), findsOneWidget);
  });

  testWidgets('prefill edit', (tester) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    final pembayaran = (await service.ambilRiwayatPembayaran()).first;

    await tester.pumpWidget(
      MaterialApp(
        home: PaymentScreen(service: service, pembayaran: pembayaran),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    expect(
      (tester.widget<TextFormField>(fields.first)).controller!.text,
      '600.000',
    );
    expect(
      (tester.widget<TextFormField>(fields.at(1))).controller!.text,
      '600.000',
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/models/dashboard_state.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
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
      namaPemberiSewa: 'Budi',
      identitasMobil: 'B1234CD',
    );
    return service;
  }

  Future<void> bukaPengaturan(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pengaturan'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Pengaturan menampilkan section Perjanjian dengan status dan tarif',
    (tester) async {
      final service = await setupService();

      await tester.pumpWidget(KasSewaApp(service: service));
      await tester.pumpAndSettle();
      await bukaPengaturan(tester);

      expect(find.text('Perjanjian'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Aktif'), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('1 Jan 2026'), findsOneWidget);
      expect(find.text('Rp 600.000 / Periode Sewa'), findsOneWidget);
      expect(find.text('Ubah Tarif'), findsOneWidget);
      expect(find.text('Nonaktifkan Perjanjian'), findsOneWidget);
    },
  );

  testWidgets('Pengaturan menampilkan state nonaktif dengan aksi disabled', (
    tester,
  ) async {
    final service = await setupService();
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 10),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Berakhir'), findsOneWidget);
    expect(find.text('10 Jan 2026'), findsOneWidget);
    expect(find.text('Rp 600.000 / Periode Sewa'), findsOneWidget);
    expect(
      find.text(
        'Perjanjian Sewa sudah nonaktif. Perubahan tarif dan status tidak tersedia.',
      ),
      findsOneWidget,
    );

    final ubahTarif = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Ubah Tarif'),
    );
    expect(ubahTarif.onPressed, isNull);

    final nonaktifkan = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Nonaktifkan Perjanjian'),
    );
    expect(nonaktifkan.onPressed, isNull);
  });

  testWidgets('Ubah Tarif memakai date picker dan MoneyField', (tester) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Ubah Tarif'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text('Ubah Tarif')),
      findsOneWidget,
    );
    expect(find.byType(MoneyField), findsOneWidget);

    await tester.tap(find.text('Tanggal berlaku'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      '750000',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tarif berhasil diubah.'), findsOneWidget);
    expect(find.text('Rp 750.000 / Periode Sewa'), findsOneWidget);

    final dashboard = await service.lihatDashboard() as DashboardAktif;
    expect(dashboard.perjanjian.tarifPerPeriode, 750000);

    await _ketukTab(tester, 'Beranda');
    expect(find.text('Periode berjalan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Rp 750.000 / Periode Sewa'),
      300,
    );
    expect(find.text('Rp 750.000 / Periode Sewa'), findsOneWidget);
  });

  testWidgets('Nonaktifkan Perjanjian memakai date picker dan konfirmasi', (
    tester,
  ) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Nonaktifkan Perjanjian'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Nonaktifkan Perjanjian?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();

    final masihAktif = await service.lihatDashboard();
    expect(masihAktif, isA<DashboardAktif>());
    expect(find.text('Aktif'), findsOneWidget);

    await tester.tap(find.text('Nonaktifkan Perjanjian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Nonaktifkan'));
    await tester.pumpAndSettle();

    expect(find.text('Perjanjian Sewa dinonaktifkan.'), findsOneWidget);
    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Berakhir'), findsOneWidget);

    final nonaktif = await service.lihatDashboard();
    expect(nonaktif, isA<DashboardNonaktif>());
    expect((nonaktif as DashboardNonaktif).perjanjian.aktif, isFalse);

    await _ketukTab(tester, 'Beranda');
    expect(find.text('Perjanjian Sewa Nonaktif'), findsOneWidget);
    expect(find.text('Buat Perjanjian Sewa'), findsNothing);
  });
}

Future<void> _ketukTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

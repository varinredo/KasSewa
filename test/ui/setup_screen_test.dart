import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/setup/setup_screen.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('form perjanjian sewa validasi tarif', (tester) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SetupScreen(service: service, onSelesai: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('600.000'), findsOneWidget);

    final tarifField = find.descendant(
      of: find.byType(MoneyField),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(tarifField, '');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Simpan Perjanjian Sewa'),
    );
    await tester.pump();
    expect(find.text('Nominal wajib diisi dan lebih dari 0'), findsOneWidget);
  });

  testWidgets('form perjanjian sewa mengisi field opsional dan menyimpan', (
    tester,
  ) async {
    final repo = InMemoryKasSewaRepository();
    final service = KasSewaService(
      repository: repo,
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    var selesai = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SetupScreen(service: service, onSelesai: () => selesai = true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama pemberi sewa (opsional)'),
      'Budi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Identitas mobil / plat (opsional)'),
      'B1234CD',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Catatan (opsional)'),
      'catatan test',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, 'Simpan Perjanjian Sewa'),
    );
    await tester.pumpAndSettle();

    expect(selesai, isTrue);
    final perjanjian = await repo.ambilPerjanjianAktif();
    expect(perjanjian, isNotNull);
    expect(perjanjian!.namaPemberiSewa, 'Budi');
    expect(perjanjian.identitasMobil, 'B1234CD');
    expect(perjanjian.catatan, 'catatan test');
  });

  testWidgets('form perjanjian sewa alur simpan dari Beranda', (tester) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Perjanjian Sewa'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Simpan Perjanjian Sewa'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada Perjanjian Sewa'), findsNothing);
  });
}

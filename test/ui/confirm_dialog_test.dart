import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/confirm_dialog.dart';

void main() {
  testWidgets('ConfirmDialog mengembalikan true saat aksi dikonfirmasi', (
    WidgetTester tester,
  ) async {
    bool? hasil;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                hasil = await ConfirmDialog.show(
                  context,
                  title: 'Hapus Pembayaran?',
                  message: 'Pembayaran akan dihapus.',
                  confirmLabel: 'Hapus',
                  destructive: true,
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Pembayaran?'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(hasil, isTrue);
  });

  testWidgets('ConfirmDialog mengembalikan false saat dibatalkan', (
    WidgetTester tester,
  ) async {
    bool? hasil;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                hasil = await ConfirmDialog.show(
                  context,
                  title: 'Hapus?',
                  message: 'Data akan dihapus.',
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(hasil, isFalse);
  });

  testWidgets('ConfirmDialog disabled menonaktifkan aksi konfirmasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: ConfirmDialog(
            title: 'Hapus?',
            message: 'Data akan dihapus.',
            confirmLabel: 'Hapus',
            confirmEnabled: false,
          ),
        ),
      ),
    );

    final tombol = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Hapus'),
    );
    expect(tombol.onPressed, isNull);
  });
}

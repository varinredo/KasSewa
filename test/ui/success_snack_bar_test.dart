import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/tokens.dart';
import 'package:kassewa/ui/core/widgets/success_snack_bar.dart';

void main() {
  testWidgets('SuccessSnackBar menampilkan centang, teks, dan durasi 3 detik', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () =>
                  SuccessSnackBar.show(context, 'Pembayaran tersimpan'),
              child: const Text('Simpan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Pembayaran tersimpan'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.duration, AppMotion.snackBar);
  });

  testWidgets('ikon centang SuccessSnackBar dikecualikan dari semantics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => SuccessSnackBar.show(context, 'Tersimpan'),
              child: const Text('Simpan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(
      find.ancestor(
        of: find.byIcon(Icons.check_circle_outline),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/error_retry.dart';

void main() {
  testWidgets('ErrorRetry memanggil onRetry saat Coba lagi ditekan', (
    WidgetTester tester,
  ) async {
    var retry = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: ErrorRetry(
            message: 'Gagal memuat data.',
            details: 'detail teknis',
            onRetry: () => retry += 1,
          ),
        ),
      ),
    );

    expect(find.text('Gagal memuat data.'), findsOneWidget);
    expect(find.text('detail teknis'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    expect(retry, 1);
  });

  testWidgets('ErrorRetry menyembunyikan detail saat tidak diberikan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(body: ErrorRetry(onRetry: () {})),
      ),
    );

    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('detail teknis'), findsNothing);
  });
}

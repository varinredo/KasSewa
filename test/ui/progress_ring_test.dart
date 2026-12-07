import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/progress_ring.dart';

void main() {
  testWidgets('ProgressRing menampilkan persen dan nilai proporsi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: ProgressRing(terbayar: 300000, total: 600000),
        ),
      ),
    );

    expect(find.text('50%'), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, closeTo(0.5, 0.001));
  });

  testWidgets('ProgressRing kosong menampilkan 0%', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: ProgressRing(terbayar: 0, total: 600000)),
      ),
    );

    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('ProgressRing total nol dianggap 100% (SCR-07)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: ProgressRing(terbayar: 0, total: 0)),
      ),
    );

    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('ProgressRing mengumumkan persen terbayar dari nominal', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: ProgressRing(terbayar: 600000, total: 600000),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('100% terbayar dari Rp 600.000'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}

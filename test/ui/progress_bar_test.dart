import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/progress_bar.dart';

void main() {
  testWidgets('ProgressBar menampilkan persen dan nilai proporsi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: ProgressBar(terbayar: 250000, total: 600000),
        ),
      ),
    );

    expect(find.text('42%'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(250000 / 600000, 0.001));
  });

  testWidgets('ProgressBar kosong menampilkan 0%', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: ProgressBar(terbayar: 0, total: 600000)),
      ),
    );

    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('ProgressBar total nol dianggap 100% (SCR-07)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: ProgressBar(terbayar: 0, total: 0)),
      ),
    );

    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('ProgressBar mengumumkan persen terbayar dari nominal', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: ProgressBar(terbayar: 600000, total: 600000),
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

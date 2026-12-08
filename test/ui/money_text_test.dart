import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/money_text.dart';

void main() {
  testWidgets('MoneyText menampilkan formatRupiah dengan tabular figures', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: MoneyText(250000)),
      ),
    );

    final text = tester.widget<Text>(find.text('Rp 250.000'));
    expect(
      text.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(text.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
  });

  testWidgets('MoneyText hero memakai headlineMedium', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: MoneyText(600000, hero: true)),
      ),
    );

    final text = tester.widget<Text>(find.text('Rp 600.000'));
    expect(text.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
    expect(text.style?.fontWeight, theme.textTheme.headlineMedium?.fontWeight);
  });

  testWidgets('MoneyText memberi label konteks untuk pembaca layar', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: MoneyText(250000, label: 'Sisa')),
      ),
    );

    expect(find.bySemanticsLabel('Sisa Rp 250.000'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('MoneyText menampilkan nominal negatif sesuai CPY-02', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: MoneyText(-10000)),
      ),
    );

    expect(find.text('-Rp 10.000'), findsOneWidget);
  });
}

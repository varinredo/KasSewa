import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/stat_tile.dart';

void main() {
  testWidgets('StatTile menampilkan label, nilai tabular, dan caption', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: StatTile(
            label: 'Periode',
            value: '12',
            caption: 'Periode selesai',
          ),
        ),
      ),
    );

    final label = tester.widget<Text>(find.text('Periode'));
    expect(label.style?.fontSize, theme.textTheme.labelSmall?.fontSize);

    final nilai = tester.widget<Text>(find.text('12'));
    expect(nilai.style?.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(
      nilai.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );

    expect(find.text('Periode selesai'), findsOneWidget);
  });

  testWidgets('StatTile tanpa caption tidak menampilkan baris tambahan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: StatTile(label: 'Dibayar', value: '0'),
        ),
      ),
    );

    expect(find.byType(Text), findsNWidgets(2));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide FilterChip;

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/filter_chip.dart';

void main() {
  testWidgets('FilterChip default tidak terpilih dan bisa dipilih', (
    WidgetTester tester,
  ) async {
    bool? dipilih;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: FilterChip(
            label: 'Semua',
            selected: false,
            onSelected: (value) => dipilih = value,
          ),
        ),
      ),
    );

    final chip = tester.widget<ChoiceChip>(find.byType(ChoiceChip));
    expect(chip.selected, isFalse);
    expect(find.text('Semua'), findsOneWidget);

    await tester.tap(find.text('Semua'));
    expect(dipilih, isTrue);
  });

  testWidgets('FilterChip terpilih memakai primaryContainer dari tema', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: FilterChip(label: 'Lunas', selected: true, onSelected: (_) {}),
        ),
      ),
    );

    final chip = tester.widget<ChoiceChip>(find.byType(ChoiceChip));
    expect(chip.selected, isTrue);
    expect(
      theme.chipTheme.secondarySelectedColor,
      theme.colorScheme.primaryContainer,
    );
  });

  testWidgets('FilterChip disabled tidak memanggil callback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: FilterChip(label: 'Semua', selected: false)),
      ),
    );

    final chip = tester.widget<ChoiceChip>(find.byType(ChoiceChip));
    expect(chip.onSelected, isNull);
    await tester.tap(find.text('Semua'));
    expect(tester.takeException(), isNull);
  });
}

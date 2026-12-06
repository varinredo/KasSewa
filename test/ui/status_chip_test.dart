import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/status_chip.dart';

void main() {
  testWidgets('StatusChip menampilkan teks status dan label semantik', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: StatusChip(status: StatusKewajiban.lunas)),
      ),
    );

    expect(find.text('Lunas'), findsOneWidget);
    expect(find.bySemanticsLabel('Status: Lunas'), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('StatusChip memakai warna token sesuai status', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    final scheme = theme.colorScheme;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: StatusChip(status: StatusKewajiban.lunas)),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Lunas')).style?.color,
      scheme.primary,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: StatusChip(status: StatusKewajiban.sebagian),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Sebagian')).style?.color,
      scheme.tertiary,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: StatusChip(status: StatusKewajiban.belumBayar),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Belum Bayar')).style?.color,
      scheme.error,
    );
  });
}

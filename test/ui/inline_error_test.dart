import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/inline_error.dart';

void main() {
  testWidgets('InlineError menampilkan pesan bodyMedium berwarna error', (
    WidgetTester tester,
  ) async {
    final theme = KasSewaTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: InlineError('Nominal harus lebih dari 0.')),
      ),
    );

    final text = tester.widget<Text>(find.text('Nominal harus lebih dari 0.'));
    expect(text.style?.color, theme.colorScheme.error);
    expect(text.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
  });

  testWidgets('InlineError kosong tidak mengambil ruang', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: InlineError('')),
      ),
    );

    expect(find.byType(Text), findsNothing);
  });
}

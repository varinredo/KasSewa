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
}

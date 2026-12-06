import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/widgets/money_field.dart';

void main() {
  testWidgets('menampilkan pemisah ribuan dan meneruskan nilai integer', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    int? nilai;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoneyField(
            controller: controller,
            onChanged: (value) => nilai = value,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '1234567');
    await tester.pump();

    expect(controller.text, '1.234.567');
    expect(nilai, 1234567);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.style?.fontFeatures?.map((feature) => feature.feature),
      contains('tnum'),
    );

    controller.dispose();
  });

  testWidgets('memvalidasi nominal kosong atau nol', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: MoneyField(controller: controller),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();

    expect(find.text('Nominal wajib diisi dan lebih dari 0'), findsOneWidget);

    controller.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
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

  testWidgets('membatasi nominal maksimal 9 digit', (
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

    await tester.enterText(find.byType(TextFormField), '1234567890');
    await tester.pump();

    expect(controller.text, '123.456.789');
    expect(nilai, 123456789);

    controller.dispose();
  });

  testWidgets('menormalisasi hasil tempel menjadi digit ribuan', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MoneyField(controller: controller)),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Rp 1.234.567');
    await tester.pump();

    expect(controller.text, '1.234.567');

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

    expect(find.text('Nominal harus lebih dari 0.'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('menolak nilai terisi yang melebihi 9 digit', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController(text: '1.000.000.000');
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

    expect(find.text('Nominal maksimal 9 digit.'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('disabled tidak bisa diisi', (WidgetTester tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: MoneyField(controller: controller, enabled: false),
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);

    controller.dispose();
  });

  testWidgets('hero memakai role headlineMedium', (WidgetTester tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(body: MoneyField(controller: controller, hero: true)),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.style?.fontSize,
      KasSewaTheme.light.textTheme.headlineMedium?.fontSize,
    );

    controller.dispose();
  });
}

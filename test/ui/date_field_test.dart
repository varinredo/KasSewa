import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/date_field.dart';

void main() {
  testWidgets('DateField menampilkan label, tanggal terformat, dan ikon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: DateField(
            label: 'Tanggal bayar',
            value: DateTime(2026, 12, 7),
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Tanggal bayar'), findsOneWidget);
    expect(find.text('7 Des 2026'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
  });

  testWidgets('DateField kosong menampilkan placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: DateField(label: 'Tanggal bayar', onChanged: (_) {}),
        ),
      ),
    );

    expect(find.text('Pilih tanggal'), findsOneWidget);
  });

  testWidgets('DateField membuka date picker dan mengembalikan tanggal', (
    WidgetTester tester,
  ) async {
    DateTime? terpilih;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: DateField(
            label: 'Tanggal bayar',
            value: DateTime(2026, 12, 7),
            onChanged: (value) => terpilih = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('7 Des 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih tanggal'), findsWidgets);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(terpilih, DateTime(2026, 12, 7));
  });

  testWidgets('DateField disabled tidak membuka picker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: const DateField(
            label: 'Tanggal bayar',
            value: null,
            onChanged: null,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih tanggal'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('DateField menampilkan error inline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: DateField(
            label: 'Tanggal bayar',
            onChanged: (_) {},
            errorText: 'Tanggal wajib diisi.',
          ),
        ),
      ),
    );

    expect(find.text('Tanggal wajib diisi.'), findsOneWidget);
  });
}

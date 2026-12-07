import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/time_field.dart';

void main() {
  testWidgets('TimeField menampilkan label, jam HH:mm, dan ikon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: TimeField(
            label: 'Waktu',
            value: const TimeOfDay(hour: 8, minute: 5),
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Waktu'), findsOneWidget);
    expect(find.text('08:05'), findsOneWidget);
    expect(find.byIcon(Icons.access_time), findsOneWidget);
  });

  testWidgets('TimeField kosong menampilkan placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: TimeField(label: 'Waktu', onChanged: (_) {}),
        ),
      ),
    );

    expect(find.text('Pilih jam'), findsOneWidget);
  });

  testWidgets('TimeField membuka time picker dan mengembalikan jam', (
    WidgetTester tester,
  ) async {
    TimeOfDay? terpilih;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: TimeField(
            label: 'Waktu',
            value: const TimeOfDay(hour: 8, minute: 5),
            onChanged: (value) => terpilih = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('08:05'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih jam'), findsWidgets);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(terpilih, const TimeOfDay(hour: 8, minute: 5));
  });

  testWidgets('TimeField disabled tidak membuka picker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: TimeField(label: 'Waktu', value: null, onChanged: null),
        ),
      ),
    );

    await tester.tap(find.text('Pilih jam'));
    await tester.pumpAndSettle();

    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('TimeField menampilkan error inline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: TimeField(
            label: 'Waktu',
            onChanged: (_) {},
            errorText: 'Jam wajib diisi.',
          ),
        ),
      ),
    );

    expect(find.text('Jam wajib diisi.'), findsOneWidget);
  });
}

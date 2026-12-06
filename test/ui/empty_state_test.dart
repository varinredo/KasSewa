import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/empty_state.dart';

void main() {
  testWidgets('EmptyState menampilkan CTA dan memanggil callback', (
    WidgetTester tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Scaffold(
          body: EmptyState(
            icon: Icons.inbox,
            title: 'Belum ada data',
            description: 'Tambahkan data pertama.',
            ctaLabel: 'Tambah',
            onCta: () => taps += 1,
          ),
        ),
      ),
    );

    expect(find.text('Belum ada data'), findsOneWidget);
    expect(find.text('Tambahkan data pertama.'), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    expect(taps, 1);
  });

  testWidgets('EmptyState tanpa CTA tidak menampilkan tombol', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: EmptyState(
            icon: Icons.inbox,
            title: 'Belum ada data',
            description: 'Tambahkan data pertama.',
          ),
        ),
      ),
    );

    expect(find.byType(FilledButton), findsNothing);
  });
}

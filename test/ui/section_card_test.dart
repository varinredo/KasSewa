import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/tokens.dart';
import 'package:kassewa/ui/core/widgets/section_card.dart';

void main() {
  testWidgets('SectionCard menampilkan judul opsional dan child', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(
          body: SectionCard(title: 'Rincian', child: Text('Isi kartu')),
        ),
      ),
    );

    expect(find.text('Rincian'), findsOneWidget);
    expect(find.text('Isi kartu'), findsOneWidget);
    final header = tester.widget<Semantics>(
      find
          .ancestor(of: find.text('Rincian'), matching: find.byType(Semantics))
          .first,
    );
    expect(header.properties.header, isTrue);
    semantics.dispose();
  });

  testWidgets('SectionCard tanpa judul hanya menampilkan child', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: SectionCard(child: Text('Isi kartu'))),
      ),
    );

    expect(find.text('Isi kartu'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('SectionCard memakai padding lg dan Card dari tema', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: const Scaffold(body: SectionCard(child: Text('Isi kartu'))),
      ),
    );

    final padding = tester.widget<Padding>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Padding &&
            widget.padding == const EdgeInsets.all(AppSpacing.lg),
      ),
    );
    expect(padding.padding, const EdgeInsets.all(AppSpacing.lg));
    expect(find.byType(Card), findsOneWidget);
  });
}

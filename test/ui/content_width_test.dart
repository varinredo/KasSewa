import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/content_width.dart';

void main() {
  testWidgets('membatasi lebar konten 600 dan menengahkan', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const key = Key('konten');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContentWidth(child: SizedBox.expand(key: key)),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(key)).width, 600);
    expect(tester.getCenter(find.byKey(key)).dx, 600);
  });

  testWidgets('mengisi lebar layar saat lebih sempit dari 600', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const key = Key('konten');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContentWidth(child: SizedBox.expand(key: key)),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(key)).width, 400);
    expect(tester.getCenter(find.byKey(key)).dx, 200);
  });
}

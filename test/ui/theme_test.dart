import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('mengikuti mode gelap dari sistem', (WidgetTester tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );

    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
    expect(app.darkTheme, isNotNull);

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('mengikuti mode terang dari sistem', (WidgetTester tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.light;
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );

    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.light);
  });
}

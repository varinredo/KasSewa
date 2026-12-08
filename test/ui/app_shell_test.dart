import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/kas_sewa_app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/content_width.dart';
import 'package:kassewa/ui/core/widgets/filter_chip.dart' as ui;

import '../helpers/fakes.dart';

void main() {
  const labels = ['Beranda', 'Tagihan', 'Pembayaran', 'Servis', 'Pengaturan'];

  Future<KasSewaService> buatService({DateTime? tanggalMulai}) async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: tanggalMulai ?? DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    return service;
  }

  Future<void> pumpApp(WidgetTester tester, KasSewaService service) async {
    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
  }

  Future<void> ketukTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<NavigationDestination> destinations(WidgetTester tester) {
    return tester
        .widgetList<NavigationDestination>(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.byType(NavigationDestination),
          ),
        )
        .toList();
  }

  testWidgets('NavigationBar berisi lima tab §5 dengan Pembayaran di tengah', (
    tester,
  ) async {
    await pumpApp(tester, await buatService());

    expect(destinations(tester).map((d) => d.label).toList(), labels);
    expect(destinations(tester)[2].label, 'Pembayaran');
  });

  testWidgets('ikon tab mengikuti §5', (tester) async {
    await pumpApp(
      tester,
      await buatService(tanggalMulai: DateTime(2026, 1, 15)),
    );

    final ikon = [
      (Icons.home_outlined, Icons.home),
      (Icons.receipt_long_outlined, Icons.receipt_long),
      (Icons.payments_outlined, Icons.payments),
      (Icons.build_outlined, Icons.build),
      (Icons.settings_outlined, Icons.settings),
    ];
    final tab = destinations(tester);
    for (var i = 0; i < tab.length; i++) {
      expect((tab[i].icon as Icon).icon, ikon[i].$1);
      expect((tab[i].selectedIcon as Icon).icon, ikon[i].$2);
    }
  });

  testWidgets('badge titik tanpa angka hanya di tab Tagihan saat Tunggakan', (
    tester,
  ) async {
    await pumpApp(tester, await buatService());

    Finder badgeDiNav() => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byType(Badge),
    );

    expect(badgeDiNav(), findsOneWidget);
    expect(tester.widget<Badge>(badgeDiNav()).label, isNull);
    expect(
      find.descendant(
        of: badgeDiNav(),
        matching: find.byIcon(Icons.receipt_long_outlined),
      ),
      findsOneWidget,
    );

    await ketukTab(tester, 'Tagihan');
    expect(badgeDiNav(), findsOneWidget);
    expect(
      find.descendant(
        of: badgeDiNav(),
        matching: find.byIcon(Icons.receipt_long),
      ),
      findsOneWidget,
    );

    await ketukTab(tester, 'Pembayaran');
    expect(badgeDiNav(), findsOneWidget);
    expect(
      find.descendant(
        of: badgeDiNav(),
        matching: find.byIcon(Icons.receipt_long_outlined),
      ),
      findsOneWidget,
    );
  });

  testWidgets('badge tidak tampil saat tidak ada Tunggakan', (tester) async {
    await pumpApp(
      tester,
      await buatService(tanggalMulai: DateTime(2026, 1, 15)),
    );

    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(Badge),
      ),
      findsNothing,
    );
  });

  testWidgets('tab Servis menampilkan daftar dengan FAB Catat Servis', (
    tester,
  ) async {
    await pumpApp(tester, await buatService());

    await ketukTab(tester, 'Servis');

    expect(find.widgetWithText(AppBar, 'Servis'), findsOneWidget);
    expect(find.text('Belum ada Servis'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byTooltip('Catat Servis'), findsOneWidget);
  });

  testWidgets('AppBar root mengikuti NAV-06', (tester) async {
    await pumpApp(tester, await buatService());

    expect(find.widgetWithText(AppBar, 'KasSewa'), findsOneWidget);
    for (final label in ['Tagihan', 'Pembayaran', 'Servis', 'Pengaturan']) {
      await ketukTab(tester, label);
      expect(find.widgetWithText(AppBar, label), findsOneWidget);
    }
    await ketukTab(tester, 'Beranda');
    expect(find.widgetWithText(AppBar, 'KasSewa'), findsOneWidget);
  });

  testWidgets('pindah tab membangun ulang body sehingga filter reset', (
    tester,
  ) async {
    await pumpApp(tester, await buatService());
    await ketukTab(tester, 'Tagihan');

    await tester.tap(find.widgetWithText(ui.FilterChip, 'Lunas'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ui.FilterChip>(find.widgetWithText(ui.FilterChip, 'Lunas'))
          .selected,
      isTrue,
    );

    await ketukTab(tester, 'Pembayaran');
    await ketukTab(tester, 'Tagihan');

    expect(
      tester
          .widget<ui.FilterChip>(find.widgetWithText(ui.FilterChip, 'Semua'))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<ui.FilterChip>(find.widgetWithText(ui.FilterChip, 'Lunas'))
          .selected,
      isFalse,
    );
  });

  testWidgets('pindah tab membangun ulang body sehingga posisi scroll reset', (
    tester,
  ) async {
    await pumpApp(
      tester,
      await buatService(tanggalMulai: DateTime(2025, 1, 1)),
    );
    await ketukTab(tester, 'Tagihan');

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      greaterThan(0),
    );

    await ketukTab(tester, 'Pembayaran');
    await ketukTab(tester, 'Tagihan');

    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      0,
    );
  });

  testWidgets('konten dibatasi 600 dan NavigationBar full width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(tester, await buatService());

    expect(tester.getSize(find.byType(NavigationBar)).width, 1200);
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(ContentWidth),
              matching: find.byType(Scaffold),
            ),
          )
          .width,
      600,
    );
    expect(
      find.descendant(
        of: find.byType(ContentWidth),
        matching: find.byType(NavigationBar),
      ),
      findsNothing,
    );
  });
}

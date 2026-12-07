import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_tab.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/progress_bar.dart';
import 'package:kassewa/ui/core/widgets/stat_tile.dart';
import 'package:kassewa/ui/core/widgets/status_chip.dart';
import 'package:kassewa/ui/features/home/home_screen.dart';

import '../helpers/fakes.dart';

void main() {
  Future<void> pumpBeranda(
    WidgetTester tester,
    KasSewaService service, {
    ValueChanged<AppTab>? onPilihTab,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: HomeScreen(service: service, onPilihTab: onPilihTab ?? (_) {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  KasSewaService buatService({DateTime? sekarang}) {
    return KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(sekarang ?? DateTime(2026, 1, 15)),
    );
  }

  testWidgets(
    'state setup menampilkan Belum ada Sewa dan CTA membuka onboarding',
    (tester) async {
      await pumpBeranda(tester, buatService());

      expect(find.text('Belum ada Sewa'), findsOneWidget);
      expect(
        find.text(
          'Buat Sewa pertamamu untuk mulai mencatat Tagihan dan Pembayaran.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Buat Sewa'));
      await tester.pumpAndSettle();

      expect(find.text('Sewa mobilmu'), findsOneWidget);
    },
  );

  Future<KasSewaService> serviceAktif({
    bool lunas = false,
    bool denganPembayaranSebagian = false,
  }) async {
    final service = buatService();
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
      identitasMobil: 'B 1234 XYZ',
      namaPemberiSewa: 'Budi',
    );
    if (denganPembayaranSebagian) {
      // Periode 1 dan 2 lunas, Periode 3 berjalan terbayar Rp 250.000.
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 1450000,
      );
    } else if (lunas) {
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 6000000,
      );
    }
    return service;
  }

  testWidgets(
    'state aktif: hero memuat status, nominal, sisa, jatuh tempo, progress',
    (tester) async {
      final service = await serviceAktif(denganPembayaranSebagian: true);
      await pumpBeranda(tester, service);

      expect(find.text('Periode 3'), findsOneWidget);
      expect(
        tester.widget<StatusChip>(find.byType(StatusChip)).status,
        StatusKewajiban.sebagian,
      );

      final theme = KasSewaTheme.light;
      final heroTexts = tester
          .widgetList<Text>(find.byType(Text))
          .where(
            (text) =>
                text.style?.fontSize ==
                theme.textTheme.headlineMedium?.fontSize,
          )
          .toList();
      expect(heroTexts, hasLength(1));
      expect(heroTexts.single.data, 'Rp 600.000');

      expect(find.text('Sisa Rp 350.000'), findsOneWidget);
      expect(find.text('Jatuh tempo 21 Jan 2026'), findsOneWidget);

      final progress = tester.widget<ProgressBar>(find.byType(ProgressBar));
      expect(progress.terbayar, 250000);
      expect(progress.total, 600000);
      expect(find.text('42%'), findsOneWidget);
    },
  );

  testWidgets('Tunggakan 0 tampil netral dengan Tidak ada Tunggakan', (
    tester,
  ) async {
    final service = await serviceAktif(lunas: true);
    await pumpBeranda(tester, service);

    expect(find.text('Tidak ada Tunggakan'), findsOneWidget);
  });

  testWidgets('Tunggakan lebih dari 0 memakai titleMedium warna error', (
    tester,
  ) async {
    final service = await serviceAktif();
    await pumpBeranda(tester, service);

    expect(find.text('Tidak ada Tunggakan'), findsNothing);
    final tunggakan = tester.widget<Text>(find.text('Rp 1.200.000'));
    final theme = KasSewaTheme.light;
    expect(tunggakan.style?.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(tunggakan.style?.color, theme.colorScheme.error);
  });

  testWidgets('hanya satu FilledButton Catat Pembayaran tanpa grid shortcut', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = await serviceAktif();
    await pumpBeranda(tester, service);

    expect(find.byType(FilledButton), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Catat Pembayaran'),
      findsOneWidget,
    );
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.text('Riwayat Kewajiban'), findsNothing);
    expect(find.text('Riwayat Pembayaran'), findsNothing);

    final cta = find.widgetWithText(FilledButton, 'Catat Pembayaran');
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Catat Pembayaran'), findsOneWidget);
  });

  Future<KasSewaService> serviceNonaktif({bool adaTunggakan = false}) async {
    final service = buatService(
      sekarang: adaTunggakan ? DateTime(2026, 2, 15) : DateTime(2026, 1, 1),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: adaTunggakan
          ? DateTime(2026, 2, 10)
          : DateTime(2026, 1, 1),
    );
    return service;
  }

  testWidgets('state nonaktif: hero, tiga StatTile, dan dua tombol riwayat', (
    tester,
  ) async {
    final pilihan = <AppTab>[];
    final service = await serviceNonaktif(adaTunggakan: true);
    await pumpBeranda(tester, service, onPilihTab: pilihan.add);

    expect(find.text('Sewa Nonaktif'), findsOneWidget);
    expect(find.text('1 Jan 2026 – 10 Feb 2026'), findsOneWidget);

    final tiles = tester.widgetList<StatTile>(find.byType(StatTile)).toList();
    expect(tiles.map((tile) => tile.label), [
      'Periode',
      'Dibayar',
      'Tunggakan',
    ]);
    expect(tiles.map((tile) => tile.value), ['7', 'Rp 0', 'Rp 3.600.000']);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Lihat Tagihan'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Lihat Pembayaran'));
    expect(pilihan, [AppTab.tagihan, AppTab.pembayaran]);

    expect(find.text('Buat Sewa'), findsNothing);
  });

  testWidgets(
    'state nonaktif tanpa Tunggakan menyembunyikan Lunasi Tunggakan',
    (tester) async {
      await pumpBeranda(tester, await serviceNonaktif());

      expect(find.text('Lunasi Tunggakan'), findsNothing);
    },
  );

  testWidgets('state nonaktif tidak overflow pada text scale 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpBeranda(tester, await serviceNonaktif(adaTunggakan: true));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Lunasi Tunggakan membuka form Pembayaran', (tester) async {
    await pumpBeranda(tester, await serviceNonaktif(adaTunggakan: true));

    final lunasi = find.widgetWithText(FilledButton, 'Lunasi Tunggakan');
    expect(lunasi, findsOneWidget);

    await tester.tap(lunasi);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Catat Pembayaran'), findsOneWidget);
  });
}

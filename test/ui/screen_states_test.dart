import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/widgets/error_retry.dart';
import 'package:kassewa/ui/core/widgets/loading_view.dart';
import 'package:kassewa/ui/features/home/home_screen.dart';
import 'package:kassewa/ui/features/kewajiban/kewajiban_list_screen.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_form_screen.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_list_screen.dart';
import 'package:kassewa/ui/features/servis/servis_form_screen.dart';
import 'package:kassewa/ui/features/servis/servis_screen.dart';
import 'package:kassewa/ui/features/settings/settings_screen.dart';

import '../helpers/fakes.dart';

/// Repository yang gagal sekali lalu pulih, untuk membuktikan state `error`
/// punya tombol `Coba lagi` yang benar-benar memuat ulang (DESIGN.md SCR-55).
class _GagalSekaliRepository extends InMemoryKasSewaRepository {
  bool gagal = false;

  Future<T> _sekali<T>(Future<T> Function() lanjut) {
    if (gagal) {
      gagal = false;
      throw StateError('gagal memuat data');
    }
    return lanjut();
  }

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() =>
      _sekali(super.ambilPerjanjianAktif);

  @override
  Future<List<CatatanServis>> ambilCatatanServis() =>
      _sekali(super.ambilCatatanServis);
}

/// Repository yang tidak pernah selesai, untuk melihat state `loading`.
class _LambatRepository extends InMemoryKasSewaRepository {
  final Completer<PerjanjianSewa?> perjanjian = Completer<PerjanjianSewa?>();
  final Completer<List<CatatanServis>> servis =
      Completer<List<CatatanServis>>();

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() => perjanjian.future;

  @override
  Future<List<CatatanServis>> ambilCatatanServis() => servis.future;
}

void main() {
  Widget app(Widget child) =>
      MaterialApp(theme: KasSewaTheme.light, home: child);

  Future<KasSewaService> serviceDenganSewa({
    _GagalSekaliRepository? repo,
  }) async {
    final service = KasSewaService(
      repository: repo ?? InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    return service;
  }

  Future<void> pumpDanTunggu(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(app(child));
    await tester.pumpAndSettle();
  }

  Future<void> pumpSatuFrame(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(app(child));
    await tester.pump();
  }

  group('Beranda', () {
    testWidgets('loading saat data belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(
        tester,
        HomeScreen(service: service, onPilihTab: (_) {}),
      );
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error menampilkan ErrorRetry dan Coba lagi memuat ulang', (
      tester,
    ) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      repo.gagal = true;

      await pumpDanTunggu(
        tester,
        HomeScreen(service: service, onPilihTab: (_) {}),
      );
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(find.text('Periode berjalan'), findsOneWidget);
    });
  });

  group('Daftar Tagihan', () {
    testWidgets('loading saat data belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, KewajibanListScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error menampilkan ErrorRetry dan Coba lagi memuat ulang', (
      tester,
    ) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      repo.gagal = true;

      await pumpDanTunggu(tester, KewajibanListScreen(service: service));
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(find.text('Total sisa'), findsOneWidget);
    });

    testWidgets('empty tanpa Sewa menampilkan CTA Buat Sewa', (tester) async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpDanTunggu(tester, KewajibanListScreen(service: service));

      expect(find.text('Belum ada Sewa'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Buat Sewa'), findsOneWidget);
    });
  });

  group('Daftar Pembayaran', () {
    testWidgets('loading saat data belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, PembayaranListScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error menampilkan ErrorRetry dan Coba lagi memuat ulang', (
      tester,
    ) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 600000,
      );
      repo.gagal = true;

      await pumpDanTunggu(tester, PembayaranListScreen(service: service));
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(find.text('Total dibayar'), findsOneWidget);
    });
  });

  group('Daftar Servis', () {
    testWidgets('loading saat data belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, ServisScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error menampilkan ErrorRetry dan Coba lagi memuat ulang', (
      tester,
    ) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      await service.tambahCatatanServis(
        tanggalServis: DateTime(2026, 1, 10),
        jenis: 'Ganti oli',
        biaya: 350000,
      );
      repo.gagal = true;

      await pumpDanTunggu(tester, ServisScreen(service: service));
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(find.text('Total biaya'), findsOneWidget);
    });
  });

  group('Pengaturan', () {
    testWidgets('loading saat data belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, SettingsScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error menampilkan ErrorRetry dan Coba lagi memuat ulang', (
      tester,
    ) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      repo.gagal = true;

      await pumpDanTunggu(tester, SettingsScreen(service: service));
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(find.text('Pengingat'), findsOneWidget);
    });
  });

  group('Form Pembayaran', () {
    testWidgets('loading saat Tagihan belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, PembayaranFormScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('tanpa Tagihan terbuka tetap menampilkan form dan pesan', (
      tester,
    ) async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpDanTunggu(tester, PembayaranFormScreen(service: service));

      expect(
        find.text(
          'Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.',
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'Simpan Pembayaran'),
        findsOneWidget,
      );
    });
  });

  group('Form Servis', () {
    testWidgets('loading saat Tagihan belum siap', (tester) async {
      final service = KasSewaService(
        repository: _LambatRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await pumpSatuFrame(tester, ServisFormScreen(service: service));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error memuat Tagihan bisa dicoba lagi', (tester) async {
      final repo = _GagalSekaliRepository();
      final service = await serviceDenganSewa(repo: repo);
      repo.gagal = true;

      await pumpDanTunggu(tester, ServisFormScreen(service: service));
      expect(find.byType(ErrorRetry), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'Simpan Servis'),
        findsOneWidget,
      );
    });
  });
}

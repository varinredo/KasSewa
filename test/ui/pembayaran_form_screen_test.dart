import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/repositories/kassewa_repository.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/domain/services/foto_bukti_gateway.dart';
import 'package:kassewa/core/formatters.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';
import 'package:kassewa/ui/features/pembayaran/pembayaran_form_screen.dart';

import '../helpers/fakes.dart';

class _FakeFotoBuktiGateway implements FotoBuktiGateway {
  String? hasil;

  @override
  Future<String?> ambil(SumberFoto sumber) async => hasil;

  @override
  Future<void> hapus(String path) async {}

  @override
  Future<void> bersihkanTidakTerpakai(Set<String> referenced) async {}
}

class _GagalKewajibanRepository extends InMemoryKasSewaRepository {
  bool gagal = false;

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId) {
    if (gagal) throw StateError('gagal memuat Tagihan');
    return super.ambilKewajibanUntukPerjanjian(perjanjianId);
  }
}

class _LambatSimpanRepository extends InMemoryKasSewaRepository {
  final Completer<void> gerbang = Completer<void>();

  @override
  Future<void> simpanPembayaran(Pembayaran pembayaran) async {
    await gerbang.future;
    return super.simpanPembayaran(pembayaran);
  }
}

void main() {
  Future<KasSewaService> setupService({KasSewaRepository? repository}) async {
    final service = KasSewaService(
      repository: repository ?? InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );
    return service;
  }

  Future<void> pumpForm(
    WidgetTester tester,
    KasSewaService service, {
    Pembayaran? pembayaran,
    FotoBuktiGateway? fotoGateway,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: PembayaranFormScreen(
          service: service,
          pembayaran: pembayaran,
          fotoGateway: fotoGateway,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpFormLewatNavigasi(
    WidgetTester tester,
    KasSewaService service, {
    Pembayaran? pembayaran,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PembayaranFormScreen(
                      service: service,
                      pembayaran: pembayaran,
                    ),
                  ),
                ),
                child: const Text('Buka form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();
  }

  Finder moneyFields() => find.descendant(
    of: find.byType(MoneyField),
    matching: find.byType(TextFormField),
  );

  Finder fieldNominal() => moneyFields().first;

  Future<void> isiNominal(WidgetTester tester, String nilai) async {
    await tester.enterText(fieldNominal(), nilai);
    await tester.pump();
  }

  Future<void> isiRincian(WidgetTester tester, int index, String nilai) async {
    await tester.ensureVisible(moneyFields().at(index));
    await tester.enterText(moneyFields().at(index), nilai);
    await tester.pump();
  }

  Future<void> tapSimpan(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Pembayaran'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'tanggal default hari ini dan picker tidak menawarkan masa depan',
    (tester) async {
      final service = await setupService();
      await pumpForm(tester, service);

      final hariIni = tanggalSaja(DateTime(2026, 1, 15));
      expect(find.text('Tanggal bayar'), findsOneWidget);
      expect(find.text(formatTanggal(hariIni)), findsOneWidget);

      await tester.tap(find.text('Tanggal bayar'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(dialog.lastDate, hariIni);
    },
  );

  testWidgets('nominal 9 digit tampil paling menonjol setelah tanggal', (
    tester,
  ) async {
    final service = await setupService();
    await pumpForm(tester, service);

    await isiNominal(tester, '1234567890');
    expect(
      tester.widget<TextFormField>(fieldNominal()).controller!.text,
      '123.456.789',
    );

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byType(MoneyField).first,
        matching: find.byType(TextField),
      ),
    );
    expect(
      field.style?.fontSize,
      KasSewaTheme.light.textTheme.headlineMedium?.fontSize,
    );
    expect(
      tester.getTopLeft(find.text('Tanggal bayar')).dy,
      lessThan(tester.getTopLeft(find.byType(MoneyField).first).dy),
    );
  });

  testWidgets('hanya Tagihan sisa > 0 yang tampil', (tester) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );

    await pumpForm(tester, service);

    expect(find.text('Periode 1'), findsNothing);
    expect(find.text('Periode 2'), findsOneWidget);
  });

  testWidgets('saat edit, Tagihan yang sudah punya Alokasi tetap tampil', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    final pembayaran = (await service.ambilRiwayatPembayaran()).first;

    await pumpForm(tester, service, pembayaran: pembayaran);

    expect(find.text('Periode 1'), findsOneWidget);
    expect(find.text('Periode 2'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(moneyFields().at(1)).controller!.text,
      '600.000',
    );
  });

  testWidgets('total rincian melebihi nominal memunculkan error inline', (
    tester,
  ) async {
    final service = await setupService();
    await pumpForm(tester, service);

    await isiNominal(tester, '600000');
    await isiRincian(tester, 1, '500000');
    await isiRincian(tester, 2, '300000');
    await tapSimpan(tester);

    expect(find.text('Total rincian melebihi nominal.'), findsOneWidget);
    expect(await service.ambilRiwayatPembayaran(), isEmpty);
  });

  testWidgets('rincian melebihi sisa Tagihan memunculkan error inline', (
    tester,
  ) async {
    final service = await setupService();
    await pumpForm(tester, service);

    await isiNominal(tester, '600000');
    await isiRincian(tester, 1, '700000');
    await tapSimpan(tester);

    expect(
      find.text('Rincian Periode 1 melebihi sisa Tagihan.'),
      findsOneWidget,
    );
    expect(await service.ambilRiwayatPembayaran(), isEmpty);
  });

  testWidgets('Isi otomatis hanya mengisi FIFO saat ditekan', (tester) async {
    final service = await setupService();
    await pumpForm(tester, service);

    await isiNominal(tester, '900000');
    expect(
      tester.widget<TextFormField>(moneyFields().at(1)).controller!.text,
      isEmpty,
    );

    await tester.tap(find.text('Isi otomatis'));
    await tester.pump();

    expect(
      tester.widget<TextFormField>(moneyFields().at(1)).controller!.text,
      '600.000',
    );
    expect(
      tester.widget<TextFormField>(moneyFields().at(2)).controller!.text,
      '300.000',
    );

    await isiNominal(tester, '1200000');
    expect(
      tester.widget<TextFormField>(moneyFields().at(1)).controller!.text,
      '600.000',
    );
    expect(
      tester.widget<TextFormField>(moneyFields().at(2)).controller!.text,
      '300.000',
    );
  });

  testWidgets('Alokasi ganda ke Tagihan yang sama digabung saat simpan', (
    tester,
  ) async {
    final service = await setupService();
    final kewajiban = await service.ambilKewajiban();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
      alokasi: [
        Alokasi(
          id: 'a1',
          pembayaranId: '',
          kewajibanId: kewajiban[0].id,
          nominal: 100000,
        ),
        Alokasi(
          id: 'a2',
          pembayaranId: '',
          kewajibanId: kewajiban[0].id,
          nominal: 200000,
        ),
        Alokasi(
          id: 'a3',
          pembayaranId: '',
          kewajibanId: kewajiban[1].id,
          nominal: 300000,
        ),
      ],
    );
    final pembayaran = (await service.ambilRiwayatPembayaran()).first;

    await pumpForm(tester, service, pembayaran: pembayaran);

    expect(find.text('Periode 1'), findsOneWidget);
    expect(moneyFields(), findsNWidgets(4));
    expect(
      tester.widget<TextFormField>(moneyFields().at(1)).controller!.text,
      '300.000',
    );

    await tapSimpan(tester);

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    final kePeriode1 = tersimpan.alokasi
        .where((a) => a.kewajibanId == kewajiban[0].id)
        .toList();
    expect(kePeriode1, hasLength(1));
    expect(kePeriode1.single.nominal, 300000);
  });

  testWidgets('Total dirinci dan Sisa belum dibagi selalu terlihat', (
    tester,
  ) async {
    final service = await setupService();
    await pumpForm(tester, service);

    expect(find.text('Total dirinci'), findsOneWidget);
    expect(find.text('Sisa belum dibagi'), findsOneWidget);
    expect(find.text('Rp 0'), findsNWidgets(2));

    await isiNominal(tester, '600000');
    await isiRincian(tester, 1, '250000');

    expect(find.text('Rp 250.000'), findsOneWidget);
    expect(find.text('Rp 350.000'), findsOneWidget);
  });

  testWidgets('sisa belum dibagi boleh > 0 saat simpan', (tester) async {
    final service = await setupService();
    await pumpForm(tester, service);

    await isiNominal(tester, '1000000');
    await isiRincian(tester, 1, '250000');
    await tapSimpan(tester);

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    expect(tersimpan.nominal, 1000000);
    expect(tersimpan.totalDialokasikan, 250000);
    expect(tersimpan.sisaBelumDialokasikan, 750000);
  });

  testWidgets(
    'tanpa Tagihan terbuka menampilkan pesan dan simpan tetap aktif',
    (tester) async {
      final service = await setupService();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 1800000,
      );

      await pumpForm(tester, service);

      expect(
        find.text(
          'Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.',
        ),
        findsOneWidget,
      );
      final tombol = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Simpan Pembayaran'),
      );
      expect(tombol.onPressed, isNotNull);

      await isiNominal(tester, '100000');
      await tapSimpan(tester);

      final tersimpan = (await service.ambilRiwayatPembayaran()).first;
      expect(tersimpan.nominal, 100000);
      expect(tersimpan.alokasi, isEmpty);
      expect(tersimpan.sisaBelumDialokasikan, 100000);
    },
  );

  testWidgets('edit yang mengecilkan nominal meminta konfirmasi potongan', (
    tester,
  ) async {
    final service = await setupService();
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 10),
      nominal: 600000,
    );
    final pembayaran = (await service.ambilRiwayatPembayaran()).first;

    await pumpForm(tester, service, pembayaran: pembayaran);
    await isiNominal(tester, '400000');
    await tapSimpan(tester);

    expect(find.textContaining('Periode 1'), findsWidgets);
    expect(find.textContaining('Rp 200.000'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect((await service.ambilRiwayatPembayaran()).single.nominal, 600000);

    await tapSimpan(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Potong'));
    await tester.pumpAndSettle();

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    expect(tersimpan.nominal, 400000);
    expect(tersimpan.totalDialokasikan, 400000);
  });

  testWidgets('simpan full width, disabled + spinner, lalu pop + SnackBar', (
    tester,
  ) async {
    final repo = _LambatSimpanRepository();
    final service = await setupService(repository: repo);
    await pumpFormLewatNavigasi(tester, service);

    await isiNominal(tester, '600000');
    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();
    final tombol = find.widgetWithText(FilledButton, 'Simpan Pembayaran');
    expect(tester.getSize(tombol).width, greaterThan(400));

    await tester.tap(tombol);
    await tester.pump();

    final sedangSimpan = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(sedangSimpan.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.gerbang.complete();
    await tester.pumpAndSettle();

    expect(find.text('Buka form'), findsOneWidget);
    expect(find.text('Pembayaran tersimpan'), findsOneWidget);
    expect(await service.ambilRiwayatPembayaran(), hasLength(1));
  });

  testWidgets('foto bukti yang ditambah ikut tersimpan', (tester) async {
    final service = await setupService();
    final gateway = _FakeFotoBuktiGateway()..hasil = '/tmp/bukti.jpg';
    await pumpForm(tester, service, fotoGateway: gateway);

    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();

    await isiNominal(tester, '100000');
    await tapSimpan(tester);

    final tersimpan = (await service.ambilRiwayatPembayaran()).single;
    expect(tersimpan.buktiFoto, ['/tmp/bukti.jpg']);
  });

  testWidgets(
    'edit lalu kosongkan semua rincian benar-benar menghapus Alokasi',
    (tester) async {
      final service = await setupService();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 600000,
      );
      final pembayaran = (await service.ambilRiwayatPembayaran()).first;

      await pumpForm(tester, service, pembayaran: pembayaran);
      await isiRincian(tester, 1, '');
      await tapSimpan(tester);

      final tersimpan = (await service.ambilRiwayatPembayaran()).single;
      expect(tersimpan.alokasi, isEmpty);
      expect((await service.ambilKewajiban()).first.totalDialokasikan, 0);
    },
  );

  testWidgets('back dengan isian berubah meminta konfirmasi buang', (
    tester,
  ) async {
    final service = await setupService();
    await pumpFormLewatNavigasi(tester, service);

    await isiNominal(tester, '600000');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Buang pengisian?'), findsOneWidget);
    expect(find.text('Data belum tersimpan.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Catat Pembayaran'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Buang'));
    await tester.pumpAndSettle();

    expect(find.text('Buka form'), findsOneWidget);
    expect(await service.ambilRiwayatPembayaran(), isEmpty);
  });

  testWidgets('back tanpa perubahan langsung keluar', (tester) async {
    final service = await setupService();
    await pumpFormLewatNavigasi(tester, service);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Buang pengisian?'), findsNothing);
    expect(find.text('Buka form'), findsOneWidget);
  });

  testWidgets('gagal memuat Tagihan menampilkan ErrorRetry yang bisa dicoba', (
    tester,
  ) async {
    final repo = _GagalKewajibanRepository();
    final service = await setupService(repository: repo);
    repo.gagal = true;

    await pumpForm(tester, service);

    expect(find.text('Gagal memuat Tagihan.'), findsOneWidget);

    repo.gagal = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Periode 1'), findsOneWidget);
  });
}

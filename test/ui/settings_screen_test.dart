import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/kas_sewa_app.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/dashboard_state.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/services/backup_file_gateway.dart';
import 'package:kassewa/domain/models/backup_sumber.dart';
import 'package:kassewa/domain/services/izin_notifikasi.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/widgets/confirm_dialog.dart';
import 'package:kassewa/ui/core/widgets/money_field.dart';

import '../helpers/fakes.dart';

void main() {
  Future<KasSewaService> setupService() async {
    final service = KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
      namaPemberiSewa: 'Budi',
      identitasMobil: 'B1234CD',
    );
    return service;
  }

  Future<void> bukaPengaturan(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pengaturan'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Pengaturan menampilkan kartu Sewa dengan status dan tarif', (
    tester,
  ) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    expect(find.text('Sewa'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('1 Jan 2026'), findsOneWidget);
    expect(find.text('Rp 600.000 / Periode'), findsOneWidget);
    expect(find.text('Edit Sewa'), findsOneWidget);
    expect(find.text('Ubah Tarif'), findsOneWidget);
    expect(find.text('Nonaktifkan Sewa'), findsOneWidget);
  });

  testWidgets('Pengaturan menampilkan state nonaktif dengan aksi disabled', (
    tester,
  ) async {
    final service = await setupService();
    await service.nonaktifkanPerjanjianSewa(
      tanggalBerakhir: DateTime(2026, 1, 10),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Berakhir'), findsOneWidget);
    expect(find.text('10 Jan 2026'), findsOneWidget);
    expect(find.text('Rp 600.000 / Periode'), findsOneWidget);
    expect(find.textContaining('Sewa sudah nonaktif'), findsOneWidget);
    // Tidak ada tawaran reaktivasi (SCR-41).
    expect(find.textContaining('Aktifkan Sewa'), findsNothing);
    expect(find.textContaining('Reaktivasi'), findsNothing);

    final ubahTarif = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Ubah Tarif'),
    );
    expect(ubahTarif.onPressed, isNull);

    final nonaktifkan = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Nonaktifkan Sewa'),
    );
    expect(nonaktifkan.onPressed, isNull);
  });

  testWidgets('Edit Sewa mengubah identitas, pemberi sewa, dan catatan', (
    tester,
  ) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Edit Sewa'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    // Tanggal mulai dan tarif tidak diubah dari dialog ini.
    expect(
      find.descendant(of: dialog, matching: find.byType(MoneyField)),
      findsNothing,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Tanggal mulai')),
      findsNothing,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Identitas mobil'),
      'D9876EF',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pemberi sewa'),
      'Sari',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Catatan'),
      'Servis rutin tiap 5.000 km',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Sewa diperbarui.'), findsOneWidget);

    final dashboard = await service.lihatDashboard() as DashboardAktif;
    expect(dashboard.perjanjian.identitasMobil, 'D9876EF');
    expect(dashboard.perjanjian.namaPemberiSewa, 'Sari');
    expect(dashboard.perjanjian.catatan, 'Servis rutin tiap 5.000 km');
    expect(dashboard.perjanjian.tarifPerPeriode, 600000);
    expect(dashboard.perjanjian.tanggalMulai, DateTime(2026, 1, 1));
  });

  testWidgets('Ubah Tarif memakai date picker dan MoneyField', (tester) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Ubah Tarif'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text('Ubah Tarif')),
      findsOneWidget,
    );
    expect(find.byType(MoneyField), findsOneWidget);

    await tester.tap(find.text('Tanggal berlaku'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      '750000',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tarif berhasil diubah.'), findsOneWidget);
    expect(find.text('Rp 750.000 / Periode'), findsOneWidget);

    final dashboard = await service.lihatDashboard() as DashboardAktif;
    expect(dashboard.perjanjian.tarifPerPeriode, 750000);

    await _ketukTab(tester, 'Beranda');
    expect(find.text('Periode berjalan'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Rp 750.000 / Periode'), 300);
    expect(find.text('Rp 750.000 / Periode'), findsOneWidget);
  });

  testWidgets('Ubah Tarif menampilkan preview dan konfirmasi status berubah', (
    tester,
  ) async {
    final service = await setupService();
    final periode3 = (await service.ambilKewajiban()).firstWhere(
      (k) => k.nomorPeriode == 3,
    );
    await service.catatPembayaran(
      tanggalBayar: DateTime(2026, 1, 15),
      nominal: 300000,
      alokasi: [
        Alokasi(
          id: 'a1',
          pembayaranId: '',
          kewajibanId: periode3.id,
          nominal: 300000,
        ),
      ],
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Ubah Tarif'));
    await tester.pumpAndSettle();

    // Default tanggal berlaku = hari ini (15 Jan), jadi Periode 1-2 tetap.
    expect(find.textContaining('Periode 1 tetap'), findsOneWidget);
    expect(find.textContaining('Periode 2 tetap'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(MoneyField),
        matching: find.byType(TextFormField),
      ),
      '200000',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode 3'), findsWidgets);
    expect(find.textContaining('Sebagian → Lunas'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    // Konfirmasi menyebut Periode yang statusnya berubah.
    expect(find.byType(ConfirmDialog), findsOneWidget);
    expect(find.textContaining('Periode 3'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Ubah'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tarif berhasil diubah.'), findsOneWidget);

    final ks = await service.ambilKewajiban();
    final p3 = ks.firstWhere((k) => k.nomorPeriode == 3);
    expect(p3.nominalPokok, 200000);
    expect(p3.status, StatusKewajiban.lunas);
  });

  testWidgets('Nonaktifkan Sewa dibatasi hari ini dan memakai konfirmasi', (
    tester,
  ) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.text('Nonaktifkan Sewa'));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateTime(2026, 1, 1));
    expect(picker.lastDate, DateTime(2026, 1, 15));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Nonaktifkan Sewa?'), findsOneWidget);
    expect(
      find.textContaining(
        'Sewa akan berakhir pada 15 Jan 2026. Setelah itu data hanya bisa '
        'dilihat dan Tagihan yang tersisa tetap bisa dibayar.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();

    final masihAktif = await service.lihatDashboard();
    expect(masihAktif, isA<DashboardAktif>());
    expect(find.text('Aktif'), findsOneWidget);

    await tester.tap(find.text('Nonaktifkan Sewa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Nonaktifkan'));
    await tester.pumpAndSettle();

    expect(find.text('Sewa dinonaktifkan.'), findsOneWidget);
    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Berakhir'), findsOneWidget);

    final nonaktif = await service.lihatDashboard();
    expect(nonaktif, isA<DashboardNonaktif>());
    expect((nonaktif as DashboardNonaktif).perjanjian.aktif, isFalse);

    await _ketukTab(tester, 'Beranda');
    expect(find.text('Sewa Nonaktif'), findsOneWidget);
    expect(find.text('Buat Sewa'), findsNothing);
  });
  testWidgets('Pengingat memakai switch + TimeField dan langsung tersimpan', (
    tester,
  ) async {
    final service = await setupService();
    final izin = _FakeIzinNotifikasi(StatusIzinNotifikasi.diizinkan);

    await tester.pumpWidget(KasSewaApp(service: service, izinNotifikasi: izin));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    expect(find.text('Aktifkan'), findsOneWidget);
    expect(find.text('Waktu'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final pengaturan = await service.ambilPengaturanPengingat();
    expect(pengaturan?.aktif, isTrue);
    expect(find.text('Pengingat diperbarui.'), findsOneWidget);

    // Mengubah Waktu lewat TimeField langsung menyimpan tanpa dialog teks.
    await tester.pump(const Duration(seconds: 4));
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('08:00'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(await service.ambilPengaturanPengingat(), isNotNull);
  });

  testWidgets('izin notifikasi ditolak permanen menawarkan pengaturan sistem', (
    tester,
  ) async {
    final service = await setupService();
    final izin = _FakeIzinNotifikasi(StatusIzinNotifikasi.ditolakPermanen);

    await tester.pumpWidget(KasSewaApp(service: service, izinNotifikasi: izin));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    expect(find.textContaining('Izin notifikasi ditolak'), findsOneWidget);
    expect(find.text('Buka pengaturan sistem'), findsOneWidget);
    expect((await service.ambilPengaturanPengingat())?.aktif ?? false, isFalse);

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka pengaturan sistem'));
    await tester.pumpAndSettle();
    expect(izin.bukaPengaturanSistemDipanggil, 1);
  });

  testWidgets('izin ditolak sementara tidak menampilkan pengaturan sistem', (
    tester,
  ) async {
    final service = await setupService();
    final izin = _FakeIzinNotifikasi(StatusIzinNotifikasi.ditolak);

    await tester.pumpWidget(KasSewaApp(service: service, izinNotifikasi: izin));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    expect(find.textContaining('Izin notifikasi ditolak'), findsOneWidget);
    expect(find.text('Buka pengaturan sistem'), findsNothing);
  });

  testWidgets('Tentang membuka halaman versi dan lisensi', (tester) async {
    final service = await setupService();

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.scrollUntilVisible(find.text('Tentang'), 300);
    expect(find.text('Versi 1.0.0'), findsOneWidget);
    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.textContaining('1.0.0'), findsWidgets);
  });

  testWidgets('Ekspor Backup menyimpan arsip dan menampilkan SnackBar', (
    tester,
  ) async {
    final service = await setupService();
    final gateway = _FakeBackupGateway();

    await tester.pumpWidget(KasSewaApp(service: service, gateway: gateway));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.scrollUntilVisible(find.text('Ekspor Backup'), 300);
    await tester.tap(find.text('Ekspor Backup'));
    await tester.pumpAndSettle();

    expect(gateway.disimpan?.versi, BackupData.versiTerbaru);
    expect(find.text('Backup tersimpan.'), findsOneWidget);
  });

  testWidgets('Impor Backup memulihkan data dan me-refresh semua tab', (
    tester,
  ) async {
    final service = await setupService();
    final gateway = _FakeBackupGateway()
      ..isi = BackupSumber(
        backup: BackupData(
          versi: 1,
          perjanjianAktif: PerjanjianSewa(
            id: 'p-baru',
            tanggalMulai: DateTime(2026, 1, 1),
            tarifPerPeriode: 900000,
          ),
        ),
      );

    await tester.pumpWidget(KasSewaApp(service: service, gateway: gateway));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.scrollUntilVisible(find.text('Impor Backup'), 300);
    await tester.tap(find.text('Impor Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Versi 1'), findsOneWidget);
    expect(find.text('Seluruh data saat ini akan diganti.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Impor'));
    await tester.pumpAndSettle();

    expect(find.text('Backup versi 1 dipulihkan.'), findsOneWidget);
    expect(find.text('Rp 900.000 / Periode'), findsOneWidget);

    await _ketukTab(tester, 'Beranda');
    await tester.scrollUntilVisible(find.text('Rp 900.000 / Periode'), 300);
    expect(find.text('Rp 900.000 / Periode'), findsOneWidget);
  });

  testWidgets('Impor Backup versi lebih baru ditolak dengan pesan versinya', (
    tester,
  ) async {
    final service = await setupService();
    final gateway = _FakeBackupGateway()
      ..isi = BackupSumber(backup: BackupData(versi: 2));

    await tester.pumpWidget(KasSewaApp(service: service, gateway: gateway));
    await tester.pumpAndSettle();
    await bukaPengaturan(tester);

    await tester.scrollUntilVisible(find.text('Impor Backup'), 300);
    await tester.tap(find.text('Impor Backup'));
    await tester.pumpAndSettle();

    expect(
      find.text('Backup versi 2 lebih baru dari aplikasi.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Impor'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();

    // Data lama tidak tersentuh.
    final dashboard = await service.lihatDashboard() as DashboardAktif;
    expect(dashboard.perjanjian.tarifPerPeriode, 600000);
  });
}

class _FakeBackupGateway implements BackupFileGateway {
  BackupSumber? isi;
  BackupData? disimpan;

  @override
  Future<BackupSumber?> pilihFileBackup() async => isi;

  @override
  Future<BackupData> pulihkanFoto(BackupSumber sumber) async => sumber.backup;

  @override
  Future<void> simpanBackup(BackupData backup) async {
    disimpan = backup;
  }
}

class _FakeIzinNotifikasi implements IzinNotifikasiGateway {
  _FakeIzinNotifikasi(this._hasil);

  final StatusIzinNotifikasi _hasil;
  int bukaPengaturanSistemDipanggil = 0;

  @override
  Future<StatusIzinNotifikasi> minta() async => _hasil;

  @override
  Future<void> bukaPengaturanSistem() async {
    bukaPengaturanSistemDipanggil += 1;
  }
}

Future<void> _ketukTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/features/settings/import_backup_dialog.dart';

void main() {
  Future<Future<bool>> bukaDialog(
    WidgetTester tester,
    BackupData backup,
  ) async {
    late Future<bool> hasil;
    await tester.pumpWidget(
      MaterialApp(
        theme: KasSewaTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                hasil = ImportBackupDialog.show(context, backup: backup);
              },
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    return hasil;
  }

  testWidgets('dialog menampilkan ringkasan dan konfirmasi replace-all', (
    tester,
  ) async {
    final backup = BackupData(
      versi: 1,
      pembayaran: [
        Pembayaran(
          id: 'pay1',
          perjanjianId: 'p1',
          tanggalBayar: DateTime(2026, 1, 5),
          nominal: 600000,
          buktiFoto: const ['foto-bayar.jpg'],
        ),
      ],
      catatanServis: [
        CatatanServis(
          id: 's1',
          tanggalServis: DateTime(2026, 1, 6),
          jenis: 'Ganti oli',
          biaya: 50000,
          buktiFoto: const ['foto-servis.jpg'],
        ),
      ],
    );

    final hasil = await bukaDialog(tester, backup);

    expect(find.text('Impor Backup'), findsOneWidget);
    expect(find.text('Versi 1'), findsOneWidget);
    expect(find.text('Tagihan 0 · Pembayaran 1'), findsOneWidget);
    expect(find.text('Penyesuaian 0 · Foto bukti 2'), findsOneWidget);
    expect(find.text('Seluruh data saat ini akan diganti.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Impor'));
    await tester.pumpAndSettle();

    expect(await hasil, isTrue);
  });

  testWidgets('versi lebih baru ditolak inline dan aksi impor nonaktif', (
    tester,
  ) async {
    final hasil = await bukaDialog(tester, BackupData(versi: 2));

    expect(find.text('Versi 2'), findsOneWidget);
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

    expect(await hasil, isFalse);
  });
}

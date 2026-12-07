import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../domain/models/backup_data.dart';
import '../../domain/services/backup_file_gateway.dart';

class LocalBackupFileGateway implements BackupFileGateway {
  const LocalBackupFileGateway();

  @override
  Future<String?> pilihFileBackup() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Pilih file backup',
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (result.isEmpty) return null;
    return result.single.path;
  }

  @override
  Future<void> simpanBackup(BackupData backup) async {
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final fileName = 'kassewa_backup_$date.json';
    final bytes = Uint8List.fromList(
      utf8.encode(
        const JsonEncoder.withIndent('  ')
            .convert(Map<String, dynamic>.from(backup)),
      ),
    );
    final uri = await FilePicker.saveFile(
      dialogTitle: 'Simpan Backup',
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
    if (uri == null) return;
    // Some platforms return a URI without writing bytes; ensure file write.
    if (uri.scheme == 'file') {
      final file = File.fromUri(uri);
      if (!await file.exists()) {
        await file.writeAsBytes(bytes);
      }
    }
  }
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/models/backup_data.dart';
import '../../domain/models/backup_sumber.dart';
import '../../domain/services/backup_file_gateway.dart';
import 'backup_arsip.dart';

/// Adapter file picker + file system untuk backup (SCR-46).
///
/// Ekspor menulis satu arsip zip berisi `backup.json` + file foto; impor
/// membaca arsip, memulihkan foto ke folder aplikasi, lalu mengembalikan
/// payload JSON dengan rujukan foto lokal.
class LocalBackupFileGateway implements BackupFileGateway {
  const LocalBackupFileGateway();

  @override
  Future<BackupSumber?> pilihFileBackup() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Pilih arsip backup',
      type: FileType.custom,
      allowedExtensions: const <String>['zip', 'json'],
    );
    if (result.isEmpty) return null;
    final path = result.single.path;
    if (path == null) return null;

    final bytes = await File(path).readAsBytes();
    if (path.toLowerCase().endsWith('.json') || _tampakJson(bytes)) {
      final decoded = utf8.decode(bytes);
      final backup = BackupData.fromJsonString(decoded);
      return BackupSumber(backup: backup, arsip: null);
    }

    final arsip = decodeBackupArsip(bytes);
    return BackupSumber(backup: arsip.backup, arsip: bytes);
  }

  @override
  Future<BackupData> pulihkanFoto(BackupSumber sumber) async {
    final bytes = sumber.arsip == null
        ? null
        : Uint8List.fromList(sumber.arsip!);
    if (bytes == null) return sumber.backup;

    final referenced = sumber.backup.buktiFoto.toSet();
    final folder = await _folderFoto();
    final arsip = decodeBackupArsip(
      bytes,
      tempatkanFoto: (namaEntri, data) {
        if (!referenced.contains(namaEntri)) return null;
        // Dedup by bytes.
        for (final f in folder.listSync().whereType<File>()) {
          try {
            if (f.readAsBytesSync().length == data.length &&
                _bytesSama(f.readAsBytesSync(), data)) {
              return f.path;
            }
          } catch (_) {}
        }
        final file = _fileFotoBaru(folder, namaEntri);
        file.writeAsBytesSync(data, flush: true);
        return file.path;
      },
    );
    return arsip.backup;
  }

  static bool _bytesSama(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Future<void> simpanBackup(BackupData backup) async {
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final fileName = 'kassewa_backup_$date.zip';
    final bytes = encodeBackupArsip(
      backup,
      bacaFoto: (path) {
        final file = File(path);
        if (!file.existsSync()) return null;
        return file.readAsBytesSync();
      },
    );

    final uri = await FilePicker.saveFile(
      dialogTitle: 'Simpan Backup',
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/zip',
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

  Future<Directory> _folderFoto() async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}/bukti_foto');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return folder;
  }

  File _fileFotoBaru(Directory folder, String namaEntri) {
    final nama = namaEntri.split('/').last;
    final file = File('${folder.path}/$nama');
    if (!file.existsSync()) return file;

    final titik = nama.lastIndexOf('.');
    final dasar = titik > 0 ? nama.substring(0, titik) : nama;
    final ekstensi = titik > 0 ? nama.substring(titik) : '';
    return File(
      '${folder.path}/${dasar}_${DateTime.now().microsecondsSinceEpoch}$ekstensi',
    );
  }

  static bool _tampakJson(Uint8List bytes) {
    for (final byte in bytes) {
      if (byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D) {
        continue;
      }
      return byte == 0x7B || byte == 0x5B; // { atau [
    }
    return false;
  }
}

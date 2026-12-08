import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../domain/models/backup_data.dart';

/// Nama entri payload JSON di dalam arsip backup.
const String namaBackupJson = 'backup.json';

/// Folder entri foto di dalam arsip backup.
const String folderFotoArsip = 'bukti_foto';

/// Isi arsip backup: payload JSON + file foto yang dirujuk.
class BackupArsip {
  const BackupArsip({required this.backup, required this.foto});

  final BackupData backup;

  /// Nama entri arsip -> isi file foto.
  final Map<String, Uint8List> foto;
}

/// Mengemas [backup] menjadi satu arsip zip berisi `backup.json` + file foto.
///
/// [bacaFoto] membaca isi file foto dari path yang dirujuk `buktiFoto`; path
/// yang tidak terbaca dilewati dan rujukannya dibiarkan apa adanya.
Uint8List encodeBackupArsip(
  BackupData backup, {
  required Uint8List? Function(String path) bacaFoto,
}) {
  final arsip = Archive();
  final rujukan = <String, String>{};
  final dipakai = <String>{};

  for (final path in backup.buktiFoto) {
    final data = bacaFoto(path);
    if (data == null) continue;
    final namaEntri = _namaEntriUnik(path, dipakai);
    rujukan[path] = namaEntri;
    arsip.addFile(ArchiveFile.bytes(namaEntri, data));
  }

  final payload = _gantiRujukan(Map<String, dynamic>.from(backup), rujukan);
  arsip.addFile(
    ArchiveFile.string(
      namaBackupJson,
      const JsonEncoder.withIndent('  ').convert(payload),
    ),
  );

  return Uint8List.fromList(ZipEncoder().encode(arsip));
}

/// Membaca arsip zip backup dan mengembalikan payload + file fotonya.
///
/// [tempatkanFoto], bila diberikan, dipanggil untuk setiap file foto dan
/// mengembalikan path lokal; rujukan foto di payload ditulis ulang ke path
/// tersebut. Tanpa [tempatkanFoto], rujukan tetap memakai nama entri arsip.
///
/// Melempar [FormatException] bila arsip bukan zip valid atau tidak memuat
/// `backup.json` yang bisa dibaca.
BackupArsip decodeBackupArsip(
  Uint8List bytes, {
  String? Function(String namaEntri, Uint8List data)? tempatkanFoto,
}) {
  final Archive arsip;
  try {
    arsip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FormatException('File backup tidak valid.');
  }

  final fileJson = arsip.findFile(namaBackupJson);
  if (fileJson == null || !fileJson.isFile) {
    throw const FormatException('File backup tidak valid.');
  }

  final Map<String, dynamic> payload;
  try {
    final decoded = jsonDecode(utf8.decode(fileJson.content));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('File backup tidak valid.');
    }
    payload = decoded;
  } on FormatException {
    throw const FormatException('File backup tidak valid.');
  }

  final foto = <String, Uint8List>{};
  final rujukan = <String, String>{};
  for (final entri in arsip) {
    if (!entri.isFile || entri.name == namaBackupJson) continue;
    final data = entri.content;
    foto[entri.name] = data;
    if (tempatkanFoto != null) {
      final path = tempatkanFoto(entri.name, data);
      if (path != null) {
        rujukan[entri.name] = path;
      }
    }
  }

  return BackupArsip(
    backup: BackupData.fromJson(_gantiRujukan(payload, rujukan)),
    foto: foto,
  );
}

String _namaEntriUnik(String path, Set<String> dipakai) {
  final nama = path.split(RegExp(r'[/\\]')).last;
  final titik = nama.lastIndexOf('.');
  final dasar = titik > 0 ? nama.substring(0, titik) : nama;
  final ekstensi = titik > 0 ? nama.substring(titik) : '';

  var kandidat = '$folderFotoArsip/$nama';
  var urutan = 2;
  while (!dipakai.add(kandidat)) {
    kandidat = '$folderFotoArsip/${dasar}_$urutan$ekstensi';
    urutan += 1;
  }
  return kandidat;
}

/// Menulis ulang nilai string di setiap daftar `buktiFoto` memakai [rujukan].
Map<String, dynamic> _gantiRujukan(
  Map<String, dynamic> json,
  Map<String, String> rujukan,
) {
  if (rujukan.isEmpty) return json;

  dynamic ubah(Object? nilai, {required bool foto}) {
    if (nilai is Map) {
      return nilai.map(
        (k, v) => MapEntry(k.toString(), ubah(v, foto: k == 'buktiFoto')),
      );
    }
    if (nilai is List) {
      return nilai.map((e) => ubah(e, foto: foto)).toList();
    }
    if (foto && nilai is String) return rujukan[nilai] ?? nilai;
    return nilai;
  }

  return ubah(json, foto: false) as Map<String, dynamic>;
}

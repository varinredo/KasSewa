import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/services/foto_bukti_gateway.dart';
import 'foto_bukti_processor.dart';

/// Implementasi [FotoBuktiGateway] dengan kamera/galeri dan penyimpanan file.
class FileFotoBuktiGateway implements FotoBuktiGateway {
  FileFotoBuktiGateway({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> ambil(SumberFoto sumber) async {
    final XFile? file = await _picker.pickImage(
      source: sumber == SumberFoto.kamera
          ? ImageSource.camera
          : ImageSource.gallery,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final processed = prosesFotoBukti(bytes);
    if (processed == null) return null;

    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}/bukti_foto');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final tujuan = File(
      '${folder.path}/bukti_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await tujuan.writeAsBytes(processed, flush: true);
    return tujuan.path;
  }

  @override
  Future<void> hapus(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> bersihkanTidakTerpakai(Set<String> referenced) async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}/bukti_foto');
    if (!await folder.exists()) return;
    final refs = referenced.map((p) => File(p).absolute.path).toSet();
    for (final entity in folder.listSync()) {
      if (entity is! File) continue;
      if (await FileSystemEntity.isLink(entity.path)) continue;
      if (refs.contains(File(entity.path).absolute.path)) continue;
      try {
        await entity.delete();
      } catch (_) {}
    }
  }
}

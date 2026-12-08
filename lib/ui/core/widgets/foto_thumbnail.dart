import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Thumbnail Foto Bukti ukuran 64 (DESIGN.md §4.1, A11Y-15).
///
/// Dipakai field foto dan layar detail. Bila [onHapus] diisi, tombol hapus
/// berlabel `Hapus foto <nomor>` tampil di sudut kanan atas.
class FotoThumbnail extends StatelessWidget {
  const FotoThumbnail({
    super.key,
    required this.path,
    required this.nomor,
    this.onHapus,
    this.hapusEnabled = true,
  });

  static const double ukuran = 64;

  final String path;
  final int nomor;
  final VoidCallback? onHapus;
  final bool hapusEnabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: ukuran,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: 'Foto bukti $nomor',
            image: true,
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onHapus != null)
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Hapus foto $nomor',
                onPressed: hapusEnabled ? onHapus : null,
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerHigh,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

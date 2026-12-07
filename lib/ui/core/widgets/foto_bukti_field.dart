import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../data/foto/file_foto_bukti_gateway.dart';
import '../foto_bukti_gateway.dart';
import '../tokens.dart';
import 'inline_error.dart';

/// Field foto bukti: maksimal [maxFotos], thumbnail 64, hapus sebelum simpan.
///
/// Sumber kamera/galeri dipilih lewat bottom sheet. Pemrosesan (resize 1600,
/// JPEG 80, strip EXIF) ada di gateway; [gateway] bisa diganti fake di test.
class FotoBuktiField extends StatefulWidget {
  const FotoBuktiField({
    super.key,
    required this.fotos,
    required this.onChanged,
    this.maxFotos = 3,
    this.enabled = true,
    this.gateway,
  });

  final List<String> fotos;
  final ValueChanged<List<String>> onChanged;
  final int maxFotos;
  final bool enabled;
  final FotoBuktiGateway? gateway;

  @override
  State<FotoBuktiField> createState() => _FotoBuktiFieldState();
}

class _FotoBuktiFieldState extends State<FotoBuktiField> {
  static const double _thumbnail = 64;

  late List<String> _fotos = List.of(widget.fotos);
  late final FotoBuktiGateway _gateway =
      widget.gateway ?? FileFotoBuktiGateway();
  String? _error;
  bool _sibuk = false;

  @override
  void didUpdateWidget(FotoBuktiField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fotos != widget.fotos) {
      _fotos = List.of(widget.fotos);
    }
  }

  Future<void> _tambah() async {
    final sumber = await showModalBottomSheet<SumberFoto>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const ExcludeSemantics(
                child: Icon(Icons.photo_camera_outlined),
              ),
              title: const Text('Kamera'),
              onTap: () => Navigator.of(context).pop(SumberFoto.kamera),
            ),
            ListTile(
              leading: const ExcludeSemantics(
                child: Icon(Icons.photo_library_outlined),
              ),
              title: const Text('Galeri'),
              onTap: () => Navigator.of(context).pop(SumberFoto.galeri),
            ),
          ],
        ),
      ),
    );
    if (sumber == null || !mounted) return;

    setState(() {
      _sibuk = true;
      _error = null;
    });
    try {
      final path = await _gateway.ambil(sumber);
      if (!mounted) return;
      if (path != null) {
        final baru = [..._fotos, path];
        setState(() => _fotos = baru);
        widget.onChanged(List.unmodifiable(baru));
      }
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Gagal menambah foto. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _hapus(int index) async {
    final path = _fotos[index];
    try {
      await _gateway.hapus(path);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Gagal menghapus foto. Coba lagi.');
      }
      return;
    }
    if (!mounted) return;
    final baru = [..._fotos]..removeAt(index);
    setState(() => _fotos = baru);
    widget.onChanged(List.unmodifiable(baru));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_fotos.isNotEmpty) ...[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < _fotos.length; i++) _thumbnailWidget(i),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        OutlinedButton.icon(
          onPressed:
              widget.enabled && !_sibuk && _fotos.length < widget.maxFotos
              ? _tambah
              : null,
          icon: _sibuk
              ? const SizedBox.square(
                  dimension: AppSpacing.lg,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_a_photo_outlined),
          label: const Text('Tambah foto'),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.xs),
          InlineError(_error!),
        ],
      ],
    );
  }

  Widget _thumbnailWidget(int index) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: _thumbnail,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: 'Foto bukti ${index + 1}',
            image: true,
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Image.file(
                  File(_fotos[index]),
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
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: 'Hapus foto ${index + 1}',
              onPressed: widget.enabled ? () => _hapus(index) : null,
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

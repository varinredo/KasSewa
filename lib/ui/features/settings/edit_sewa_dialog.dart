import 'package:material_ui/material_ui.dart';

import '../../../domain/models/perjanjian_sewa.dart';
import '../../core/tokens.dart';

/// Dialog `Edit Sewa` (DESIGN.md §4.3, SCR-64): hanya identitas mobil,
/// pemberi sewa, dan catatan. Tanggal mulai dan tarif tidak diubah di sini.
class EditSewaDialog extends StatefulWidget {
  const EditSewaDialog({
    super.key,
    required this.perjanjian,
    required this.onSimpan,
  });

  final PerjanjianSewa perjanjian;
  final Future<String?> Function({
    String? namaPemberiSewa,
    String? identitasMobil,
    String? catatan,
  })
  onSimpan;

  @override
  State<EditSewaDialog> createState() => _EditSewaDialogState();
}

class _EditSewaDialogState extends State<EditSewaDialog> {
  late final TextEditingController _identitasController;
  late final TextEditingController _pemberiSewaController;
  late final TextEditingController _catatanController;
  String? _error;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _identitasController = TextEditingController(
      text: widget.perjanjian.identitasMobil ?? '',
    );
    _pemberiSewaController = TextEditingController(
      text: widget.perjanjian.namaPemberiSewa ?? '',
    );
    _catatanController = TextEditingController(
      text: widget.perjanjian.catatan ?? '',
    );
  }

  @override
  void dispose() {
    _identitasController.dispose();
    _pemberiSewaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() {
      _menyimpan = true;
      _error = null;
    });
    final error = await widget.onSimpan(
      namaPemberiSewa: _pemberiSewaController.text,
      identitasMobil: _identitasController.text,
      catatan: _catatanController.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _menyimpan = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Edit Sewa'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _identitasController,
              enabled: !_menyimpan,
              decoration: const InputDecoration(
                labelText: 'Identitas mobil',
                hintText: 'Contoh: B1234CD',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _pemberiSewaController,
              enabled: !_menyimpan,
              decoration: const InputDecoration(labelText: 'Pemberi sewa'),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _catatanController,
              enabled: !_menyimpan,
              decoration: const InputDecoration(labelText: 'Catatan'),
              maxLines: 3,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _menyimpan ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _menyimpan ? null : _simpan,
          child: _menyimpan
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

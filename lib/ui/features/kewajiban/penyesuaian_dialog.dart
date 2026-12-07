import 'package:material_ui/material_ui.dart';

import '../../../domain/models/penyesuaian.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/money_field.dart';
import 'penyesuaian_labels.dart';

class PenyesuaianDraft {
  const PenyesuaianDraft({
    required this.tipe,
    required this.nominal,
    required this.alasan,
    required this.tanggalPenyesuaian,
    this.catatan,
  });

  final TipePenyesuaian tipe;
  final int nominal;
  final String alasan;
  final DateTime tanggalPenyesuaian;
  final String? catatan;
}

class PenyesuaianDialog extends StatefulWidget {
  const PenyesuaianDialog({
    super.key,
    required this.onSimpan,
    this.penyesuaian,
  });

  final Penyesuaian? penyesuaian;
  final Future<void> Function(PenyesuaianDraft draft) onSimpan;

  @override
  State<PenyesuaianDialog> createState() => _PenyesuaianDialogState();
}

class _PenyesuaianDialogState extends State<PenyesuaianDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nominalController;
  late final TextEditingController _alasanController;
  late final TextEditingController _catatanController;
  late TipePenyesuaian _tipe;
  late DateTime _tanggal;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.penyesuaian != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.penyesuaian;
    _tipe = awal?.tipe ?? TipePenyesuaian.potongan;
    _tanggal = awal?.tanggalPenyesuaian ?? _hariIni();
    _nominalController = TextEditingController(
      text: awal == null ? '' : formatRibuan(awal.nominal),
    );
    _alasanController = TextEditingController(text: awal?.alasan ?? '');
    _catatanController = TextEditingController(text: awal?.catatan ?? '');
  }

  static DateTime _hariIni() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _alasanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal Penyesuaian',
    );
    if (picked != null) {
      setState(() {
        _tanggal = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final nominal = parseRupiah(_nominalController.text);
    if (nominal == null || nominal <= 0) return;
    final catatan = _catatanController.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSimpan(
        PenyesuaianDraft(
          tipe: _tipe,
          nominal: nominal,
          alasan: _alasanController.text.trim(),
          tanggalPenyesuaian: _tanggal,
          catatan: catatan.isEmpty ? null : catatan,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Gagal menyimpan Penyesuaian. Coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(_isEdit ? 'Edit Penyesuaian' : 'Tambah Penyesuaian'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<TipePenyesuaian>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: TipePenyesuaian.potongan,
                    label: Text(labelTipePotongan),
                  ),
                  ButtonSegment(
                    value: TipePenyesuaian.biayaTambahan,
                    label: Text(labelTipeBiayaTambahan),
                  ),
                ],
                selected: {_tipe},
                onSelectionChanged: _saving
                    ? null
                    : (value) => setState(() => _tipe = value.first),
              ),
              const SizedBox(height: AppSpacing.md),
              MoneyField(controller: _nominalController, label: 'Nominal'),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _alasanController,
                decoration: const InputDecoration(labelText: 'Alasan'),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Alasan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal Penyesuaian'),
                subtitle: Text(formatTanggal(_tanggal)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _saving ? null : _pilihTanggal,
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
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _simpan,
          child: _saving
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

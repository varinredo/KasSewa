import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../core/formatters.dart';
import '../../../domain/services/foto_bukti_gateway.dart';
import '../../../data/foto/file_foto_bukti_gateway.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/foto_bukti_field.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/money_field.dart';
import 'penyesuaian_labels.dart';

class PenyesuaianDraft {
  const PenyesuaianDraft({
    required this.tipe,
    required this.nominal,
    required this.alasan,
    required this.tanggalPenyesuaian,
    this.catatan,
    this.buktiFoto = const <String>[],
  });

  final TipePenyesuaian tipe;
  final int nominal;
  final String alasan;
  final DateTime tanggalPenyesuaian;
  final String? catatan;
  final List<String> buktiFoto;
}

class PenyesuaianDialog extends StatefulWidget {
  const PenyesuaianDialog({
    super.key,
    required this.kewajiban,
    required this.onSimpan,
    required this.hariIni,
    this.penyesuaian,
    this.fotoGateway,
  });

  final Kewajiban kewajiban;
  final Penyesuaian? penyesuaian;
  final DateTime hariIni;
  final Future<void> Function(PenyesuaianDraft draft) onSimpan;
  final FotoBuktiGateway? fotoGateway;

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
  late List<String> _fotos;
  final List<String> _fotoDihapus = <String>[];
  late final FotoBuktiGateway _fotoGateway =
      widget.fotoGateway ?? FileFotoBuktiGateway();
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.penyesuaian != null;

  /// Total Tagihan tanpa Penyesuaian yang sedang diedit, sehingga potongan
  /// baru tidak boleh melebihi nilai ini (SCR-49).
  int get _maksPotongan {
    var total = widget.kewajiban.totalJatuhTempo;
    final awal = widget.penyesuaian;
    if (awal != null) {
      total -= awal.tipe == TipePenyesuaian.potongan
          ? -awal.nominal
          : awal.nominal;
    }
    return total < 0 ? 0 : total;
  }

  @override
  void initState() {
    super.initState();
    final awal = widget.penyesuaian;
    _tipe = awal?.tipe ?? TipePenyesuaian.potongan;
    _tanggal = awal?.tanggalPenyesuaian ?? tanggalSaja(widget.hariIni);
    _fotos = List.of(awal?.buktiFoto ?? const <String>[]);
    _nominalController = TextEditingController(
      text: awal == null ? '' : formatRibuan(awal.nominal),
    );
    _alasanController = TextEditingController(text: awal?.alasan ?? '');
    _catatanController = TextEditingController(text: awal?.catatan ?? '');
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _alasanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<bool> _konfirmasiBilaLunas() async {
    if (widget.kewajiban.status != StatusKewajiban.lunas) return true;
    return ConfirmDialog.show(
      context,
      title: 'Tagihan sudah Lunas?',
      message:
          'Periode ${widget.kewajiban.nomorPeriode} sudah Lunas. Menyimpan Penyesuaian ini akan menghitung ulang status Tagihan dan dapat membukanya kembali.',
      confirmLabel: 'Simpan',
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final nominal = parseRupiah(_nominalController.text);
    if (nominal == null || nominal <= 0) return;
    if (_tipe == TipePenyesuaian.potongan && nominal > _maksPotongan) {
      setState(() => _error = 'Potongan melebihi total Tagihan.');
      return;
    }
    if (!await _konfirmasiBilaLunas() || !mounted) return;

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
          buktiFoto: List.unmodifiable(_fotos),
        ),
      );
      if (mounted) {
        for (final path in _fotoDihapus) {
          try {
            await _fotoGateway.hapus(path);
          } catch (_) {}
        }
        _fotoDihapus.clear();
        if (!mounted) return;
        Navigator.of(context).pop(true);
      }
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
                    : (value) => setState(() {
                        _tipe = value.first;
                        _error = null;
                      }),
              ),
              const SizedBox(height: AppSpacing.md),
              MoneyField(
                controller: _nominalController,
                label: 'Nominal',
                helperText: _tipe == TipePenyesuaian.potongan
                    ? 'Maksimal ${formatRupiah(_maksPotongan)}'
                    : null,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _alasanController,
                decoration: const InputDecoration(labelText: 'Alasan'),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Alasan wajib diisi.';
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
              const SizedBox(height: AppSpacing.sm),
              DateField(
                label: 'Tanggal',
                value: _tanggal,
                onChanged: _saving
                    ? null
                    : (picked) => setState(
                        () => _tanggal = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Foto bukti (opsional)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              FotoBuktiField(
                fotos: _fotos,
                gateway: widget.fotoGateway,
                enabled: !_saving,
                onChanged: (dynamic fotos, [dynamic removed]) {
                  setState(() => _fotos = (fotos as List<String>));
                  if (removed != null) {
                    _fotoDihapus.addAll(removed as List<String>);
                  }
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                InlineError(_error!),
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
              ? const SizedBox.square(
                  dimension: AppSpacing.lg,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

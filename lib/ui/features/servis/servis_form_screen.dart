import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/catatan_servis.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../../core/formatters.dart';
import '../../../domain/services/foto_bukti_gateway.dart';
import '../../../data/foto/file_foto_bukti_gateway.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/foto_bukti_field.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/success_snack_bar.dart';

/// Form Catat/Edit Servis (DESIGN.md §6.6, SCR-34–SCR-38).
///
/// Wajib jenis/tanggal/biaya; keterangan dan foto opsional. Bila ditautkan ke
/// Tagihan, satu Servis menghasilkan tepat satu Penyesuaian `Biaya tambahan`.
/// Saat mengedit [servis], tautan Penyesuaian ikut diperbarui oleh service.
class ServisFormScreen extends StatefulWidget {
  const ServisFormScreen({
    super.key,
    required this.service,
    this.servis,
    this.fotoGateway,
  });

  final KasSewaService service;
  final CatatanServis? servis;
  final FotoBuktiGateway? fotoGateway;

  @override
  State<ServisFormScreen> createState() => _ServisFormScreenState();
}

class _ServisFormScreenState extends State<ServisFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jenisController = TextEditingController();
  final _biayaController = TextEditingController();
  final _keteranganController = TextEditingController();
  late DateTime _tanggal;
  late final DateTime _awalTanggal;
  late final String _awalJenis;
  late final int _awalBiaya;
  late final String _awalKeterangan;
  late final List<String> _awalFoto;
  List<String> _foto = const [];
  final List<String> _fotoDihapus = <String>[];
  late final FotoBuktiGateway _fotoGateway =
      widget.fotoGateway ?? FileFotoBuktiGateway();
  List<Kewajiban> _kewajiban = const [];
  Penyesuaian? _penyesuaianTertaut;
  Kewajiban? _tagihanTertaut;
  bool _loading = true;
  bool _saving = false;
  bool _tautkan = false;
  Kewajiban? _kewajibanTertaut;
  String? _loadError;
  String? _error;

  bool get _isEdit => widget.servis != null;

  /// DESIGN §6.6: ada isian yang berbeda dari data awal.
  bool get _adaPerubahan {
    if (_loading) return false;
    if (_tanggal != _awalTanggal) return true;
    if (_jenisController.text != _awalJenis) return true;
    if ((parseRupiah(_biayaController.text) ?? 0) != _awalBiaya) return true;
    if (_keteranganController.text != _awalKeterangan) return true;
    if (!listEquals(_foto, _awalFoto)) return true;
    if (!_isEdit && (_tautkan || _kewajibanTertaut != null)) return true;
    return false;
  }

  Future<void> _konfirmasiBuang() async {
    final buang = await ConfirmDialog.show(
      context,
      title: 'Buang pengisian?',
      message: 'Data belum tersimpan.',
      confirmLabel: 'Buang',
      destructive: true,
    );
    if (buang && mounted) Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    final servis = widget.servis;
    if (servis != null) {
      _tanggal = servis.tanggalServis;
      _jenisController.text = servis.jenis;
      _biayaController.text = formatRibuan(servis.biaya);
      _keteranganController.text = servis.keterangan ?? '';
      _foto = List.of(servis.buktiFoto);
    } else {
      final now = widget.service.clock.today();
      _tanggal = DateTime(now.year, now.month, now.day);
    }
    _awalTanggal = _tanggal;
    _awalJenis = _jenisController.text;
    _awalBiaya = parseRupiah(_biayaController.text) ?? 0;
    _awalKeterangan = _keteranganController.text;
    _awalFoto = List.of(_foto);
    _jenisController.addListener(_onFieldChanged);
    _biayaController.addListener(_onFieldChanged);
    _keteranganController.addListener(_onFieldChanged);
    _muatKewajiban();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _jenisController.removeListener(_onFieldChanged);
    _biayaController.removeListener(_onFieldChanged);
    _keteranganController.removeListener(_onFieldChanged);
    _jenisController.dispose();
    _biayaController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _muatKewajiban() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final list = await widget.service.ambilKewajiban();
      Penyesuaian? penyesuaianTertaut;
      Kewajiban? tagihanTertaut;
      final servis = widget.servis;
      if (servis != null) {
        final tautan = (await widget.service.ambilTautanServis())[servis.id];
        penyesuaianTertaut = tautan?.penyesuaian;
        tagihanTertaut = tautan?.kewajiban;
      }
      if (!mounted) return;
      setState(() {
        _kewajiban = [...list]
          ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
        _penyesuaianTertaut = penyesuaianTertaut;
        _tagihanTertaut = tagihanTertaut;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pilihPeriode() async {
    final dipilih = await showModalBottomSheet<Kewajiban>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Pilih Periode',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _kewajiban.length,
                  itemBuilder: (context, index) {
                    final kewajiban = _kewajiban[index];
                    return ListTile(
                      title: Text('Periode ${kewajiban.nomorPeriode}'),
                      subtitle: Text(
                        'Jatuh tempo ${formatTanggal(kewajiban.jatuhTempo)}'
                        ' · ${formatRupiah(kewajiban.totalJatuhTempo)}',
                      ),
                      trailing: StatusChip(status: kewajiban.status),
                      onTap: () => Navigator.of(context).pop(kewajiban),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (dipilih == null || !mounted) return;

    if (dipilih.status == StatusKewajiban.lunas) {
      final yakin = await ConfirmDialog.show(
        context,
        title: 'Tambahkan ke Tagihan Lunas?',
        message:
            'Periode ${dipilih.nomorPeriode} sudah Lunas. Menambahkan biaya '
            'Servis ini akan membuat status Tagihan terbuka kembali.',
        confirmLabel: 'Lanjutkan',
      );
      if (!yakin || !mounted) return;
    }
    setState(() => _kewajibanTertaut = dipilih);
  }

  String? _validasiJenis(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Jenis servis wajib diisi.';
    return null;
  }

  String? _validasiBiaya(String? value) {
    final nominal = parseRupiah(value ?? '');
    if (nominal == null || nominal <= 0) return 'Biaya harus lebih dari 0.';
    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tautkan && _kewajibanTertaut == null) {
      setState(() => _error = 'Pilih Periode terlebih dahulu.');
      return;
    }

    final biaya = parseRupiah(_biayaController.text) ?? 0;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final servis = widget.servis;
      if (servis != null) {
        await widget.service.editCatatanServis(
          first: servis,
          tanggalServis: _tanggal,
          jenis: _jenisController.text.trim(),
          biaya: biaya,
          keterangan: _keteranganController.text,
          buktiFoto: _foto,
        );
      } else {
        await widget.service.tambahCatatanServis(
          tanggalServis: _tanggal,
          jenis: _jenisController.text.trim(),
          biaya: biaya,
          keterangan: _keteranganController.text,
          buktiFoto: _foto,
          kewajiban: _tautkan ? _kewajibanTertaut : null,
        );
      }
      if (!mounted) return;
      for (final path in _fotoDihapus) {
        try {
          await _fotoGateway.hapus(path);
        } catch (_) {}
      }
      _fotoDihapus.clear();
      if (!mounted) return;
      SuccessSnackBar.show(context, 'Servis tersimpan');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan Servis. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_adaPerubahan,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _konfirmasiBuang();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Edit Servis' : 'Catat Servis')),
        body: SafeArea(
          child: ContentWidth(
            child: _loading
                ? const LoadingView(message: 'Memuat Tagihan...')
                : _loadError != null
                ? ErrorRetry(
                    message: 'Gagal memuat Tagihan.',
                    details: _loadError,
                    onRetry: _muatKewajiban,
                  )
                : _buildForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _jenisController,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Jenis servis'),
              textCapitalization: TextCapitalization.sentences,
              validator: _validasiJenis,
            ),
            const SizedBox(height: AppSpacing.sm),
            DateField(
              label: 'Tanggal',
              value: _tanggal,
              onChanged: _saving
                  ? null
                  : (tanggal) => setState(() => _tanggal = tanggal),
            ),
            const SizedBox(height: AppSpacing.sm),
            MoneyField(
              controller: _biayaController,
              label: 'Biaya',
              enabled: !_saving,
              validator: _validasiBiaya,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _keteranganController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Foto bukti (opsional)', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            FotoBuktiField(
              fotos: _foto,
              maxFotos: 3,
              enabled: !_saving,
              gateway: widget.fotoGateway,
              onChanged: (dynamic fotos, [dynamic removed]) {
                setState(() => _foto = (fotos as List<String>));
                if (removed != null) {
                  _fotoDihapus.addAll(removed as List<String>);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_isEdit) ...[
              if (_tagihanTertaut != null && _penyesuaianTertaut != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tagihan terkait'),
                  subtitle: Text(
                    'Periode ${_tagihanTertaut!.nomorPeriode}'
                    ' · ${formatRupiah(_penyesuaianTertaut!.nominal)}',
                  ),
                  trailing: StatusChip(status: _tagihanTertaut!.status),
                )
              else
                const Text('Servis ini tidak tertaut ke Tagihan.'),
            ] else ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tambahkan ke Tagihan'),
                value: _tautkan,
                onChanged: (_kewajiban.isEmpty || _saving)
                    ? null
                    : (value) => setState(() {
                        _tautkan = value;
                        if (!value) _kewajibanTertaut = null;
                      }),
              ),
              if (_tautkan)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pilih Periode'),
                  subtitle: Text(
                    _kewajibanTertaut == null
                        ? 'Belum dipilih'
                        : 'Periode ${_kewajibanTertaut!.nomorPeriode}'
                              ' · ${formatRupiah(_kewajibanTertaut!.totalJatuhTempo)}',
                  ),
                  trailing: const ExcludeSemantics(
                    child: Icon(Icons.chevron_right),
                  ),
                  onTap: _saving ? null : _pilihPeriode,
                ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineError(_error!),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _simpan,
              child: _saving
                  ? const SizedBox.square(
                      dimension: AppSpacing.lg,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Servis'),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

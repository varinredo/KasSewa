import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/pembayaran.dart';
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
import '../../core/widgets/success_snack_bar.dart';

/// Form catat/edit Pembayaran (DESIGN.md §6.5).
class PembayaranFormScreen extends StatefulWidget {
  const PembayaranFormScreen({
    super.key,
    required this.service,
    this.pembayaran,
    this.fotoGateway,
  });

  final KasSewaService service;
  final Pembayaran? pembayaran;
  final FotoBuktiGateway? fotoGateway;

  @override
  State<PembayaranFormScreen> createState() => _PembayaranFormScreenState();
}

class _PembayaranFormScreenState extends State<PembayaranFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _catatanController = TextEditingController();
  final Map<String, TextEditingController> _alokasiControllers = {};
  late DateTime _tanggal;
  late List<String> _fotoBukti;
  final List<String> _fotoDihapus = <String>[];
  late final FotoBuktiGateway _fotoGateway =
      widget.fotoGateway ?? FileFotoBuktiGateway();
  late final DateTime _awalTanggal;
  late final int _awalNominal;
  late final String _awalCatatan;
  late final List<String> _awalFoto;
  late final Map<String, int> _awalAlokasi;
  List<Kewajiban> _kewajiban = const [];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _error;

  bool get _isEdit => widget.pembayaran != null;

  /// SCR-24/DESIGN §6.5: ada isian yang berbeda dari data awal.
  bool get _adaPerubahan {
    if (_loading) return false;
    if (_tanggal != _awalTanggal) return true;
    if ((parseRupiah(_nominalController.text) ?? 0) != _awalNominal) {
      return true;
    }
    if (_catatanController.text != _awalCatatan) return true;
    if (!listEquals(_fotoBukti, _awalFoto)) return true;
    final alokasiSekarang = <String, int>{};
    for (final k in _kewajibanTampil) {
      final nilai = _nilaiAlokasi(k);
      if (nilai > 0) alokasiSekarang[k.id] = nilai;
    }
    return !mapEquals(alokasiSekarang, _awalAlokasi);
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

  DateTime _hariIni() => tanggalSaja(widget.service.clock.today());

  List<Kewajiban> get _kewajibanTampil {
    final dialokasikanIds =
        widget.pembayaran?.alokasi.map((a) => a.kewajibanId).toSet() ??
        <String>{};
    return _kewajiban
        .where((k) => k.sisa > 0 || dialokasikanIds.contains(k.id))
        .toList()
      ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
  }

  /// Alokasi lama Pembayaran ini ke [kewajiban] saat edit.
  int _alokasiLama(Kewajiban kewajiban) {
    final pembayaran = widget.pembayaran;
    if (pembayaran == null) return 0;
    return pembayaran.alokasi
        .where((a) => a.kewajibanId == kewajiban.id)
        .fold<int>(0, (total, a) => total + a.nominal);
  }

  /// Sisa Tagihan + Alokasi lama, karena sisa sudah memperhitungkan Pembayaran
  /// yang sedang diedit.
  int _kapasitas(Kewajiban kewajiban) =>
      kewajiban.sisa + _alokasiLama(kewajiban);

  int _nilaiAlokasi(Kewajiban kewajiban) =>
      parseRupiah(_alokasiControllers[kewajiban.id]?.text ?? '') ?? 0;

  int get _totalAlokasi =>
      _kewajibanTampil.fold<int>(0, (total, k) => total + _nilaiAlokasi(k));

  int get _sisaBelumDibagi =>
      (parseRupiah(_nominalController.text) ?? 0) - _totalAlokasi;

  @override
  void initState() {
    super.initState();
    final pembayaran = widget.pembayaran;
    _tanggal = pembayaran?.tanggalBayar ?? _hariIni();
    _fotoBukti = List.of(pembayaran?.buktiFoto ?? const <String>[]);
    if (pembayaran != null) {
      _nominalController.text = formatRibuan(pembayaran.nominal);
      _catatanController.text = pembayaran.catatan ?? '';
    }
    _awalTanggal = _tanggal;
    _awalNominal = pembayaran?.nominal ?? 0;
    _awalCatatan = _catatanController.text;
    _awalFoto = List.of(_fotoBukti);
    final awalAlokasi = <String, int>{};
    for (final a in pembayaran?.alokasi ?? const <Alokasi>[]) {
      if (a.nominal <= 0) continue;
      awalAlokasi[a.kewajibanId] =
          (awalAlokasi[a.kewajibanId] ?? 0) + a.nominal;
    }
    _awalAlokasi = awalAlokasi;
    _nominalController.addListener(_recompute);
    _catatanController.addListener(_recompute);
    _muatKewajiban();
  }

  Future<void> _muatKewajiban() async {
    if (!_loading) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final list = await widget.service.ambilKewajiban();
      if (!mounted) return;
      for (final k in list) {
        _alokasiControllers.putIfAbsent(k.id, () {
          final controller = TextEditingController();
          controller.addListener(_recompute);
          return controller;
        });
      }
      final pembayaran = widget.pembayaran;
      if (pembayaran != null) {
        final perKewajiban = <String, int>{};
        for (final a in pembayaran.alokasi) {
          perKewajiban[a.kewajibanId] =
              (perKewajiban[a.kewajibanId] ?? 0) + a.nominal;
        }
        for (final entry in perKewajiban.entries) {
          final controller = _alokasiControllers[entry.key];
          if (controller != null && entry.value > 0) {
            controller.text = formatRibuan(entry.value);
          }
        }
      }
      setState(() {
        _kewajiban = list;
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

  void _recompute() {
    if (!mounted) return;
    setState(() {
      if (_error != null && !_saving) _error = null;
    });
  }

  @override
  void dispose() {
    _nominalController.removeListener(_recompute);
    _nominalController.dispose();
    _catatanController.removeListener(_recompute);
    _catatanController.dispose();
    for (final controller in _alokasiControllers.values) {
      controller.removeListener(_recompute);
      controller.dispose();
    }
    super.dispose();
  }

  /// FIFO hanya saat tombol ditekan; perubahan nominal tidak mengisi ulang
  /// (SCR-28).
  void _isiOtomatisFifo() {
    final nominal = parseRupiah(_nominalController.text) ?? 0;
    for (final controller in _alokasiControllers.values) {
      controller.text = '';
    }
    if (nominal > 0) {
      var sisa = nominal;
      for (final k in _kewajibanTampil) {
        if (sisa <= 0) break;
        final kapasitas = _kapasitas(k);
        if (kapasitas <= 0) continue;
        final alokasi = kapasitas < sisa ? kapasitas : sisa;
        _alokasiControllers[k.id]!.text = formatRibuan(alokasi);
        sisa -= alokasi;
      }
    }
    _recompute();
  }

  String? _errorKapasitas() {
    for (final k in _kewajibanTampil) {
      if (_nilaiAlokasi(k) > _kapasitas(k)) {
        return 'Rincian Periode ${k.nomorPeriode} melebihi sisa Tagihan.';
      }
    }
    return null;
  }

  /// Alokasi per Tagihan digabung menjadi satu baris saat simpan (SCR-65).
  List<Alokasi> _alokasiTergabung() {
    final perKewajiban = <String, int>{};
    for (final k in _kewajibanTampil) {
      final nilai = _nilaiAlokasi(k);
      if (nilai > 0) {
        perKewajiban[k.id] = (perKewajiban[k.id] ?? 0) + nilai;
      }
    }
    return [
      for (final entry in perKewajiban.entries)
        Alokasi(
          id: '',
          pembayaranId: widget.pembayaran?.id ?? '',
          kewajibanId: entry.key,
          nominal: entry.value,
        ),
    ];
  }

  /// Potongan diambil dari baris terakhir (Periode terbesar) lebih dulu.
  List<({Kewajiban kewajiban, int nominal})> _rencanaPemotongan(int kelebihan) {
    final hasil = <({Kewajiban kewajiban, int nominal})>[];
    for (final k in _kewajibanTampil.reversed) {
      if (kelebihan <= 0) break;
      final nilai = _nilaiAlokasi(k);
      final potong = nilai < kelebihan ? nilai : kelebihan;
      if (potong > 0) {
        hasil.add((kewajiban: k, nominal: potong));
        kelebihan -= potong;
      }
    }
    return hasil;
  }

  void _potongRincian(List<({Kewajiban kewajiban, int nominal})> potongan) {
    for (final p in potongan) {
      final sisa = _nilaiAlokasi(p.kewajiban) - p.nominal;
      _alokasiControllers[p.kewajiban.id]!.text = sisa > 0
          ? formatRibuan(sisa)
          : '';
    }
  }

  Future<bool> _konfirmasiPotongan(int total, int nominal) {
    final potongan = _rencanaPemotongan(total - nominal);
    final daftar = potongan
        .map(
          (p) =>
              'Periode ${p.kewajiban.nomorPeriode} ${formatRupiah(p.nominal)}',
        )
        .join(', ');
    return ConfirmDialog.show(
      context,
      title: 'Potong rincian?',
      message:
          'Nominal ${formatRupiah(nominal)} lebih kecil dari total rincian ${formatRupiah(total)}. Rincian yang dipotong: $daftar.',
      confirmLabel: 'Potong',
    );
  }

  Future<void> _simpan() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    final nominal = parseRupiah(_nominalController.text) ?? 0;

    final errorKapasitas = _errorKapasitas();
    if (errorKapasitas != null) {
      setState(() => _error = errorKapasitas);
      return;
    }

    if (_totalAlokasi > nominal) {
      if (!_isEdit) {
        setState(() => _error = 'Total rincian melebihi nominal.');
        return;
      }
      final total = _totalAlokasi;
      final potongan = _rencanaPemotongan(total - nominal);
      final lanjut = await _konfirmasiPotongan(total, nominal);
      if (!lanjut || !mounted) return;
      _potongRincian(potongan);
      if (_totalAlokasi > nominal) return;
    }

    final alokasi = _alokasiTergabung();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_isEdit) {
        await widget.service.editPembayaran(
          id: widget.pembayaran!.id,
          tanggalBayar: _tanggal,
          nominal: nominal,
          catatan: _catatanController.text,
          // Saat edit, daftar kosong berarti "hapus semua rincian", bukan
          // "pertahankan rincian lama" (SCR-24).
          alokasi: alokasi,
          buktiFoto: _fotoBukti,
        );
      } else {
        await widget.service.catatPembayaran(
          tanggalBayar: _tanggal,
          nominal: nominal,
          catatan: _catatanController.text,
          alokasi: alokasi.isEmpty ? null : alokasi,
          buktiFoto: _fotoBukti,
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
      SuccessSnackBar.show(context, 'Pembayaran tersimpan');
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan Pembayaran. Coba lagi.';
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
        appBar: AppBar(
          title: Text(_isEdit ? 'Edit Pembayaran' : 'Catat Pembayaran'),
        ),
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
    final nominalStyle = AppTypography.tabularFigures(
      theme.textTheme.bodyMedium ?? const TextStyle(),
    );
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DateField(
              label: 'Tanggal bayar',
              value: _tanggal,
              firstDate: DateTime(2000),
              lastDate: _hariIni(),
              onChanged: _saving
                  ? null
                  : (picked) => setState(() => _tanggal = tanggalSaja(picked)),
            ),
            const SizedBox(height: AppSpacing.sm),
            MoneyField(
              controller: _nominalController,
              label: 'Nominal',
              hero: true,
              enabled: !_saving,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _catatanController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Foto bukti (opsional)', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            FotoBuktiField(
              fotos: _fotoBukti,
              gateway: widget.fotoGateway,
              enabled: !_saving,
              onChanged: (dynamic fotos, [dynamic removed]) {
                setState(() => _fotoBukti = (fotos as List<String>));
                if (removed != null) {
                  _fotoDihapus.addAll(removed as List<String>);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text('Rincian', style: theme.textTheme.titleMedium),
                TextButton(
                  onPressed: _saving ? null : _isiOtomatisFifo,
                  child: const Text('Isi otomatis'),
                ),
              ],
            ),
            if (_kewajibanTampil.isEmpty)
              Text(
                'Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final k in _kewajibanTampil)
                _buildBarisRincian(k, nominalStyle),
            const SizedBox(height: AppSpacing.sm),
            _buildRingkasan('Total dirinci', _totalAlokasi),
            _buildRingkasan('Sisa belum dibagi', _sisaBelumDibagi),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineError(_error!),
            ],
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _simpan,
                child: _saving
                    ? const SizedBox.square(
                        dimension: AppSpacing.lg,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Pembayaran'),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildBarisRincian(Kewajiban k, TextStyle nominalStyle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Periode ${k.nomorPeriode}'),
                Text('Sisa ${formatRupiah(k.sisa)}', style: nominalStyle),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: MoneyField(
              controller: _alokasiControllers[k.id]!,
              label: 'Rincian',
              enabled: !_saving,
              validator: (_) => null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasan(String label, int nilai) {
    final theme = Theme.of(context);
    final style = AppTypography.tabularFigures(
      theme.textTheme.bodyMedium ?? const TextStyle(),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Text(label),
          Text(formatRupiah(nilai), style: style, textAlign: TextAlign.end),
        ],
      ),
    );
  }
}

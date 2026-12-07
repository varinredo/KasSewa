import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/pembayaran.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_field.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.service, this.pembayaran});

  final KasSewaService service;
  final Pembayaran? pembayaran;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _tanggal;
  final _nominalController = TextEditingController();
  final _catatanController = TextEditingController();
  List<Kewajiban> _kewajiban = [];
  final Map<String, TextEditingController> _alokasiControllers = {};
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _error;

  bool get _isEdit => widget.pembayaran != null;

  List<Kewajiban> get _kewajibanTampil {
    final dialokasikanIds =
        widget.pembayaran?.alokasi.map((a) => a.kewajibanId).toSet() ??
        <String>{};
    final list =
        _kewajiban
            .where((k) => k.sisa > 0 || dialokasikanIds.contains(k.id))
            .toList()
          ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
    return list;
  }

  int get _totalAlokasi {
    var total = 0;
    for (final k in _kewajibanTampil) {
      total += parseRupiah(_alokasiControllers[k.id]?.text ?? '') ?? 0;
    }
    return total;
  }

  int get _sisaBelumDialokasikan {
    final nominal = parseRupiah(_nominalController.text) ?? 0;
    return nominal - _totalAlokasi;
  }

  @override
  void initState() {
    super.initState();
    _tanggal = widget.pembayaran?.tanggalBayar ?? DateTime.now();
    if (widget.pembayaran != null) {
      _nominalController.text = formatRibuan(widget.pembayaran!.nominal);
      _catatanController.text = widget.pembayaran!.catatan ?? '';
    }
    _nominalController.addListener(_recompute);
    _muatKewajiban();
  }

  Future<void> _muatKewajiban() async {
    try {
      final list = await widget.service.ambilKewajiban();
      if (!mounted) return;
      setState(() {
        _kewajiban = list;
        _loading = false;
      });
      for (final k in list) {
        if (_alokasiControllers.containsKey(k.id)) continue;
        final controller = TextEditingController();
        controller.addListener(_recompute);
        _alokasiControllers[k.id] = controller;
      }
      if (widget.pembayaran != null) {
        final perKewajiban = <String, int>{};
        for (final a in widget.pembayaran!.alokasi) {
          perKewajiban[a.kewajibanId] =
              (perKewajiban[a.kewajibanId] ?? 0) + a.nominal;
        }
        for (final entry in perKewajiban.entries) {
          final c = _alokasiControllers[entry.key];
          if (c != null) {
            c.text = entry.value > 0 ? formatRibuan(entry.value) : '';
          }
        }
      }
      _recompute();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _loading = false;
      });
    }
  }

  void _recompute() {
    if (mounted) {
      setState(() {
        if (_error != null && !_saving) _error = null;
      });
    }
  }

  @override
  void dispose() {
    _nominalController.removeListener(_recompute);
    _nominalController.dispose();
    _catatanController.dispose();
    for (final c in _alokasiControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal bayar',
    );
    if (picked != null) {
      setState(
        () => _tanggal = DateTime(picked.year, picked.month, picked.day),
      );
    }
  }

  void _isiOtomatisFifo() {
    final nominal = parseRupiah(_nominalController.text) ?? 0;
    for (final c in _alokasiControllers.values) {
      c.text = '';
    }
    if (nominal <= 0) {
      _recompute();
      return;
    }

    final dialokasikanIds =
        widget.pembayaran?.alokasi.map((a) => a.kewajibanId).toSet() ??
        <String>{};
    final open = _kewajibanTampil.toList()
      ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));

    var sisa = nominal;
    for (final k in open) {
      if (sisa <= 0) break;
      var kapasitas = k.sisa;
      if (dialokasikanIds.contains(k.id)) {
        kapasitas += widget.pembayaran!.alokasi
            .where((a) => a.kewajibanId == k.id)
            .fold<int>(0, (sum, a) => sum + a.nominal);
      }
      if (kapasitas <= 0) continue;
      final alloc = kapasitas < sisa ? kapasitas : sisa;
      final c = _alokasiControllers[k.id];
      if (c != null) c.text = formatRibuan(alloc);
      sisa -= alloc;
    }
    _recompute();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final nominal = parseRupiah(_nominalController.text) ?? 0;
    final totalAlokasi = _totalAlokasi;
    if (totalAlokasi > nominal) {
      setState(() => _error = 'Total alokasi melebihi nominal pembayaran');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final alokasi = <Alokasi>[];
      for (final k in _kewajibanTampil) {
        final val = parseRupiah(_alokasiControllers[k.id]?.text ?? '') ?? 0;
        if (val > 0) {
          alokasi.add(
            Alokasi(
              id: '',
              pembayaranId: widget.pembayaran?.id ?? '',
              kewajibanId: k.id,
              nominal: val,
            ),
          );
        }
      }

      if (_isEdit) {
        await widget.service.editPembayaran(
          id: widget.pembayaran!.id,
          tanggalBayar: _tanggal,
          nominal: nominal,
          catatan: _catatanController.text,
          alokasi: alokasi.isEmpty ? null : alokasi,
        );
      } else {
        await widget.service.catatPembayaran(
          tanggalBayar: _tanggal,
          nominal: nominal,
          catatan: _catatanController.text,
          alokasi: alokasi.isEmpty ? null : alokasi,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                ExcludeSemantics(child: Icon(Icons.check_circle_outline)),
                SizedBox(width: AppSpacing.sm),
                Text('Pembayaran tersimpan'),
              ],
            ),
            duration: AppMotion.snackBar,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Pembayaran' : 'Catat Pembayaran'),
      ),
      body: SafeArea(
        child: ContentWidth(
          child: _loading
              ? const LoadingView(message: 'Memuat Kewajiban...')
              : _loadError != null
              ? ErrorRetry(
                  message: 'Gagal memuat Kewajiban.',
                  details: _loadError,
                  onRetry: _muatKewajiban,
                )
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Tanggal bayar *'),
                          subtitle: Text(formatTanggal(_tanggal)),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: _pilihTanggal,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        MoneyField(
                          controller: _nominalController,
                          label: 'Nominal',
                          helperText: 'Nominal pembayaran',
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _catatanController,
                          decoration: const InputDecoration(
                            labelText: 'Catatan (opsional)',
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Text('Alokasi', style: theme.textTheme.titleMedium),
                            TextButton(
                              onPressed: _isiOtomatisFifo,
                              child: const Text('Isi otomatis (FIFO)'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final k in _kewajibanTampil)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Periode ${k.nomorPeriode}'),
                                      Text(
                                        'Sisa ${formatRupiah(k.sisa)}',
                                        style: AppTypography.tabularFigures(
                                          theme.textTheme.bodyMedium ??
                                              const TextStyle(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                SizedBox(
                                  width: 140,
                                  child: MoneyField(
                                    controller: _alokasiControllers[k.id]!,
                                    label: 'Alokasi',
                                    validator: (_) => null,
                                    onChanged: (_) => _recompute(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            const Text('Total dialokasikan'),
                            Text(
                              formatRupiah(_totalAlokasi),
                              style: AppTypography.tabularFigures(
                                const TextStyle(),
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            const Text('Sisa belum dialokasikan'),
                            Text(
                              formatRupiah(_sisaBelumDialokasikan),
                              style: AppTypography.tabularFigures(
                                const TextStyle(),
                              ),
                            ),
                          ],
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _error!,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _saving ? null : _simpan,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _isEdit
                                        ? 'Simpan Perubahan'
                                        : 'Simpan Pembayaran',
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

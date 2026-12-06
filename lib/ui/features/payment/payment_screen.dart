import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/pembayaran.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../core/formatters.dart';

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
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.pembayaran != null;

  @override
  void initState() {
    super.initState();
    _tanggal = widget.pembayaran?.tanggalBayar ?? DateTime.now();
    if (widget.pembayaran != null) {
      _nominalController.text = widget.pembayaran!.nominal.toString();
      _catatanController.text = widget.pembayaran!.catatan ?? '';
    }
    _muatKewajiban();
  }

  Future<void> _muatKewajiban() async {
    try {
      final list = await widget.service.ambilKewajiban();
      setState(() => _kewajiban = list);
      for (final k in list) {
        _alokasiControllers.putIfAbsent(
          k.id,
          () => TextEditingController(text: '0'),
        );
      }
      // Prefill allocation for edit
      if (widget.pembayaran != null) {
        for (final a in widget.pembayaran!.alokasi) {
          final c = _alokasiControllers[a.kewajibanId];
          if (c != null) c.text = a.nominal.toString();
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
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
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final nominal = int.parse(
        _nominalController.text.replaceAll('.', '').replaceAll(',', ''),
      );
      final alokasi = <Alokasi>[];
      for (final k in _kewajiban) {
        final c = _alokasiControllers[k.id];
        final val =
            int.tryParse(
              (c?.text ?? '0').replaceAll('.', '').replaceAll(',', ''),
            ) ??
            0;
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
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Pembayaran' : 'Catat Pembayaran'),
      ),
      body: SafeArea(
        child: ContentWidth(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal bayar *'),
                  subtitle: Text(formatTanggal(_tanggal)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pilihTanggal,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nominalController,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp) *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final p = int.tryParse(
                      (v ?? '').replaceAll('.', '').replaceAll(',', ''),
                    );
                    if (p == null || p <= 0) return 'Nominal wajib > 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatanController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Text(
                  'Alokasi per Kewajiban (opsional, kosong = FIFO otomatis)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (final k in _kewajiban)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Periode ${k.nomorPeriode} (sisa ${formatRupiah(k.sisa)})',
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: _alokasiControllers[k.id],
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _simpan,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Simpan Pembayaran',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

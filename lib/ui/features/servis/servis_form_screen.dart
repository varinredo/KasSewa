import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../core/formatters.dart';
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

/// Form Catat Servis (DESIGN.md §6.6, SCR-34–SCR-37).
///
/// Wajib jenis/tanggal/biaya; keterangan dan foto opsional. Bila ditautkan ke
/// Tagihan, satu Servis menghasilkan tepat satu Penyesuaian `Biaya tambahan`.
class ServisFormScreen extends StatefulWidget {
  const ServisFormScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<ServisFormScreen> createState() => _ServisFormScreenState();
}

class _ServisFormScreenState extends State<ServisFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jenisController = TextEditingController();
  final _biayaController = TextEditingController();
  final _keteranganController = TextEditingController();
  late DateTime _tanggal;
  List<String> _foto = const [];
  List<Kewajiban> _kewajiban = const [];
  bool _loading = true;
  bool _saving = false;
  bool _tautkan = false;
  Kewajiban? _kewajibanTertaut;
  String? _loadError;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _tanggal = DateTime(now.year, now.month, now.day);
    _muatKewajiban();
  }

  @override
  void dispose() {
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
      if (!mounted) return;
      setState(() {
        _kewajiban = [...list]
          ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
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
      await widget.service.tambahCatatanServis(
        tanggalServis: _tanggal,
        jenis: _jenisController.text.trim(),
        biaya: biaya,
        keterangan: _keteranganController.text,
        buktiFoto: _foto,
        kewajiban: _tautkan ? _kewajibanTertaut : null,
      );
      if (!mounted) return;
      SuccessSnackBar.show(context, 'Servis tersimpan');
      Navigator.of(context).pop();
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
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Servis')),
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
              onChanged: (fotos) => setState(() => _foto = fotos),
            ),
            const SizedBox(height: AppSpacing.lg),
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
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineError(_error!),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _simpan,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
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

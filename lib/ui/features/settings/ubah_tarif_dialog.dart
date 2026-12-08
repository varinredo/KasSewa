import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/perjanjian_sewa.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/money_field.dart';

/// Dialog `Ubah Tarif` (DESIGN.md §4.3, SCR-42/SCR-50): tarif baru, tanggal
/// berlaku, dan preview dampak per Periode termasuk status yang berubah.
class UbahTarifDialog extends StatefulWidget {
  const UbahTarifDialog({
    super.key,
    required this.perjanjian,
    required this.kewajiban,
    required this.hariIni,
    required this.onSimpan,
  });

  final PerjanjianSewa perjanjian;
  final List<Kewajiban> kewajiban;
  final DateTime hariIni;
  final Future<String?> Function(int tarifBaru, DateTime tanggalBerlaku)
  onSimpan;

  @override
  State<UbahTarifDialog> createState() => _UbahTarifDialogState();
}

class _UbahTarifDialogState extends State<UbahTarifDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tarifController;
  late DateTime _tanggalBerlaku;
  String? _error;
  bool _menyimpan = false;

  DateTime get _tanggalMulai => tanggalSaja(widget.perjanjian.tanggalMulai);

  @override
  void initState() {
    super.initState();
    _tarifController = TextEditingController(
      text: formatRibuan(widget.perjanjian.tarifPerPeriode),
    );
    final hariIni = tanggalSaja(widget.hariIni);
    _tanggalBerlaku = hariIni.isBefore(_tanggalMulai) ? _tanggalMulai : hariIni;
  }

  @override
  void dispose() {
    _tarifController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalBerlaku,
      firstDate: _tanggalMulai,
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal berlaku tarif',
    );
    if (picked != null && mounted) {
      setState(() => _tanggalBerlaku = picked);
    }
  }

  int? get _tarifBaru => parseRupiah(_tarifController.text);

  List<_DampakPeriode> get _dampak {
    final tarif = _tarifBaru;
    if (tarif == null || tarif <= 0) return const [];
    final efektif = tanggalSaja(_tanggalBerlaku);
    final urut = List<Kewajiban>.from(widget.kewajiban)
      ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
    return [
      for (final k in urut)
        if (!tanggalSaja(k.periodeMulai).isBefore(efektif))
          _DampakPeriode(
            kewajiban: k,
            nominalBaru: tarif + k.totalPenyesuaian,
            statusBaru: _statusKewajiban(
              totalJatuhTempo: tarif + k.totalPenyesuaian,
              totalDialokasikan: k.totalDialokasikan,
            ),
            terdampak: true,
          )
        else
          _DampakPeriode(
            kewajiban: k,
            nominalBaru: k.nominalPokok,
            statusBaru: k.status,
            terdampak: false,
          ),
    ];
  }

  static StatusKewajiban _statusKewajiban({
    required int totalJatuhTempo,
    required int totalDialokasikan,
  }) {
    if (totalJatuhTempo <= 0) return StatusKewajiban.lunas;
    if (totalDialokasikan <= 0) return StatusKewajiban.belumBayar;
    if (totalDialokasikan >= totalJatuhTempo) return StatusKewajiban.lunas;
    return StatusKewajiban.sebagian;
  }

  List<_DampakPeriode> get _statusBerubah =>
      _dampak.where((d) => d.statusBerubah).toList();

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tarif = _tarifBaru;
    if (tarif == null || tarif <= 0) {
      setState(() => _error = 'Tarif harus lebih dari 0.');
      return;
    }
    if (tanggalSaja(_tanggalBerlaku).isBefore(_tanggalMulai)) {
      setState(() => _error = 'Tanggal tidak boleh sebelum tanggal mulai.');
      return;
    }

    final berubah = _statusBerubah;
    if (berubah.isNotEmpty) {
      final lanjut = await ConfirmDialog.show(
        context,
        title: 'Ubah Tarif?',
        message:
            '${berubah.map((d) => d.kalimatKonfirmasi).join(' ')} '
            'Lanjutkan?',
        confirmLabel: 'Ubah',
      );
      if (lanjut != true || !mounted) return;
    }

    setState(() {
      _menyimpan = true;
      _error = null;
    });
    final error = await widget.onSimpan(tarif, _tanggalBerlaku);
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
    final dampak = _dampak;
    return AlertDialog(
      title: const Text('Ubah Tarif'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tarif saat ini ${formatRupiah(widget.perjanjian.tarifPerPeriode)} per Periode Sewa.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              MoneyField(
                controller: _tarifController,
                label: 'Tarif baru',
                helperText: 'Berlaku untuk Periode Sewa mulai tanggal dipilih.',
                enabled: !_menyimpan,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal berlaku'),
                subtitle: Text(formatTanggal(_tanggalBerlaku)),
                trailing: const ExcludeSemantics(
                  child: Icon(Icons.calendar_today),
                ),
                enabled: !_menyimpan,
                onTap: _pilihTanggal,
              ),
              if (dampak.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Dampak per Periode',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final d in dampak)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      d.teks,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: d.statusBerubah
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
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

class _DampakPeriode {
  const _DampakPeriode({
    required this.kewajiban,
    required this.nominalBaru,
    required this.statusBaru,
    required this.terdampak,
  });

  final Kewajiban kewajiban;
  final int nominalBaru;
  final StatusKewajiban statusBaru;
  final bool terdampak;

  bool get statusBerubah => terdampak && statusBaru != kewajiban.status;

  String get _nomor => 'Periode ${kewajiban.nomorPeriode}';

  String get _rentang =>
      '(${formatTanggal(kewajiban.periodeMulai)} - '
      '${formatTanggal(kewajiban.periodeSelesai)})';

  String get teks {
    final nominalTetap = nominalBaru == kewajiban.nominalPokok;
    if (!terdampak || (nominalTetap && !statusBerubah)) {
      return '$_nomor tetap ${formatRupiah(kewajiban.nominalPokok)}';
    }
    if (statusBerubah) {
      return '$_nomor $_rentang ${_label(kewajiban.status)} → '
          '${_label(statusBaru)}';
    }
    return '$_nomor menjadi ${formatRupiah(nominalBaru)}';
  }

  String get kalimatKonfirmasi {
    return '$_nomor $_rentang berubah dari ${_label(kewajiban.status)} '
        'menjadi ${_label(statusBaru)}.';
  }

  static String _label(StatusKewajiban status) => switch (status) {
    StatusKewajiban.belumBayar => 'Belum Bayar',
    StatusKewajiban.sebagian => 'Sebagian',
    StatusKewajiban.lunas => 'Lunas',
  };
}

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/perjanjian_sewa.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/money_field.dart';

class UbahTarifDialog extends StatefulWidget {
  const UbahTarifDialog({
    super.key,
    required this.perjanjian,
    required this.onSimpan,
  });

  final PerjanjianSewa perjanjian;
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

  DateTime get _tanggalMulai => DateTime(
    widget.perjanjian.tanggalMulai.year,
    widget.perjanjian.tanggalMulai.month,
    widget.perjanjian.tanggalMulai.day,
  );

  @override
  void initState() {
    super.initState();
    _tarifController = TextEditingController(
      text: formatRibuan(widget.perjanjian.tarifPerPeriode),
    );
    final hariIni = DateTime.now();
    final today = DateTime(hariIni.year, hariIni.month, hariIni.day);
    _tanggalBerlaku = today.isBefore(_tanggalMulai) ? _tanggalMulai : today;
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

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tarif = parseRupiah(_tarifController.text);
    if (tarif == null || tarif <= 0) return;
    if (_tanggalBerlaku.isBefore(_tanggalMulai)) {
      setState(
        () => _error = 'Tanggal berlaku tidak boleh sebelum tanggal mulai.',
      );
      return;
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
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal berlaku'),
                subtitle: Text(formatTanggal(_tanggalBerlaku)),
                trailing: const Icon(Icons.calendar_today),
                enabled: !_menyimpan,
                onTap: _pilihTanggal,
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

import 'package:material_ui/material_ui.dart';

import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import 'setup_view_model.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.service,
    required this.onSelesai,
  });

  final KasSewaService service;
  final VoidCallback onSelesai;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final SetupViewModel _vm;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tarifController;
  late final TextEditingController _namaController;
  late final TextEditingController _mobilController;
  late final TextEditingController _catatanController;

  @override
  void initState() {
    super.initState();
    _vm = SetupViewModel(service: widget.service);
    _tarifController = TextEditingController(
      text: _vm.tarifPerPeriode.toString(),
    );
    _namaController = TextEditingController();
    _mobilController = TextEditingController();
    _catatanController = TextEditingController();
    _vm.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _vm.dispose();
    _tarifController.dispose();
    _namaController.dispose();
    _mobilController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _vm.tanggalMulai,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal mulai',
    );
    if (picked != null) {
      _vm.setTanggalMulai(picked);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final ok = await _vm.simpan();
    if (ok && mounted) {
      widget.onSelesai();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Perjanjian Sewa')),
      body: SafeArea(
        child: ContentWidth(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const Text(
                  'Isi data Perjanjian Sewa untuk mulai mencatat Kewajiban per Periode Sewa.',
                ),
                const SizedBox(height: AppSpacing.lg),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal mulai *'),
                  subtitle: Text(formatTanggal(_vm.tanggalMulai)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pilihTanggal,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _tarifController,
                  decoration: const InputDecoration(
                    labelText: 'Tarif per Periode Sewa (Rp) *',
                    helperText: 'Default Rp 600.000 per 7 hari',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final parsed = int.tryParse(
                      (value ?? '').replaceAll('.', '').replaceAll(',', ''),
                    );
                    if (parsed == null || parsed <= 0) {
                      return 'Tarif per Periode Sewa wajib dan harus lebih dari 0';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    final parsed = int.parse(
                      (value ?? '0').replaceAll('.', '').replaceAll(',', ''),
                    );
                    _vm.setTarifPerPeriode(parsed);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama pemberi sewa (opsional)',
                  ),
                  onSaved: (value) => _vm.namaPemberiSewa = value ?? '',
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _mobilController,
                  decoration: const InputDecoration(
                    labelText: 'Identitas mobil / plat (opsional)',
                  ),
                  onSaved: (value) => _vm.identitasMobil = value ?? '',
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _catatanController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                  maxLines: 3,
                  onSaved: (value) => _vm.catatan = value ?? '',
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_vm.error != null) ...[
                  Text(
                    _vm.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                FilledButton(
                  onPressed: _vm.saving ? null : _simpan,
                  child: _vm.saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Perjanjian Sewa'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

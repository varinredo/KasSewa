import 'package:material_ui/material_ui.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/perjanjian_sewa.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/loading_view.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PerjanjianSewa? _perjanjian;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // access via dashboard? use service internal not exposed for active perjanjian.
      // Use lihatDashboard to get perjanjian if active.
      final d = await widget.service.lihatDashboard();
      if (d is DashboardAktif) {
        _perjanjian = d.perjanjian;
      } else if (d is DashboardNonaktif) {
        _perjanjian = d.perjanjian;
      } else {
        _perjanjian = null;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _nonaktifkan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Tanggal berakhir',
    );
    if (picked == null) return;
    try {
      await widget.service.nonaktifkanPerjanjianSewa(tanggalBerakhir: picked);
      await _muat();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perjanjian dinonaktifkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _ubahTarif() async {
    final tarifCtrl = TextEditingController();
    final tanggalCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Tarif'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tarifCtrl,
              decoration: const InputDecoration(labelText: 'Tarif baru'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: tanggalCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal berlaku (YYYY-MM-DD)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final tarif = int.parse(tarifCtrl.text);
      final parts = tanggalCtrl.text.split('-');
      final tanggal = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      await widget.service.ubahTarif(tarifBaru: tarif, tanggalBerlaku: tanggal);
      await _muat();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarif diubah')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _aturPengingat() async {
    final jamCtrl = TextEditingController(text: '8');
    final menitCtrl = TextEditingController(text: '0');
    final aktif = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pengaturan Pengingat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: jamCtrl,
              decoration: const InputDecoration(labelText: 'Jam (0-23)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: menitCtrl,
              decoration: const InputDecoration(labelText: 'Menit (0-59)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Nonaktifkan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (aktif == null) return;
    try {
      await widget.service.aturPengingat(
        aktif: aktif,
        jam: int.parse(jamCtrl.text),
        menit: int.parse(menitCtrl.text),
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pengingat diperbarui')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _backup() async {
    try {
      final backup = await widget.service.eksporBackup();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup diekspor: ${backup.versi}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingView(message: 'Memuat Pengaturan...'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (_perjanjian != null) ...[
              Text(
                'Perjanjian aktif',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text('Mulai: ${formatTanggal(_perjanjian!.tanggalMulai)}'),
              Text('Tarif: ${formatRupiah(_perjanjian!.tarifPerPeriode)}'),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _perjanjian!.aktif ? _nonaktifkan : null,
                child: const Text('Nonaktifkan Perjanjian'),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: _ubahTarif,
                child: const Text('Ubah Tarif'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            FilledButton(
              onPressed: _aturPengingat,
              child: const Text('Pengaturan Pengingat'),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: _backup,
              child: const Text('Ekspor Backup'),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

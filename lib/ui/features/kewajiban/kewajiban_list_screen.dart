import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/status_chip.dart';

class KewajibanListScreen extends StatefulWidget {
  const KewajibanListScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<KewajibanListScreen> createState() => _KewajibanListScreenState();
}

class _KewajibanListScreenState extends State<KewajibanListScreen> {
  List<Kewajiban> _items = [];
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
      final list = await widget.service.ambilKewajiban();
      setState(() => _items = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Kewajiban')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Memuat Kewajiban...');
    }
    if (_error != null) {
      return ErrorRetry(
        message: 'Gagal memuat Kewajiban.',
        details: _error,
        onRetry: _muat,
      );
    }
    if (_items.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Belum ada Kewajiban',
        description: 'Kewajiban muncul otomatis untuk setiap Periode Sewa pada Perjanjian Sewa.',
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final k = _items[i];
          final theme = Theme.of(context);
          final nominalStyle = AppTypography.tabularFigures(
            theme.textTheme.bodyMedium ?? const TextStyle(),
          );
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Periode ${k.nomorPeriode}',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    '${formatTanggal(k.periodeMulai)} - ${formatTanggal(k.periodeSelesai)}',
                  ),
                  Text('Jatuh tempo: ${formatTanggal(k.jatuhTempo)}'),
                  Text(
                    'Nominal: ${formatRupiah(k.totalJatuhTempo)}',
                    style: nominalStyle,
                  ),
                  Text('Sisa: ${formatRupiah(k.sisa)}', style: nominalStyle),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: StatusChip(status: k.status),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    onPressed: () => _tambahPenyesuaian(k),
                    child: const Text('Tambah Penyesuaian'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _tambahPenyesuaian(Kewajiban k) async {
    final nominalCtrl = TextEditingController();
    final alasanCtrl = TextEditingController();
    TipePenyesuaian tipe = TipePenyesuaian.potongan;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah Penyesuaian'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<TipePenyesuaian>(
                value: tipe,
                items: const [
                  DropdownMenuItem(
                    value: TipePenyesuaian.potongan,
                    child: Text('Potongan'),
                  ),
                  DropdownMenuItem(
                    value: TipePenyesuaian.biayaTambahan,
                    child: Text('Biaya Tambahan'),
                  ),
                ],
                onChanged: (v) => setLocal(() => tipe = v ?? tipe),
              ),
              TextField(
                controller: nominalCtrl,
                decoration: const InputDecoration(labelText: 'Nominal'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: alasanCtrl,
                decoration: const InputDecoration(labelText: 'Alasan'),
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
      ),
    );
    if (ok != true) return;
    try {
      await widget.service.tambahPenyesuaian(
        kewajiban: k,
        tipe: tipe,
        nominal: int.parse(nominalCtrl.text),
        alasan: alasanCtrl.text,
      );
      await _muat();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}

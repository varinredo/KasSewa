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

enum _FilterKewajiban { semua, belumLunas, lunas }

class KewajibanListScreen extends StatefulWidget {
  const KewajibanListScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<KewajibanListScreen> createState() => _KewajibanListScreenState();
}

class _KewajibanListScreenState extends State<KewajibanListScreen> {
  List<Kewajiban> _items = [];
  Map<String, List<Penyesuaian>> _penyesuaian = {};
  bool _loading = true;
  String? _error;
  _FilterKewajiban _filter = _FilterKewajiban.semua;
  final Set<String> _expanded = <String>{};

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
      final map = <String, List<Penyesuaian>>{};
      for (final k in list) {
        map[k.id] = await widget.service.ambilPenyesuaian(kewajibanId: k.id);
      }
      setState(() {
        _items = list;
        _penyesuaian = map;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Kewajiban> get _filtered {
    return _items.where((k) {
      switch (_filter) {
        case _FilterKewajiban.semua:
          return true;
        case _FilterKewajiban.belumLunas:
          return k.status != StatusKewajiban.lunas;
        case _FilterKewajiban.lunas:
          return k.status == StatusKewajiban.lunas;
      }
    }).toList();
  }

  void _toggleExpanded(String id) {
    setState(() {
      if (_expanded.contains(id)) {
        _expanded.remove(id);
      } else {
        _expanded.add(id);
      }
    });
  }

  String _labelTipe(TipePenyesuaian tipe) =>
      tipe == TipePenyesuaian.potongan ? 'Potongan' : 'Biaya Tambahan';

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
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: _filter == _FilterKewajiban.semua,
                  onSelected: (_) =>
                      setState(() => _filter = _FilterKewajiban.semua),
                ),
                FilterChip(
                  label: const Text('Belum Lunas'),
                  selected: _filter == _FilterKewajiban.belumLunas,
                  onSelected: (_) =>
                      setState(() => _filter = _FilterKewajiban.belumLunas),
                ),
                FilterChip(
                  label: const Text('Lunas'),
                  selected: _filter == _FilterKewajiban.lunas,
                  onSelected: (_) =>
                      setState(() => _filter = _FilterKewajiban.lunas),
                ),
              ],
            ),
          ),
          if (_filtered.isEmpty)
            const EmptyState(
              icon: Icons.filter_list_off,
              title: 'Tidak ada Kewajiban',
              description: 'Tidak ada Kewajiban untuk filter ini.',
            )
          else
            for (final k in _filtered) _buildCard(k),
        ],
      ),
    );
  }

  Widget _buildCard(Kewajiban k) {
    final theme = Theme.of(context);
    final nominalStyle = AppTypography.tabularFigures(
      theme.textTheme.bodyMedium ?? const TextStyle(),
    );
    final expanded = _expanded.contains(k.id);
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
            InkWell(
              onTap: () => _toggleExpanded(k.id),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Periode ${k.nomorPeriode}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  StatusChip(status: k.status),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${formatTanggal(k.periodeMulai)} - ${formatTanggal(k.periodeSelesai)}',
            ),
            Text('Jatuh tempo: ${formatTanggal(k.jatuhTempo)}'),
            Text(
              'Nominal: ${formatRupiah(k.totalJatuhTempo)}',
              style: nominalStyle,
            ),
            Text('Sisa: ${formatRupiah(k.sisa)}', style: nominalStyle),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                TextButton(
                  onPressed: () => _toggleExpanded(k.id),
                  child: Text(expanded ? 'Tutup' : 'Detail'),
                ),
                IconButton(
                  tooltip: expanded ? 'Tutup detail' : 'Lihat detail',
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () => _toggleExpanded(k.id),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _tambahPenyesuaian(k),
                  child: const Text('Tambah Penyesuaian'),
                ),
              ],
            ),
            AnimatedSize(
              duration: AppMotion.expand,
              curve: AppMotion.expandCurve,
              child: expanded
                  ? _buildDetail(k)
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(Kewajiban k) {
    final list = _penyesuaian[k.id] ?? const <Penyesuaian>[];
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Penyesuaian', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          if (list.isEmpty)
            const Text('Belum ada Penyesuaian')
          else
            for (final p in list)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_labelTipe(p.tipe)),
                          Text(p.alasan),
                          if (p.catatan != null && p.catatan!.isNotEmpty)
                            Text(p.catatan!),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(p.nominal),
                      style: AppTypography.tabularFigures(
                        theme.textTheme.bodyMedium ?? const TextStyle(),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _tambahPenyesuaian(Kewajiban k) async {
    final nominalCtrl = TextEditingController();
    final alasanCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();
    TipePenyesuaian tipe = TipePenyesuaian.potongan;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah Penyesuaian'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<TipePenyesuaian>(
                segments: const [
                  ButtonSegment(
                    value: TipePenyesuaian.potongan,
                    label: Text('Potongan'),
                  ),
                  ButtonSegment(
                    value: TipePenyesuaian.biayaTambahan,
                    label: Text('Biaya Tambahan'),
                  ),
                ],
                selected: {tipe},
                onSelectionChanged: (v) => setLocal(() => tipe = v.first),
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
              TextField(
                controller: catatanCtrl,
                decoration: const InputDecoration(labelText: 'Catatan'),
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
    final nominal = int.tryParse(nominalCtrl.text.trim());
    final alasan = alasanCtrl.text.trim();
    if (nominal == null || nominal <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nominal penyesuaian tidak valid')),
        );
      }
      return;
    }
    if (alasan.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Alasan wajib diisi')));
      }
      return;
    }
    try {
      await widget.service.tambahPenyesuaian(
        kewajiban: k,
        tipe: tipe,
        nominal: nominal,
        alasan: alasan,
        catatan: catatanCtrl.text.trim().isEmpty
            ? null
            : catatanCtrl.text.trim(),
      );
      await _muat();
      if (mounted) {
        _expanded.add(k.id);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_outline),
                SizedBox(width: AppSpacing.sm),
                Text('Penyesuaian tersimpan'),
              ],
            ),
            duration: AppMotion.snackBar,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan Penyesuaian.')),
        );
      }
    }
  }
}

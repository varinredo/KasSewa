import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/status_chip.dart';
import 'penyesuaian_dialog.dart';
import 'penyesuaian_labels.dart';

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
    _muat(tampilkanLoading: true);
  }

  Future<bool> _muat({bool tampilkanLoading = false}) async {
    if (tampilkanLoading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final list = await widget.service.ambilKewajiban();
      final map = <String, List<Penyesuaian>>{};
      for (final k in list) {
        map[k.id] = await widget.service.ambilPenyesuaian(kewajibanId: k.id);
      }
      if (!mounted) return false;
      setState(() {
        _items = list;
        _penyesuaian = map;
        _error = null;
      });
      return true;
    } catch (e) {
      if (!mounted) return false;
      setState(() => _error = e.toString());
      return false;
    } finally {
      if (tampilkanLoading && mounted) {
        setState(() => _loading = false);
      }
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
        onRetry: () => _muat(tampilkanLoading: true),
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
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
                          Text(labelTipePenyesuaian(p.tipe)),
                          Text(p.alasan),
                          if (p.catatan != null && p.catatan!.isNotEmpty)
                            Text(p.catatan!),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatRupiah(p.nominal),
                          style: AppTypography.tabularFigures(
                            theme.textTheme.bodyMedium ?? const TextStyle(),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit Penyesuaian',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _editPenyesuaian(p),
                            ),
                            IconButton(
                              tooltip: 'Hapus Penyesuaian',
                              color: theme.colorScheme.error,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _hapusPenyesuaian(p),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<bool> _bukaDialogPenyesuaian({
    Penyesuaian? awal,
    required Future<void> Function(PenyesuaianDraft draft) simpan,
  }) async {
    final tersimpan = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PenyesuaianDialog(penyesuaian: awal, onSimpan: simpan),
    );
    return tersimpan == true;
  }

  Future<void> _tambahPenyesuaian(Kewajiban k) async {
    final tersimpan = await _bukaDialogPenyesuaian(
      simpan: (draft) async {
        await widget.service.tambahPenyesuaian(
          kewajiban: k,
          tipe: draft.tipe,
          nominal: draft.nominal,
          alasan: draft.alasan,
          tanggalPenyesuaian: draft.tanggalPenyesuaian,
          catatan: draft.catatan,
        );
      },
    );
    if (!tersimpan || !mounted) return;
    _expanded.add(k.id);
    if (await _muat()) _snackBarSukses('Penyesuaian tersimpan');
  }

  Future<void> _editPenyesuaian(Penyesuaian p) async {
    final tersimpan = await _bukaDialogPenyesuaian(
      awal: p,
      simpan: (draft) async {
        await widget.service.editPenyesuaian(
          id: p.id,
          tipe: draft.tipe,
          nominal: draft.nominal,
          alasan: draft.alasan,
          tanggalPenyesuaian: draft.tanggalPenyesuaian,
          // String kosong menghapus catatan lama; null berarti pertahankan.
          catatan: draft.catatan ?? '',
        );
      },
    );
    if (!tersimpan || !mounted) return;
    _expanded.add(p.kewajibanId);
    if (await _muat()) _snackBarSukses('Penyesuaian tersimpan');
  }

  Future<void> _hapusPenyesuaian(Penyesuaian p) async {
    final yakin = await ConfirmDialog.show(
      context,
      title: 'Hapus Penyesuaian?',
      message:
          '${labelTipePenyesuaian(p.tipe)} "${p.alasan}" sebesar ${formatRupiah(p.nominal)} akan dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!yakin || !mounted) return;
    try {
      await widget.service.hapusPenyesuaian(p.id);
      _expanded.add(p.kewajibanId);
      if (await _muat()) _snackBarSukses('Penyesuaian dihapus');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus Penyesuaian.')),
        );
      }
    }
  }

  void _snackBarSukses(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const ExcludeSemantics(child: Icon(Icons.check_circle_outline)),
            const SizedBox(width: AppSpacing.sm),
            Text(message),
          ],
        ),
        duration: AppMotion.snackBar,
      ),
    );
  }
}

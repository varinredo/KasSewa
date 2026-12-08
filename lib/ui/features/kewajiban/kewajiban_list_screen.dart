import 'package:material_ui/material_ui.dart' hide FilterChip;

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../../core/formatters.dart';
import '../../../domain/services/foto_bukti_gateway.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/filter_chip.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/success_snack_bar.dart';
import '../setup/setup_screen.dart';
import 'penyesuaian_dialog.dart';
import 'penyesuaian_labels.dart';

enum _FilterKewajiban { semua, belumLunas, lunas }

class KewajibanListScreen extends StatefulWidget {
  const KewajibanListScreen({
    super.key,
    required this.service,
    this.fotoGateway,
    this.fokusKewajibanId,
  });

  final KasSewaService service;
  final FotoBuktiGateway? fotoGateway;

  /// Id Kewajiban yang harus langsung ter-expand, mis. dari tap notifikasi
  /// pengingat (SCR-58). Hanya dipakai sekali saat daftar pertama kali dimuat.
  final String? fokusKewajibanId;

  @override
  State<KewajibanListScreen> createState() => _KewajibanListScreenState();
}

class _KewajibanListScreenState extends State<KewajibanListScreen> {
  List<Kewajiban> _items = [];
  Map<String, List<Penyesuaian>> _penyesuaian = {};
  bool _loading = true;
  bool _adaSewa = true;
  bool _sewaAktif = true;
  String? _error;
  _FilterKewajiban _filter = _FilterKewajiban.semua;
  final Set<String> _expanded = <String>{};
  bool _fokusDipakai = false;

  int get _totalSisa => _items.fold<int>(0, (total, k) => total + k.sisa);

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
      final dashboard = await widget.service.lihatDashboard();
      final adjustments = await widget.service.ambilPenyesuaian();
      final map = <String, List<Penyesuaian>>{};
      for (final p in adjustments) {
        (map[p.kewajibanId] ??= <Penyesuaian>[]).add(p);
      }
      if (!mounted) return false;
      final fokus = widget.fokusKewajibanId;
      final terapkanFokus =
          !_fokusDipakai && fokus != null && list.any((k) => k.id == fokus);
      if (terapkanFokus) _fokusDipakai = true;
      setState(() {
        _items = list;
        _penyesuaian = map;
        // SCR-18: aksi Penyesuaian hanya boleh saat Sewa aktif.
        _adaSewa = dashboard is! DashboardButuhSetup;
        _sewaAktif = dashboard is DashboardAktif;
        if (terapkanFokus) _expanded.add(fokus);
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

  Future<void> _bukaSetup() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SetupScreen(
          service: widget.service,
          onSelesai: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (mounted) await _muat(tampilkanLoading: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Memuat Tagihan...');
    }
    if (_error != null) {
      return ErrorRetry(
        message: 'Gagal memuat Tagihan.',
        details: _error,
        onRetry: () => _muat(tampilkanLoading: true),
      );
    }
    if (!_adaSewa) {
      return EmptyState(
        icon: Icons.assignment_outlined,
        title: 'Belum ada Sewa',
        description:
            'Buat Sewa pertamamu untuk mulai mencatat Tagihan dan Pembayaran.',
        ctaLabel: 'Buat Sewa',
        onCta: _bukaSetup,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTotalSisa(),
        _buildFilter(),
        Expanded(child: _buildDaftar()),
      ],
    );
  }

  /// SCR-13: total sisa seluruh Tagihan, bukan hasil filter.
  Widget _buildTotalSisa() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total sisa',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            MoneyText(_totalSisa, hero: true),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          FilterChip(
            label: 'Semua',
            selected: _filter == _FilterKewajiban.semua,
            onSelected: (_) => setState(() => _filter = _FilterKewajiban.semua),
          ),
          FilterChip(
            label: 'Belum Lunas',
            selected: _filter == _FilterKewajiban.belumLunas,
            onSelected: (_) =>
                setState(() => _filter = _FilterKewajiban.belumLunas),
          ),
          FilterChip(
            label: 'Lunas',
            selected: _filter == _FilterKewajiban.lunas,
            onSelected: (_) => setState(() => _filter = _FilterKewajiban.lunas),
          ),
        ],
      ),
    );
  }

  Widget _buildDaftar() {
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Belum ada Tagihan',
        description: 'Tagihan muncul otomatis untuk setiap Periode.',
        ctaLabel: 'Muat ulang',
        onCta: () => _muat(tampilkanLoading: true),
      );
    }
    final filtered = _filtered;
    if (filtered.isEmpty) {
      // SCR-14 / CMP-03: hasil filter kosong memakai CTA Reset filter.
      return EmptyState(
        icon: Icons.filter_list_off,
        title: 'Tidak ada Tagihan',
        description: 'Tidak ada Tagihan untuk filter ini.',
        ctaLabel: 'Reset filter',
        onCta: () => setState(() => _filter = _FilterKewajiban.semua),
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final k = filtered[index];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: _buildCard(k),
          );
        },
      ),
    );
  }

  Widget _buildCard(Kewajiban k) {
    final theme = Theme.of(context);
    final expanded = _expanded.contains(k.id);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              expanded: expanded,
              label: 'Detail Periode ${k.nomorPeriode}',
              child: InkWell(
                onTap: () => _toggleExpanded(k.id),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Periode ${k.nomorPeriode}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      StatusChip(status: k.status),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(formatRentangTanggal(k.periodeMulai, k.periodeSelesai)),
          // SCR-57: Jatuh tempo = hari terakhir Periode.
          Text('Jatuh tempo ${formatTanggal(k.jatuhTempo)}'),
          const SizedBox(height: AppSpacing.sm),
          _barisNilai('Nominal', k.totalJatuhTempo),
          _barisNilai('Sisa', k.sisa),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              TextButton.icon(
                onPressed: () => _toggleExpanded(k.id),
                icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                label: Text(expanded ? 'Tutup' : 'Detail'),
              ),
              if (_sewaAktif)
                TextButton.icon(
                  onPressed: () => _tambahPenyesuaian(k),
                  icon: const Icon(Icons.tune),
                  label: const Text('Sesuaikan'),
                ),
            ],
          ),
          AnimatedSize(
            duration: AppMotion.hormati(context, AppMotion.expand),
            curve: AppMotion.expandCurve,
            child: expanded
                ? _buildDetail(k)
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }

  Widget _barisNilai(String label, int amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: MoneyText(amount, textAlign: TextAlign.end)),
        ],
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
          Row(
            children: [
              ProgressRing(
                terbayar: k.totalDialokasikan,
                total: k.totalJatuhTempo,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('Penyesuaian', style: theme.textTheme.titleMedium),
              ),
            ],
          ),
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
                          if (p.buktiFoto.isNotEmpty)
                            Text('${p.buktiFoto.length} foto bukti'),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MoneyText(p.nominal),
                        // SCR-38: Penyesuaian dari Servis hanya bisa
                        // diubah lewat form Servis.
                        if (_sewaAktif && p.servisId == null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit Penyesuaian',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _editPenyesuaian(k, p),
                              ),
                              IconButton(
                                tooltip: 'Hapus Penyesuaian',
                                color: theme.colorScheme.error,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _hapusPenyesuaian(k, p),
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
    required Kewajiban kewajiban,
    Penyesuaian? awal,
    required Future<void> Function(PenyesuaianDraft draft) simpan,
  }) async {
    final tersimpan = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PenyesuaianDialog(
        kewajiban: kewajiban,
        penyesuaian: awal,
        hariIni: widget.service.clock.today(),
        fotoGateway: widget.fotoGateway,
        onSimpan: simpan,
      ),
    );
    return tersimpan == true;
  }

  Future<void> _tambahPenyesuaian(Kewajiban k) async {
    final tersimpan = await _bukaDialogPenyesuaian(
      kewajiban: k,
      simpan: (draft) async {
        await widget.service.tambahPenyesuaian(
          kewajiban: k,
          tipe: draft.tipe,
          nominal: draft.nominal,
          alasan: draft.alasan,
          tanggalPenyesuaian: draft.tanggalPenyesuaian,
          catatan: draft.catatan,
          buktiFoto: draft.buktiFoto,
        );
      },
    );
    if (!tersimpan || !mounted) return;
    _expanded.add(k.id);
    if (await _muat()) _snackBarSukses('Penyesuaian tersimpan.');
  }

  Future<void> _editPenyesuaian(Kewajiban k, Penyesuaian p) async {
    final tersimpan = await _bukaDialogPenyesuaian(
      kewajiban: k,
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
          buktiFoto: draft.buktiFoto,
        );
      },
    );
    if (!tersimpan || !mounted) return;
    _expanded.add(k.id);
    if (await _muat()) _snackBarSukses('Penyesuaian tersimpan.');
  }

  Future<void> _hapusPenyesuaian(Kewajiban k, Penyesuaian p) async {
    final yakin = await ConfirmDialog.show(
      context,
      title: 'Hapus Penyesuaian?',
      message:
          '${labelTipePenyesuaian(p.tipe)} "${p.alasan}" sebesar ${formatRupiah(p.nominal)} akan dihapus. Status Tagihan dihitung ulang. Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!yakin || !mounted) return;
    try {
      await widget.service.hapusPenyesuaian(p.id);
      _expanded.add(k.id);
      if (await _muat()) _snackBarSukses('Penyesuaian dihapus.');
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
    SuccessSnackBar.show(context, message);
  }
}

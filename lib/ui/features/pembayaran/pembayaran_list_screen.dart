import 'package:material_ui/material_ui.dart';

import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/pembayaran.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/success_snack_bar.dart';
import 'pembayaran_form_screen.dart';

class PembayaranListScreen extends StatefulWidget {
  const PembayaranListScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<PembayaranListScreen> createState() => _PembayaranListScreenState();
}

class _PembayaranListScreenState extends State<PembayaranListScreen> {
  List<Pembayaran> _items = [];
  Map<String, Kewajiban> _kewajibanById = {};
  final Set<String> _expanded = <String>{};
  final Set<String> _memproses = <String>{};
  bool _loading = true;
  bool _sedangMemuatKewajiban = false;
  bool _gagalMemuatKewajiban = false;
  String? _error;

  int get _totalPembayaran =>
      _items.fold<int>(0, (total, pembayaran) => total + pembayaran.nominal);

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
      final list = await widget.service.ambilRiwayatPembayaran();
      if (!mounted) return false;
      setState(() {
        _items = list;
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

  Future<void> _bukaForm({Pembayaran? pembayaran}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PembayaranFormScreen(
          service: widget.service,
          pembayaran: pembayaran,
        ),
      ),
    );
    if (!mounted) return;
    await _muatDanLabelTerbuka();
  }

  Future<bool> _muatDanLabelTerbuka() async {
    if (!await _muat()) return false;
    await _muatLabelKewajibanTerbuka();
    return true;
  }

  Future<void> _toggleExpanded(Pembayaran p) async {
    final membuka = !_expanded.contains(p.id);
    setState(() {
      if (membuka) {
        _expanded.add(p.id);
      } else {
        _expanded.remove(p.id);
      }
    });
    if (membuka) await _muatLabelKewajibanTerbuka();
  }

  Future<void> _muatLabelKewajibanTerbuka() async {
    final belumDikenal = _items
        .where((p) => _expanded.contains(p.id))
        .expand((p) => p.alokasi)
        .any((a) => !_kewajibanById.containsKey(a.kewajibanId));
    if (!belumDikenal || _sedangMemuatKewajiban) return;
    _sedangMemuatKewajiban = true;
    try {
      final kewajiban = await widget.service.ambilKewajiban();
      if (!mounted) return;
      setState(() {
        _kewajibanById = {for (final k in kewajiban) k.id: k};
        _gagalMemuatKewajiban = false;
      });
    } catch (_) {
      if (mounted) setState(() => _gagalMemuatKewajiban = true);
    } finally {
      _sedangMemuatKewajiban = false;
    }
  }

  Future<void> _hapus(Pembayaran p) async {
    final yakin = await ConfirmDialog.show(
      context,
      title: 'Hapus Pembayaran?',
      message:
          'Pembayaran ${formatTanggal(p.tanggalBayar)} sebesar ${formatRupiah(p.nominal)} beserta rinciannya akan dihapus. Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!yakin || !mounted) return;

    try {
      await widget.service.hapusPembayaran(id: p.id);
      _expanded.remove(p.id);
      _memproses.remove(p.id);
      if (await _muat() && mounted) {
        SuccessSnackBar.show(context, 'Pembayaran dihapus.');
      }
    } catch (_) {
      if (mounted) _snackBarPesan('Gagal menghapus Pembayaran.');
    }
  }

  Future<void> _bagikanSisa(Pembayaran p) async {
    if (_memproses.contains(p.id)) return;
    setState(() => _memproses.add(p.id));
    try {
      final sisaAwal = p.sisaBelumDialokasikan;
      final diperbarui = await widget.service.alokasikanSisa(id: p.id);
      if (!mounted) return;
      _expanded.add(p.id);
      final sisaAkhir = diperbarui.sisaBelumDialokasikan;
      final termuat = await _muatDanLabelTerbuka();
      if (!mounted) return;
      if (sisaAkhir >= sisaAwal) {
        _snackBarPesan('Tidak ada Tagihan terbuka.');
      } else if (termuat) {
        SuccessSnackBar.show(context, 'Sisa berhasil dibagikan.');
      }
    } catch (_) {
      if (mounted) {
        _snackBarPesan('Gagal membagikan sisa Pembayaran.');
      }
    } finally {
      if (mounted) setState(() => _memproses.remove(p.id));
    }
  }

  void _snackBarPesan(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SafeArea(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Catat Pembayaran',
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Memuat Pembayaran...');
    }
    if (_error != null) {
      return ErrorRetry(
        message: 'Gagal memuat Pembayaran.',
        details: _error,
        onRetry: () => _muat(tampilkanLoading: true),
      );
    }
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.payments_outlined,
        title: 'Belum ada Pembayaran',
        description:
            'Catat Pembayaran untuk mulai mencatat riwayat pembayaran.',
        ctaLabel: 'Catat Pembayaran',
        onCta: () => _bukaForm(),
      );
    }
    return RefreshIndicator(
      onRefresh: _muatDanLabelTerbuka,
      child: ListView.builder(
        itemCount: _items.length + 1,
        itemBuilder: (context, i) =>
            i == 0 ? _buildTotalHeader() : _buildCard(_items[i - 1]),
      ),
    );
  }

  Widget _buildTotalHeader() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total dibayar', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          MoneyText(_totalPembayaran, hero: true),
        ],
      ),
    );
  }

  Widget _buildCard(Pembayaran p) {
    final theme = Theme.of(context);
    final nominalStyle = AppTypography.tabularFigures(
      theme.textTheme.titleMedium ?? const TextStyle(),
    );
    final barisStyle = AppTypography.tabularFigures(
      theme.textTheme.bodyMedium ?? const TextStyle(),
    );
    final expanded = _expanded.contains(p.id);
    final memproses = _memproses.contains(p.id);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              expanded: expanded,
              label: 'Detail Pembayaran ${formatTanggal(p.tanggalBayar)}',
              child: InkWell(
                onTap: () => _toggleExpanded(p),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(
                        formatTanggal(p.tanggalBayar),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        formatRupiah(p.nominal),
                        style: nominalStyle,
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _barisNilai('Teralokasi', p.totalDialokasikan, barisStyle),
            _barisNilai('Sisa', p.sisaBelumDialokasikan, barisStyle),
            if (p.catatan != null && p.catatan!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Catatan: ${p.catatan}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: expanded ? null : 2,
                overflow: expanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                TextButton.icon(
                  onPressed: () => _toggleExpanded(p),
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                  label: Text(expanded ? 'Tutup' : 'Detail'),
                ),
                TextButton(
                  onPressed: () => _bukaForm(pembayaran: p),
                  child: const Text('Edit'),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: () => _hapus(p),
                  child: const Text('Hapus'),
                ),
              ],
            ),
            if (p.sisaBelumDialokasikan > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: memproses ? null : () => _bagikanSisa(p),
                  icon: memproses
                      ? const SizedBox(
                          width: AppSpacing.lg,
                          height: AppSpacing.lg,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.playlist_add_check),
                  label: const Text('Bagikan sisa'),
                ),
              ),
            AnimatedSize(
              duration: AppMotion.hormati(context, AppMotion.expand),
              curve: AppMotion.expandCurve,
              child: expanded
                  ? _buildRincian(p, barisStyle)
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barisNilai(String label, int nilai, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              formatRupiah(nilai),
              style: style,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _labelKewajiban(String id) {
    final kewajiban = _kewajibanById[id];
    return kewajiban == null ? 'Tagihan' : 'Periode ${kewajiban.nomorPeriode}';
  }

  Widget _buildRincian(Pembayaran p, TextStyle barisStyle) {
    final theme = Theme.of(context);
    final perKewajiban = <String, int>{};
    for (final a in p.alokasi) {
      perKewajiban[a.kewajibanId] =
          (perKewajiban[a.kewajibanId] ?? 0) + a.nominal;
    }
    final entries = perKewajiban.entries.toList()
      ..sort((a, b) {
        final nomorA = _kewajibanById[a.key]?.nomorPeriode;
        final nomorB = _kewajibanById[b.key]?.nomorPeriode;
        if (nomorA == null && nomorB == null) return 0;
        if (nomorA == null) return 1;
        if (nomorB == null) return -1;
        return nomorA.compareTo(nomorB);
      });
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rincian', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          if (_gagalMemuatKewajiban) ...[
            Text(
              'Gagal memuat nama Tagihan.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            TextButton(
              onPressed: _muatLabelKewajibanTerbuka,
              child: const Text('Coba lagi'),
            ),
          ],
          if (entries.isEmpty)
            const Text('Belum ada Rincian')
          else
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(_labelKewajiban(entry.key))),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        formatRupiah(entry.value),
                        style: barisStyle,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

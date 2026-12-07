import 'package:material_ui/material_ui.dart';

import '../../../domain/models/catatan_servis.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/section_card.dart';
import 'servis_form_screen.dart';

/// Tab Servis: total biaya, daftar Catatan Servis, dan FAB `Catat Servis`
/// (DESIGN.md §6.6, SCR-33, NAV-03).
class ServisScreen extends StatefulWidget {
  const ServisScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<ServisScreen> createState() => _ServisScreenState();
}

class _ServisScreenState extends State<ServisScreen> {
  List<CatatanServis> _items = [];
  Map<String, int> _periodeByServisId = {};
  bool _loading = true;
  String? _error;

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
      final servis = await widget.service.ambilRiwayatServis();
      final kewajiban = await widget.service.ambilKewajiban();
      final penyesuaian = await widget.service.ambilPenyesuaian();
      final nomorByKewajibanId = {
        for (final k in kewajiban) k.id: k.nomorPeriode,
      };
      final periodeByServisId = <String, int>{};
      for (final p in penyesuaian) {
        final servisId = p.servisId;
        if (servisId == null) continue;
        final nomor = nomorByKewajibanId[p.kewajibanId];
        if (nomor != null) periodeByServisId[servisId] = nomor;
      }
      if (!mounted) return false;
      setState(() {
        _items = servis;
        _periodeByServisId = periodeByServisId;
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

  int get _totalBiaya =>
      _items.fold(0, (total, servis) => total + servis.biaya);

  Future<void> _bukaForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServisFormScreen(service: widget.service),
      ),
    );
    if (mounted) await _muat();
  }

  void _bukaDetail() {
    // Detail Servis menyusul di ticket 11.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Detail Servis belum tersedia.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servis')),
      body: SafeArea(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Catat Servis',
        onPressed: _bukaForm,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Memuat Servis...');
    }
    if (_error != null) {
      return ErrorRetry(
        message: 'Gagal memuat Servis.',
        details: _error,
        onRetry: () => _muat(tampilkanLoading: true),
      );
    }
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.build_outlined,
        title: 'Belum ada Servis',
        description:
            'Catat perawatan mobil untuk mulai mencatat riwayat Servis.',
        ctaLabel: 'Catat Servis',
        onCta: _bukaForm,
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildTotal(),
          for (final servis in _items) _buildCard(servis),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildTotal() {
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
          Text('Total biaya', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          MoneyText(_totalBiaya, hero: true),
        ],
      ),
    );
  }

  Widget _buildCard(CatatanServis servis) {
    final theme = Theme.of(context);
    final periode = _periodeByServisId[servis.id];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(servis.jenis, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    formatTanggal(servis.tanggalServis),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            MoneyText(servis.biaya, label: 'Biaya'),
            if (periode != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text('→ Periode $periode'),
            ],
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _bukaDetail,
                child: const Text('Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

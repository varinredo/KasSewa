import 'package:material_ui/material_ui.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/services/izin_notifikasi.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/app_tab.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/stat_tile.dart';
import '../../core/widgets/status_chip.dart';
import '../payment/payment_screen.dart';
import '../setup/setup_screen.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.service,
    required this.onPilihTab,
    this.izinNotifikasi,
  });

  final KasSewaService service;
  final ValueChanged<AppTab> onPilihTab;
  final IzinNotifikasiGateway? izinNotifikasi;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = HomeViewModel(service: widget.service);
    _vm.addListener(_onChange);
    _vm.muat();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _bukaSetup() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SetupScreen(
          service: widget.service,
          onSelesai: () => Navigator.of(context).pop(),
          izinNotifikasi: widget.izinNotifikasi,
        ),
      ),
    );
    await _vm.muat();
  }

  Future<void> _bukaCatatPembayaran() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentScreen(service: widget.service),
      ),
    );
    await _vm.muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KasSewa')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_vm.loading && _vm.state == null) {
      return const LoadingView(message: 'Memuat data...');
    }

    if (_vm.error != null && _vm.state == null) {
      return ErrorRetry(details: _vm.error, onRetry: _vm.muat);
    }

    final state = _vm.state;
    if (state == null || state is DashboardButuhSetup) {
      return _buildSetupState();
    }

    if (state is DashboardNonaktif) {
      return _buildNonaktifState(state);
    }

    final aktif = state as DashboardAktif;
    return RefreshIndicator(
      onRefresh: _vm.muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _buildKewajibanPeriodeBerjalan(aktif),
          const SizedBox(height: AppSpacing.lg),
          _buildTunggakan(context, aktif),
          const SizedBox(height: AppSpacing.lg),
          _buildRingkasanPerjanjian(aktif),
          const SizedBox(height: AppSpacing.lg),
          _buildAksi(),
        ],
      ),
    );
  }

  Widget _buildNonaktifState(DashboardNonaktif nonaktif) {
    final p = nonaktif.perjanjian;
    return RefreshIndicator(
      onRefresh: _vm.muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: 'Perjanjian Sewa Nonaktif',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('Mulai', formatTanggal(p.tanggalMulai)),
                if (p.tanggalBerakhir != null)
                  _row('Berakhir', formatTanggal(p.tanggalBerakhir!)),
                _row(
                  'Tarif',
                  '${formatRupiah(p.tarifPerPeriode)} / Periode Sewa',
                  amount: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'Ringkasan',
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Jumlah periode',
                    value: '${nonaktif.jumlahPeriode}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Total dibayar',
                    value: formatRupiah(nonaktif.totalDibayar),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Total Tunggakan',
                    value: formatRupiah(nonaktif.totalTunggakan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'Aksi',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => widget.onPilihTab(AppTab.tagihan),
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Riwayat Kewajiban'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => widget.onPilihTab(AppTab.pembayaran),
                  icon: const Icon(Icons.history),
                  label: const Text('Riwayat Pembayaran'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupState() {
    return EmptyState(
      icon: Icons.assignment_outlined,
      title: 'Belum ada Perjanjian Sewa',
      description: 'Buat Perjanjian Sewa dulu untuk mulai mencatat Kewajiban per Periode Sewa.',
      ctaLabel: 'Buat Perjanjian Sewa',
      onCta: _bukaSetup,
    );
  }

  Widget _buildRingkasanPerjanjian(DashboardAktif aktif) {
    final p = aktif.perjanjian;
    return SectionCard(
      title: 'Perjanjian Sewa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.identitasMobil != null) _row('Mobil', p.identitasMobil!),
          if (p.namaPemberiSewa != null)
            _row('Pemberi sewa', p.namaPemberiSewa!),
          _row(
            'Tarif',
            '${formatRupiah(p.tarifPerPeriode)} / Periode Sewa',
            amount: true,
          ),
          _row('Mulai', formatTanggal(p.tanggalMulai)),
        ],
      ),
    );
  }

  Widget _buildKewajibanPeriodeBerjalan(DashboardAktif aktif) {
    final k = aktif.kewajibanPeriodeBerjalan;
    final theme = Theme.of(context);
    final total = k.totalJatuhTempo;
    final dialokasikan = k.totalDialokasikan.clamp(0, total);
    final progress = total <= 0 ? 0.0 : dialokasikan / total;
    return SectionCard(
      title: 'Periode berjalan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _statusRow(k.status),
          const SizedBox(height: AppSpacing.sm),
          Text(
            formatRupiah(total),
            style: AppTypography.tabularFigures(
              (theme.textTheme.headlineMedium ?? const TextStyle()).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sisa ${formatRupiah(k.sisa)}',
            style: AppTypography.tabularFigures(
              theme.textTheme.bodyMedium ?? const TextStyle(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row(
            'Periode',
            'Periode ${k.nomorPeriode} (${formatTanggal(k.periodeMulai)} - ${formatTanggal(k.periodeSelesai)})',
          ),
          _row('Jatuh tempo', formatTanggal(k.jatuhTempo)),
          _row('Nominal', formatRupiah(total), amount: true),
          _row('Sisa', formatRupiah(k.sisa), amount: true),
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(value: progress),
        ],
      ),
    );
  }

  Widget _buildTunggakan(BuildContext context, DashboardAktif aktif) {
    final theme = Theme.of(context);
    final total = aktif.totalTunggakan;
    return SectionCard(
      title: 'Tunggakan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatRupiah(total),
            style: AppTypography.tabularFigures(
              (theme.textTheme.headlineMedium ?? const TextStyle()).copyWith(
                color: total > 0 ? theme.colorScheme.error : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            total > 0
                ? 'Total sisa Kewajiban yang sudah jatuh tempo dan belum lunas.'
                : 'Tidak ada tunggakan jatuh tempo.',
          ),
        ],
      ),
    );
  }

  Widget _buildAksi() {
    return SectionCard(
      title: 'Aksi cepat',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: _bukaCatatPembayaran,
            icon: const Icon(Icons.payments),
            label: const Text('Catat Pembayaran'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => widget.onPilihTab(AppTab.tagihan),
            icon: const Icon(Icons.list_alt),
            label: const Text('Riwayat Kewajiban'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => widget.onPilihTab(AppTab.pembayaran),
            icon: const Icon(Icons.history),
            label: const Text('Riwayat Pembayaran'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => widget.onPilihTab(AppTab.pengaturan),
            icon: const Icon(Icons.settings),
            label: const Text('Pengaturan'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool amount = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.lg * 7,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: amount
                  ? AppTypography.tabularFigures(
                      theme.textTheme.bodyMedium ?? const TextStyle(),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusRow(StatusKewajiban status) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          SizedBox(
            width: AppSpacing.lg * 7,
            child: Text(
              'Status',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          StatusChip(status: status),
        ],
      ),
    );
  }
}

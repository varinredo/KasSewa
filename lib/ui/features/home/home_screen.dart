import 'package:material_ui/material_ui.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/services/izin_notifikasi.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/app_tab.dart';
import '../../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/stat_tile.dart';
import '../../core/widgets/status_chip.dart';
import '../pembayaran/pembayaran_form_screen.dart';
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
        builder: (_) => PembayaranFormScreen(service: widget.service),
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
          _buildHeroPeriodeBerjalan(aktif),
          const SizedBox(height: AppSpacing.xl),
          _buildTunggakan(aktif),
          const SizedBox(height: AppSpacing.xl),
          _buildRingkasanSewa(aktif),
          const SizedBox(height: AppSpacing.xxl),
          _buildAksiUtama(),
        ],
      ),
    );
  }

  Widget _buildNonaktifState(DashboardNonaktif nonaktif) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _vm.muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: 'Sewa Nonaktif',
            child: Text(
              _rentangSewa(nonaktif),
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Periode',
                  value: '${nonaktif.jumlahPeriode}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Dibayar',
                  value: formatRupiah(nonaktif.totalDibayar),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Tunggakan',
                  value: formatRupiah(nonaktif.totalTunggakan),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => widget.onPilihTab(AppTab.tagihan),
                  child: const Text('Lihat Tagihan'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => widget.onPilihTab(AppTab.pembayaran),
                  child: const Text('Lihat Pembayaran'),
                ),
              ),
            ],
          ),
          if (nonaktif.totalTunggakan > 0) ...[
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _bukaCatatPembayaran,
                child: const Text('Lunasi Tunggakan'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _rentangSewa(DashboardNonaktif nonaktif) {
    final mulai = nonaktif.perjanjian.tanggalMulai;
    final berakhir = nonaktif.perjanjian.tanggalBerakhir;
    if (berakhir == null ||
        (mulai.year == berakhir.year &&
            mulai.month == berakhir.month &&
            mulai.day == berakhir.day)) {
      return formatTanggal(mulai);
    }
    return formatRentangTanggal(mulai, berakhir);
  }

  Widget _buildSetupState() {
    return EmptyState(
      icon: Icons.directions_car_outlined,
      title: 'Belum ada Sewa',
      description:
          'Buat Sewa pertamamu untuk mulai mencatat Tagihan dan Pembayaran.',
      ctaLabel: 'Buat Sewa',
      onCta: _bukaSetup,
    );
  }

  Widget _buildHeroPeriodeBerjalan(DashboardAktif aktif) {
    final k = aktif.kewajibanPeriodeBerjalan;
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Periode berjalan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(status: k.status),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Periode ${k.nomorPeriode}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          MoneyText(
            k.totalJatuhTempo,
            hero: true,
            label: 'Nominal jatuh tempo',
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sisa ${formatRupiah(k.sisa)}',
            style: AppTypography.tabularFigures(
              theme.textTheme.bodyMedium ?? const TextStyle(),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Jatuh tempo ${formatTanggal(k.jatuhTempo)}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(terbayar: k.totalDialokasikan, total: k.totalJatuhTempo),
        ],
      ),
    );
  }

  Widget _buildTunggakan(DashboardAktif aktif) {
    final theme = Theme.of(context);
    final total = aktif.totalTunggakan;
    return SectionCard(
      title: 'Tunggakan',
      child: total > 0
          ? Text(
              formatRupiah(total),
              style: AppTypography.tabularFigures(
                (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            )
          : Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.check_circle_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Tidak ada Tunggakan',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRingkasanSewa(DashboardAktif aktif) {
    final p = aktif.perjanjian;
    final theme = Theme.of(context);
    final identitas = [
      p.identitasMobil,
      p.namaPemberiSewa,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    return SectionCard(
      title: 'Sewa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (identitas.isNotEmpty) ...[
            Text(identitas, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            '${formatRupiah(p.tarifPerPeriode)} / Periode',
            style: AppTypography.tabularFigures(
              theme.textTheme.bodyMedium ?? const TextStyle(),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Mulai ${formatTanggal(p.tanggalMulai)}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildAksiUtama() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _bukaCatatPembayaran,
        child: const Text('Catat Pembayaran'),
      ),
    );
  }
}

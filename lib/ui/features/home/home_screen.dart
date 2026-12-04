import 'package:material_ui/material_ui.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../setup/setup_screen.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.service});

  final KasSewaService service;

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
        ),
      ),
    );
    await _vm.muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KasSewa')),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_vm.loading && _vm.state == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_vm.error != null && _vm.state == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Gagal memuat data.\n${_vm.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _vm.muat, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }

    final state = _vm.state;
    if (state == null || state is DashboardButuhSetup) {
      return _buildSetupState(context);
    }

    final aktif = state as DashboardAktif;
    return RefreshIndicator(
      onRefresh: _vm.muat,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildRingkasanPerjanjian(context, aktif),
          const SizedBox(height: 16),
          _buildKewajibanPeriodeBerjalan(context, aktif),
          const SizedBox(height: 16),
          _buildTunggakan(context, aktif),
        ],
      ),
    );
  }

  Widget _buildSetupState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.assignment_outlined, size: 64),
            const SizedBox(height: 16),
            Text(
              'Belum ada Perjanjian Sewa',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Buat Perjanjian Sewa dulu untuk mulai mencatat kewajiban per periode sewa.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _bukaSetup,
              icon: const Icon(Icons.add),
              label: const Text('Buat Perjanjian Sewa'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasanPerjanjian(BuildContext context, DashboardAktif aktif) {
    final p = aktif.perjanjian;
    final detail = <String>[
      'Mulai: ${formatTanggal(p.tanggalMulai)}',
      'Tarif: ${formatRupiah(p.tarifPerPeriode)} / periode',
      if (p.namaPemberiSewa != null) 'Pemberi sewa: ${p.namaPemberiSewa}',
      if (p.identitasMobil != null) 'Mobil: ${p.identitasMobil}',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perjanjian Sewa Aktif',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final line in detail) Text(line),
          ],
        ),
      ),
    );
  }

  Widget _buildKewajibanPeriodeBerjalan(
    BuildContext context,
    DashboardAktif aktif,
  ) {
    final k = aktif.kewajibanPeriodeBerjalan;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periode berjalan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _row(
              'Periode',
              'Periode ${k.nomorPeriode} (${formatTanggal(k.periodeMulai)} - ${formatTanggal(k.periodeSelesai)})',
            ),
            _row('Jatuh tempo', formatTanggal(k.jatuhTempo)),
            _row('Nominal', formatRupiah(k.totalJatuhTempo)),
            _row('Sisa', formatRupiah(k.sisa)),
            _row('Status', _labelStatus(k.status)),
          ],
        ),
      ),
    );
  }

  Widget _buildTunggakan(BuildContext context, DashboardAktif aktif) {
    final total = aktif.totalTunggakan;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tunggakan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              formatRupiah(total),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: total > 0 ? Theme.of(context).colorScheme.error : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              total > 0
                  ? 'Total sisa kewajiban yang sudah jatuh tempo dan belum lunas.'
                  : 'Tidak ada tunggakan jatuh tempo.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _labelStatus(StatusKewajiban status) {
    return switch (status) {
      StatusKewajiban.belumBayar => 'Belum Bayar',
      StatusKewajiban.sebagian => 'Sebagian',
      StatusKewajiban.lunas => 'Lunas',
    };
  }
}

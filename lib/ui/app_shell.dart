import 'package:material_ui/material_ui.dart';

import '../domain/models/dashboard_state.dart';
import '../domain/services/backup_file_gateway.dart';
import '../domain/services/izin_notifikasi.dart';
import '../domain/services/kassewa_service.dart';
import 'core/app_tab.dart';
import 'core/content_width.dart';
import 'features/home/home_screen.dart';
import 'features/kewajiban/kewajiban_list_screen.dart';
import 'features/pembayaran/pembayaran_list_screen.dart';
import 'features/servis/servis_screen.dart';
import 'features/settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.service,
    this.gateway,
    this.izinNotifikasi,
  });

  final KasSewaService service;
  final BackupFileGateway? gateway;
  final IzinNotifikasiGateway? izinNotifikasi;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _tab = AppTab.beranda;
  int _reloadEpoch = 0;
  int _tunggakan = 0;

  @override
  void initState() {
    super.initState();
    widget.service.sinkronkanPengingat().catchError((_) {});
    _muatTunggakan();
  }

  Future<void> _muatTunggakan() async {
    try {
      final state = await widget.service.lihatDashboard();
      if (!mounted) return;
      final tunggakan = switch (state) {
        DashboardAktif(:final totalTunggakan) => totalTunggakan,
        DashboardNonaktif(:final totalTunggakan) => totalTunggakan,
        DashboardButuhSetup() => 0,
      };
      if (tunggakan != _tunggakan) {
        setState(() => _tunggakan = tunggakan);
      }
    } catch (_) {
      // Badge mempertahankan nilai terakhir; layar tab melaporkan errornya.
    }
  }

  void _pilihTab(AppTab tab) {
    setState(() {
      _tab = tab;
      // Key baru memaksa tab dibangun ulang: scroll dan filter ikut reset
      // (NAV-05).
      _reloadEpoch += 1;
    });
    _muatTunggakan();
  }

  void _muatUlangSemuaTab() {
    setState(() => _reloadEpoch += 1);
    _muatTunggakan();
  }

  Widget _buildTab() {
    return switch (_tab) {
      AppTab.beranda => HomeScreen(
        service: widget.service,
        onPilihTab: _pilihTab,
        izinNotifikasi: widget.izinNotifikasi,
      ),
      AppTab.tagihan => KewajibanListScreen(service: widget.service),
      AppTab.pembayaran => PembayaranListScreen(service: widget.service),
      AppTab.servis => ServisScreen(service: widget.service),
      AppTab.pengaturan => SettingsScreen(
        service: widget.service,
        gateway: widget.gateway,
        izinNotifikasi: widget.izinNotifikasi,
        onDataImported: _muatUlangSemuaTab,
      ),
    };
  }

  NavigationDestination _destination(AppTab tab) {
    final tampilkanBadge = tab == AppTab.tagihan && _tunggakan > 0;
    return NavigationDestination(
      icon: _tabIcon(tab.icon, tampilkanBadge),
      selectedIcon: _tabIcon(tab.selectedIcon, tampilkanBadge),
      label: tab.label,
    );
  }

  Widget _tabIcon(IconData icon, bool tampilkanBadge) {
    final child = Icon(icon);
    if (!tampilkanBadge) return child;
    // Badge tanpa label = titik tanpa angka (NAV-08).
    return Badge(child: child);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ContentWidth(
        child: KeyedSubtree(
          key: ValueKey('${_tab.name}-$_reloadEpoch'),
          child: _buildTab(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: (index) => _pilihTab(AppTab.values[index]),
        destinations: [for (final tab in AppTab.values) _destination(tab)],
      ),
    );
  }
}

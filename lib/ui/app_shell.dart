import 'package:material_ui/material_ui.dart';

import '../domain/services/backup_file_gateway.dart';
import '../domain/services/kassewa_service.dart';
import 'core/app_tab.dart';
import 'core/content_width.dart';
import 'features/home/home_screen.dart';
import 'features/kewajiban/kewajiban_list_screen.dart';
import 'features/pembayaran/pembayaran_list_screen.dart';
import 'features/settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.service,
    this.gateway,
    this.backupGateway,
    this.backupFileGateway,
    this.fileGateway,
  });

  final KasSewaService service;
  final BackupFileGateway? gateway;
  final BackupFileGateway? backupGateway;
  final BackupFileGateway? backupFileGateway;
  final BackupFileGateway? fileGateway;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _tab = AppTab.beranda;
  int _reloadEpoch = 0;

  void _pilihTab(AppTab tab) {
    setState(() {
      _tab = tab;
      _reloadEpoch += 1;
    });
  }

  Widget _buildTab() {
    return switch (_tab) {
      AppTab.beranda => HomeScreen(
        service: widget.service,
        onPilihTab: _pilihTab,
      ),
      AppTab.kewajiban => KewajibanListScreen(service: widget.service),
      AppTab.pembayaran => PembayaranListScreen(service: widget.service),
      AppTab.pengaturan => SettingsScreen(
        service: widget.service,
        gateway: widget.gateway,
        backupGateway: widget.backupGateway,
        backupFileGateway: widget.backupFileGateway,
        fileGateway: widget.fileGateway,
      ),
    };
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
        destinations: [
          for (final tab in AppTab.values)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'domain/services/backup_file_gateway.dart';
import 'domain/services/kassewa_service.dart';
import 'ui/app_shell.dart';
import 'ui/core/app_theme.dart';

class KasSewaApp extends StatelessWidget {
  const KasSewaApp({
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

  BackupFileGateway? get _gateway =>
      gateway ?? backupGateway ?? backupFileGateway ?? fileGateway;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasSewa',
      theme: KasSewaTheme.light,
      darkTheme: KasSewaTheme.dark,
      themeMode: ThemeMode.system,
      home: AppShell(
        service: service,
        gateway: _gateway,
        backupGateway: _gateway,
        backupFileGateway: _gateway,
        fileGateway: _gateway,
      ),
    );
  }
}

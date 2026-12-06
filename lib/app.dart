import 'package:material_ui/material_ui.dart';

import 'domain/services/kassewa_service.dart';
import 'ui/app_shell.dart';
import 'ui/core/app_theme.dart';

class KasSewaApp extends StatelessWidget {
  const KasSewaApp({super.key, required this.service});

  final KasSewaService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasSewa',
      theme: KasSewaTheme.light,
      darkTheme: KasSewaTheme.dark,
      themeMode: ThemeMode.system,
      home: AppShell(service: service),
    );
  }
}

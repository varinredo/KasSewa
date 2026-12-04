import 'package:material_ui/material_ui.dart';

import 'domain/services/kassewa_service.dart';
import 'ui/features/home/home_screen.dart';

class KasSewaApp extends StatelessWidget {
  const KasSewaApp({super.key, required this.service});

  final KasSewaService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasSewa',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: HomeScreen(service: service),
    );
  }
}

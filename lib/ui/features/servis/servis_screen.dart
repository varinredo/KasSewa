import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';

/// Tab Servis sementara: daftar dan form Servis menyusul.
class ServisScreen extends StatelessWidget {
  const ServisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servis')),
      body: const SafeArea(
        child: EmptyState(
          icon: Icons.build_outlined,
          title: 'Belum ada Servis',
          description: 'Pencatatan Servis akan tersedia di sini.',
        ),
      ),
    );
  }
}

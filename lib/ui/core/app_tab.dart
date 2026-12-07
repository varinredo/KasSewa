import 'package:material_ui/material_ui.dart';

enum AppTab {
  beranda('Beranda', Icons.home_outlined, Icons.home),
  tagihan('Tagihan', Icons.receipt_long_outlined, Icons.receipt_long),
  pembayaran('Pembayaran', Icons.payments_outlined, Icons.payments),
  servis('Servis', Icons.build_outlined, Icons.build),
  pengaturan('Pengaturan', Icons.settings_outlined, Icons.settings);

  const AppTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

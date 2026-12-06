import 'package:material_ui/material_ui.dart';

enum AppTab { beranda, kewajiban, pembayaran, pengaturan }

extension AppTabDisplay on AppTab {
  String get label => switch (this) {
    AppTab.beranda => 'Beranda',
    AppTab.kewajiban => 'Kewajiban',
    AppTab.pembayaran => 'Pembayaran',
    AppTab.pengaturan => 'Pengaturan',
  };

  IconData get icon => switch (this) {
    AppTab.beranda => Icons.home_outlined,
    AppTab.kewajiban => Icons.receipt_long_outlined,
    AppTab.pembayaran => Icons.payments_outlined,
    AppTab.pengaturan => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppTab.beranda => Icons.home,
    AppTab.kewajiban => Icons.receipt_long,
    AppTab.pembayaran => Icons.payments,
    AppTab.pengaturan => Icons.settings,
  };
}

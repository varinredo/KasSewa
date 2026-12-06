import 'kewajiban.dart';
import 'perjanjian_sewa.dart';

sealed class DashboardState {
  const DashboardState();
}

class DashboardButuhSetup extends DashboardState {
  const DashboardButuhSetup();
}

class DashboardAktif extends DashboardState {
  const DashboardAktif({
    required this.perjanjian,
    required this.kewajibanPeriodeBerjalan,
    required this.totalTunggakan,
  });

  final PerjanjianSewa perjanjian;
  final Kewajiban kewajibanPeriodeBerjalan;
  final int totalTunggakan;
}

class DashboardNonaktif extends DashboardState {
  const DashboardNonaktif({
    required this.perjanjian,
    required this.jumlahPeriode,
    required this.totalTunggakan,
    required this.totalDibayar,
  });

  final PerjanjianSewa perjanjian;
  final int jumlahPeriode;
  final int totalTunggakan;
  final int totalDibayar;
}

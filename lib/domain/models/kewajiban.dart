enum StatusKewajiban { belumBayar, sebagian, lunas }

class Kewajiban {
  const Kewajiban({
    required this.id,
    required this.perjanjianId,
    required this.nomorPeriode,
    required this.periodeMulai,
    required this.periodeSelesai,
    required this.jatuhTempo,
    required this.nominalPokok,
    required this.totalPenyesuaian,
    required this.totalJatuhTempo,
    required this.totalDialokasikan,
    required this.sisa,
    required this.status,
  });

  final String id;
  final String perjanjianId;
  final int nomorPeriode;
  final DateTime periodeMulai;
  final DateTime periodeSelesai;
  final DateTime jatuhTempo;
  final int nominalPokok;
  final int totalPenyesuaian;
  final int totalJatuhTempo;
  final int totalDialokasikan;
  final int sisa;
  final StatusKewajiban status;

  bool terlambatPada(DateTime hariIni) =>
      hariIni.isAfter(jatuhTempo) && status != StatusKewajiban.lunas;

  bool sudahJatuhTempoPada(DateTime hariIni) =>
      !hariIni.isBefore(jatuhTempo);
}

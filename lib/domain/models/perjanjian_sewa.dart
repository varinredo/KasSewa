class PerubahanTarif {
  const PerubahanTarif({
    required this.tanggalBerlaku,
    required this.tarifPerPeriode,
  });

  final DateTime tanggalBerlaku;
  final int tarifPerPeriode;
}

class PerjanjianSewa {
  const PerjanjianSewa({
    required this.id,
    required this.tanggalMulai,
    required this.tarifPerPeriode,
    this.namaPemberiSewa,
    this.identitasMobil,
    this.catatan,
    this.aktif = true,
    this.tanggalBerakhir,
    this.perubahanTarif = const <PerubahanTarif>[],
  });

  final String id;
  final DateTime tanggalMulai;
  final int tarifPerPeriode;
  final String? namaPemberiSewa;
  final String? identitasMobil;
  final String? catatan;
  final bool aktif;
  final DateTime? tanggalBerakhir;
  final List<PerubahanTarif> perubahanTarif;
}

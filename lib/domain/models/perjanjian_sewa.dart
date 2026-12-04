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
  });

  final String id;
  final DateTime tanggalMulai;
  final int tarifPerPeriode;
  final String? namaPemberiSewa;
  final String? identitasMobil;
  final String? catatan;
  final bool aktif;
  final DateTime? tanggalBerakhir;
}

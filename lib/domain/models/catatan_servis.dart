class CatatanServis {
  const CatatanServis({
    required this.id,
    required this.tanggalServis,
    required this.jenis,
    required this.biaya,
    this.keterangan,
    this.buktiFoto = const <String>[],
  });

  final String id;
  final DateTime tanggalServis;
  final String jenis;
  final int biaya;
  final String? keterangan;
  final List<String> buktiFoto;
}

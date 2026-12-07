enum TipePenyesuaian { potongan, biayaTambahan }

class Penyesuaian {
  const Penyesuaian({
    required this.id,
    required this.kewajibanId,
    this.perjanjianId,
    this.servisId,
    required this.tipe,
    required this.nominal,
    required this.alasan,
    required this.tanggalPenyesuaian,
    this.catatan,
    this.buktiFoto = const <String>[],
  });

  final String id;
  final String kewajibanId;
  final String? perjanjianId;
  final String? servisId;
  final TipePenyesuaian tipe;
  final int nominal;
  final String alasan;
  final DateTime tanggalPenyesuaian;
  final String? catatan;
  final List<String> buktiFoto;
}

enum TipePenyesuaian { potongan, biayaTambahan }

// Alias kosakata alternatif (lihat GLOSSARY) untuk kompatibilitas pemanggil.
typedef JenisPenyesuaian = TipePenyesuaian;

class Penyesuaian {
  Penyesuaian({
    required this.id,
    required this.kewajibanId,
    this.perjanjianId,
    TipePenyesuaian? tipe,
    TipePenyesuaian? jenis,
    int? nominal,
    String? alasan,
    String? reason,
    DateTime? tanggalPenyesuaian,
    DateTime? tanggalCatatan,
    DateTime? tanggalPenyesuaianKewajiban,
    DateTime? tanggalDibuat,
    DateTime? tanggal,
    String? catatan,
    String? note,
    List<String>? buktiFoto,
  }) : tipe = tipe ?? jenis ?? TipePenyesuaian.potongan,
       nominal = nominal ?? 0,
       alasan = _firstNonEmpty(alasan, reason) ?? '',
       tanggalPenyesuaian =
           tanggalPenyesuaian ??
           tanggalCatatan ??
           tanggalPenyesuaianKewajiban ??
           tanggalDibuat ??
           tanggal ??
           DateTime.now(),
       catatan = catatan ?? note,
       buktiFoto = buktiFoto ?? const <String>[];

  final String id;
  final String kewajibanId;
  final String? perjanjianId;
  final TipePenyesuaian tipe;
  final int nominal;
  final String alasan;
  final DateTime tanggalPenyesuaian;
  final String? catatan;
  final List<String> buktiFoto;

  static String? _firstNonEmpty(String? a, String? b) {
    if (a != null && a.trim().isNotEmpty) return a.trim();
    if (b != null && b.trim().isNotEmpty) return b.trim();
    return null;
  }

  // Alias pembacaan untuk pemanggil yang memakai kosakata alternatif.
  TipePenyesuaian get jenis => tipe;
  String? get reason => alasan.isEmpty ? null : alasan;
  String? get note => catatan;
  DateTime get tanggal => tanggalPenyesuaian;
  DateTime get tanggalCatatan => tanggalPenyesuaian;
  DateTime get tanggalPenyesuaianKewajiban => tanggalPenyesuaian;
}

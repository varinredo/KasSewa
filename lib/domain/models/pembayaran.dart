class Alokasi {
  const Alokasi({
    required this.id,
    required this.pembayaranId,
    required this.kewajibanId,
    int? nominal,
    int? jumlah,
    int? jumlahAlokasi,
  }) : nominal = nominal ?? jumlah ?? jumlahAlokasi ?? 0;

  final String id;
  final String pembayaranId;
  final String kewajibanId;
  final int nominal;

  int get jumlah => nominal;
  int get jumlahAlokasi => nominal;
}

class Pembayaran {
  Pembayaran({
    required this.id,
    required this.perjanjianId,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    this.catatan,
    List<String>? buktiFoto,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
  }) : tanggalBayar =
           tanggalBayar ??
           tanggal ??
           tanggalPembayaran ??
           (throw ArgumentError('tanggalBayar wajib diisi')),
       nominal =
           nominal ??
           jumlah ??
           nominalBayar ??
           nominalPembayaran ??
           jumlahBayar ??
           0,
       buktiFoto = buktiFoto ?? const <String>[],
       alokasi = alokasi ?? alokasis ?? daftarAlokasi ?? const <Alokasi>[];

  final String id;
  final String perjanjianId;
  final DateTime tanggalBayar;
  final int nominal;
  final String? catatan;
  final List<String> buktiFoto;
  final List<Alokasi> alokasi;

  DateTime get tanggal => tanggalBayar;
  DateTime get tanggalPembayaran => tanggalBayar;
  int get jumlah => nominal;
  int get nominalBayar => nominal;
  int get nominalPembayaran => nominal;
  int get jumlahBayar => nominal;

  List<Alokasi> get alokasis => alokasi;
  List<Alokasi> get daftarAlokasi => alokasi;

  int get totalDialokasikan =>
      alokasi.fold<int>(0, (sum, a) => sum + a.nominal);
  int get sisaBelumDialokasikan => nominal - totalDialokasikan;
  int get jumlahTeralokasi => totalDialokasikan;
  int get jumlahBelumDialokasikan => sisaBelumDialokasikan;
}

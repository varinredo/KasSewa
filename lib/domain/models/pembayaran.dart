class Alokasi {
  const Alokasi({
    required this.id,
    required this.pembayaranId,
    required this.kewajibanId,
    int? nominal,
  }) : nominal = nominal ?? 0;

  final String id;
  final String pembayaranId;
  final String kewajibanId;
  final int nominal;
}

class Pembayaran {
  Pembayaran({
    required this.id,
    required this.perjanjianId,
    DateTime? tanggalBayar,
    int? nominal,
    this.catatan,
    List<String>? buktiFoto,
    List<Alokasi>? alokasi,
  }) : tanggalBayar =
           tanggalBayar ?? (throw ArgumentError('tanggalBayar wajib diisi')),
       nominal = nominal ?? 0,
       buktiFoto = buktiFoto ?? const <String>[],
       alokasi = alokasi ?? const <Alokasi>[];

  final String id;
  final String perjanjianId;
  final DateTime tanggalBayar;
  final int nominal;
  final String? catatan;
  final List<String> buktiFoto;
  final List<Alokasi> alokasi;

  int get totalDialokasikan =>
      alokasi.fold<int>(0, (sum, a) => sum + a.nominal);
  int get sisaBelumDialokasikan => nominal - totalDialokasikan;
}

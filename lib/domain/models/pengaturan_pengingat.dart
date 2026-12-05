class PengaturanPengingat {
  const PengaturanPengingat({
    this.aktif = true,
    this.jam = jamDefault,
    this.menit = menitDefault,
  });

  static const int jamDefault = 8;
  static const int menitDefault = 0;

  final bool aktif;
  final int jam;
  final int menit;
}

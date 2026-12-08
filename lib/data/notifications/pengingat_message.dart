import '../../domain/models/kewajiban.dart';
import '../../ui/core/formatters.dart';

/// Judul notifikasi pengingat jatuh tempo (SCR-58).
const String judulPengingat = 'Pengingat sewa';

/// Body notifikasi pengingat jatuh tempo (SCR-58).
///
/// Nominal yang disebut adalah sisa Tagihan: jumlah yang masih harus dibayar
/// agar Periode ini lunas.
String pesanPengingat(Kewajiban kewajiban) {
  return 'Periode ${kewajiban.nomorPeriode} jatuh tempo hari ini: '
      '${formatRupiah(kewajiban.sisa)}';
}

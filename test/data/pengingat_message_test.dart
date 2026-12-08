import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/data/notifications/pengingat_message.dart';
import 'package:kassewa/domain/models/kewajiban.dart';

void main() {
  test('copy notifikasi mengikuti SCR-58', () {
    final kewajiban = Kewajiban(
      id: 'k3',
      perjanjianId: 'p1',
      nomorPeriode: 3,
      periodeMulai: DateTime(2026, 1, 15),
      periodeSelesai: DateTime(2026, 1, 21),
      jatuhTempo: DateTime(2026, 1, 21),
      nominalPokok: 600000,
      totalPenyesuaian: -50000,
      totalJatuhTempo: 550000,
      totalDialokasikan: 300000,
      sisa: 250000,
      status: StatusKewajiban.sebagian,
    );

    expect(judulPengingat, 'Pengingat sewa');
    expect(
      pesanPengingat(kewajiban),
      'Periode 3 jatuh tempo hari ini: Rp 250.000',
    );
  });
}

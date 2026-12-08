import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pengaturan_pengingat.dart';
import 'package:kassewa/domain/services/pengingat_scheduler.dart';

class _FakeScheduler implements PengingatScheduler {
  Kewajiban? scheduled;
  PengaturanPengingat? settings;
  String? cancelled;

  @override
  Stream<String> get ketukanPengingat => const Stream.empty();

  @override
  Future<void> jadwalkanPengingat({
    required Kewajiban kewajiban,
    required PengaturanPengingat pengaturan,
  }) async {
    scheduled = kewajiban;
    settings = pengaturan;
  }

  @override
  Future<void> batalkanPengingat(String kewajibanId) async {
    cancelled = kewajibanId;
  }
}

void main() {
  test('pengingat scheduler seam can be implemented', () async {
    final scheduler = _FakeScheduler();
    final k = Kewajiban(
      id: 'k1',
      perjanjianId: 'p1',
      nomorPeriode: 1,
      periodeMulai: DateTime(2026, 1, 1),
      periodeSelesai: DateTime(2026, 1, 7),
      jatuhTempo: DateTime(2026, 1, 7),
      nominalPokok: 600000,
      totalPenyesuaian: 0,
      totalJatuhTempo: 600000,
      totalDialokasikan: 0,
      sisa: 600000,
      status: StatusKewajiban.belumBayar,
    );
    final pengaturan = const PengaturanPengingat(aktif: true, jam: 8, menit: 0);
    await scheduler.jadwalkanPengingat(kewajiban: k, pengaturan: pengaturan);
    expect(scheduler.scheduled, k);
    expect(scheduler.settings, pengaturan);

    await scheduler.batalkanPengingat('k1');
    expect(scheduler.cancelled, 'k1');
  });
}

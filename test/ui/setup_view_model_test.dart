import 'package:flutter_test/flutter_test.dart';

import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/features/setup/setup_view_model.dart';

import '../helpers/fakes.dart';

void main() {
  SetupViewModel viewModel({DateTime? sekarang}) => SetupViewModel(
    service: KasSewaService(
      repository: InMemoryKasSewaRepository(),
      clock: FakeClock(sekarang ?? DateTime(2026, 1, 15)),
    ),
    clock: FakeClock(sekarang ?? DateTime(2026, 1, 15)),
  );

  test('menolak tanggal mulai di masa depan', () {
    final vm = viewModel();
    vm.setTanggalMulai(DateTime(2026, 1, 16));

    expect(vm.lanjut(), isFalse);
    expect(vm.errorTanggal, 'Tanggal mulai tidak boleh di masa depan.');
    expect(vm.langkah, 0);
  });

  test('catch-up menghitung Periode yang terbentuk sampai hari ini', () {
    final vm = viewModel();

    vm.setTanggalMulai(DateTime(2026, 1, 1));
    expect(vm.jumlahPeriodeCatchUp, 3);
    expect(vm.totalCatchUp, 1800000);

    vm.setTanggalMulai(DateTime(2026, 1, 8));
    expect(vm.jumlahPeriodeCatchUp, 2);

    vm.setTanggalMulai(DateTime(2026, 1, 15));
    expect(vm.jumlahPeriodeCatchUp, 0);
    expect(vm.totalCatchUp, 0);
  });

  test('tanggal mulai hari ini bukan catch-up', () {
    final vm = viewModel();
    vm.setTanggalMulai(DateTime(2026, 1, 15));
    expect(vm.jumlahPeriodeCatchUp, 0);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/repositories/kassewa_repository.dart';
import 'package:kassewa/domain/services/clock.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

void main() {
  testWidgets('menampilkan setup state saat belum ada Perjanjian Sewa', (
    WidgetTester tester,
  ) async {
    final service = KasSewaService(
      repository: _InMemoryRepo(),
      clock: _FakeClock(DateTime(2026, 1, 15)),
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada Perjanjian Sewa'), findsOneWidget);
    expect(find.text('Buat Perjanjian Sewa'), findsOneWidget);
  });

  testWidgets('menampilkan kewajiban periode berjalan dan tunggakan', (
    WidgetTester tester,
  ) async {
    final repo = _InMemoryRepo();
    final service = KasSewaService(
      repository: repo,
      clock: _FakeClock(DateTime(2026, 1, 15)),
    );
    await service.buatPerjanjianSewa(
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
    );

    await tester.pumpWidget(KasSewaApp(service: service));
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode berjalan'), findsOneWidget);
    expect(find.textContaining('21 Jan 2026'), findsWidgets);
    expect(find.textContaining('Rp 600.000'), findsWidgets);
    expect(find.textContaining('Belum Bayar'), findsOneWidget);
    expect(find.textContaining('Rp 1.200.000'), findsOneWidget);
  });
}

class _FakeClock implements Clock {
  _FakeClock(this._now);
  final DateTime _now;
  @override
  DateTime today() => DateTime(_now.year, _now.month, _now.day);
}

class _InMemoryRepo implements KasSewaRepository {
  PerjanjianSewa? _aktif;
  final List<Kewajiban> _kewajiban = [];

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() async => _aktif;

  @override
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian) async {
    _aktif = perjanjian;
  }

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(
    String perjanjianId,
  ) async {
    return _kewajiban.where((k) => k.perjanjianId == perjanjianId).toList();
  }

  @override
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban) async {
    for (final k in kewajiban) {
      _kewajiban.removeWhere((e) => e.id == k.id);
      _kewajiban.add(k);
    }
  }
}

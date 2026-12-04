import 'dart:convert';
import 'dart:io';

import '../../domain/models/kewajiban.dart';
import '../../domain/models/perjanjian_sewa.dart';
import '../../domain/repositories/kassewa_repository.dart';

class FileKasSewaRepository implements KasSewaRepository {
  FileKasSewaRepository({required String filePath}) : _file = File(filePath);

  final File _file;

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() async {
    final data = await _read();
    final raw = data['perjanjianAktif'];
    if (raw is! Map<String, dynamic>) return null;
    final perjanjian = _perjanjianFromJson(raw);
    return perjanjian.aktif ? perjanjian : null;
  }

  @override
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian) async {
    final data = await _read();
    data['perjanjianAktif'] = _perjanjianToJson(perjanjian);
    await _write(data);
  }

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(
    String perjanjianId,
  ) async {
    final data = await _read();
    final list = data['kewajiban'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(_kewajibanFromJson)
        .where((k) => k.perjanjianId == perjanjianId)
        .toList();
  }

  @override
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban) async {
    final data = await _read();
    final list = (data['kewajiban'] is List)
        ? (data['kewajiban'] as List).whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];

    for (final k in kewajiban) {
      final json = _kewajibanToJson(k);
      final index = list.indexWhere((e) => e['id'] == k.id);
      if (index >= 0) {
        list[index] = json;
      } else {
        list.add(json);
      }
    }

    data['kewajiban'] = list;
    await _write(data);
  }

  Future<Map<String, dynamic>> _read() async {
    if (!await _file.exists()) return <String, dynamic>{};
    final content = await _file.readAsString();
    if (content.trim().isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) return <String, dynamic>{};
    return decoded;
  }

  Future<void> _write(Map<String, dynamic> data) async {
    await _file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await _file.writeAsString(encoder.convert(data));
  }

  Map<String, dynamic> _perjanjianToJson(PerjanjianSewa p) => {
    'id': p.id,
    'tanggalMulai': _dateToString(p.tanggalMulai),
    'tarifPerPeriode': p.tarifPerPeriode,
    'namaPemberiSewa': p.namaPemberiSewa,
    'identitasMobil': p.identitasMobil,
    'catatan': p.catatan,
    'aktif': p.aktif,
    'tanggalBerakhir': p.tanggalBerakhir == null
        ? null
        : _dateToString(p.tanggalBerakhir!),
  };

  PerjanjianSewa _perjanjianFromJson(Map<String, dynamic> json) {
    return PerjanjianSewa(
      id: json['id'] as String,
      tanggalMulai: _dateFromString(json['tanggalMulai'] as String),
      tarifPerPeriode: (json['tarifPerPeriode'] as num).toInt(),
      namaPemberiSewa: json['namaPemberiSewa'] as String?,
      identitasMobil: json['identitasMobil'] as String?,
      catatan: json['catatan'] as String?,
      aktif: json['aktif'] as bool? ?? true,
      tanggalBerakhir: json['tanggalBerakhir'] == null
          ? null
          : _dateFromString(json['tanggalBerakhir'] as String),
    );
  }

  Map<String, dynamic> _kewajibanToJson(Kewajiban k) => {
    'id': k.id,
    'perjanjianId': k.perjanjianId,
    'nomorPeriode': k.nomorPeriode,
    'periodeMulai': _dateToString(k.periodeMulai),
    'periodeSelesai': _dateToString(k.periodeSelesai),
    'jatuhTempo': _dateToString(k.jatuhTempo),
    'nominalPokok': k.nominalPokok,
    'totalPenyesuaian': k.totalPenyesuaian,
    'totalJatuhTempo': k.totalJatuhTempo,
    'totalDialokasikan': k.totalDialokasikan,
    'sisa': k.sisa,
    'status': k.status.name,
  };

  Kewajiban _kewajibanFromJson(Map<String, dynamic> json) {
    return Kewajiban(
      id: json['id'] as String,
      perjanjianId: json['perjanjianId'] as String,
      nomorPeriode: (json['nomorPeriode'] as num).toInt(),
      periodeMulai: _dateFromString(json['periodeMulai'] as String),
      periodeSelesai: _dateFromString(json['periodeSelesai'] as String),
      jatuhTempo: _dateFromString(json['jatuhTempo'] as String),
      nominalPokok: (json['nominalPokok'] as num).toInt(),
      totalPenyesuaian: (json['totalPenyesuaian'] as num).toInt(),
      totalJatuhTempo: (json['totalJatuhTempo'] as num).toInt(),
      totalDialokasikan: (json['totalDialokasikan'] as num).toInt(),
      sisa: (json['sisa'] as num).toInt(),
      status: StatusKewajiban.values.byName(json['status'] as String),
    );
  }

  static String _dateToString(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static DateTime _dateFromString(String s) {
    final parts = s.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }
}

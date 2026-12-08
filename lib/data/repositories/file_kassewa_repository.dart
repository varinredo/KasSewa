import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../domain/models/backup_data.dart';
import '../../domain/models/catatan_servis.dart';
import '../../domain/models/kewajiban.dart';
import '../../domain/models/pembayaran.dart';
import '../../domain/models/penyesuaian.dart';
import '../../domain/models/pengaturan_pengingat.dart';
import '../../domain/models/perjanjian_sewa.dart';
import '../../domain/repositories/kassewa_repository.dart';

class FileKasSewaRepository extends KasSewaRepository {
  FileKasSewaRepository({required String filePath}) : _file = File(filePath);

  final File _file;
  Future<void> _queue = Future.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _queue;
    final completer = Completer<T>();
    _queue = previous
        .then((_) => action())
        .then(
          (result) => completer.complete(result),
          onError: (Object e, StackTrace st) => completer.completeError(e, st),
        );
    _queue = _queue.catchError((_) {});
    return completer.future;
  }

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() async {
    final data = await _read();
    final raw = data['perjanjianAktif'];
    if (raw is! Map<String, dynamic>) return null;
    return _perjanjianFromJson(raw);
  }

  @override
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian) async {
    await _synchronized(() async {
      final data = await _read();
      data['perjanjianAktif'] = _perjanjianToJson(perjanjian);
      await _write(data);
    });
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
    await _synchronized(() async {
      final data = await _read();
      final list = (data['kewajiban'] is List)
          ? (data['kewajiban'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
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
    });
  }

  @override
  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(
    String perjanjianId,
  ) async {
    final data = await _read();
    final list = data['pembayaran'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(_pembayaranFromJson)
        .where((p) => p.perjanjianId == perjanjianId)
        .toList();
  }

  @override
  Future<void> simpanPembayaran(Pembayaran pembayaran) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['pembayaran'] is List)
          ? (data['pembayaran'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];

      final json = _pembayaranToJson(pembayaran);
      final index = list.indexWhere((e) => e['id'] == pembayaran.id);
      if (index >= 0) {
        list[index] = json;
      } else {
        list.add(json);
      }

      data['pembayaran'] = list;
      await _write(data);
    });
  }

  @override
  Future<void> hapusPembayaran(String pembayaranId) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['pembayaran'] is List)
          ? (data['pembayaran'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];
      list.removeWhere((e) => e['id'] == pembayaranId);
      data['pembayaran'] = list;
      await _write(data);
    });
  }

  @override
  Future<List<Penyesuaian>> ambilPenyesuaianUntukKewajiban(
    String kewajibanId,
  ) async {
    final data = await _read();
    final list = data['penyesuaian'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(_penyesuaianFromJson)
        .where((p) => p.kewajibanId == kewajibanId)
        .toList();
  }

  @override
  Future<List<Penyesuaian>> ambilPenyesuaianUntukPerjanjian(
    String perjanjianId,
  ) async {
    final data = await _read();
    final list = data['penyesuaian'];
    if (list is! List) return [];
    final kewajibanIds = <String>{};
    final kList = data['kewajiban'];
    if (kList is List) {
      for (final e in kList.whereType<Map<String, dynamic>>()) {
        if (e['perjanjianId'] == perjanjianId) {
          final id = e['id'];
          if (id is String) kewajibanIds.add(id);
        }
      }
    }
    return list
        .whereType<Map<String, dynamic>>()
        .map(_penyesuaianFromJson)
        .where((p) => kewajibanIds.contains(p.kewajibanId))
        .toList();
  }

  @override
  Future<void> simpanPenyesuaian(Penyesuaian penyesuaian) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['penyesuaian'] is List)
          ? (data['penyesuaian'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];

      final json = _penyesuaianToJson(penyesuaian);
      final index = list.indexWhere((e) => e['id'] == penyesuaian.id);
      if (index >= 0) {
        list[index] = json;
      } else {
        list.add(json);
      }

      data['penyesuaian'] = list;
      await _write(data);
    });
  }

  @override
  Future<void> hapusPenyesuaian(String penyesuaianId) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['penyesuaian'] is List)
          ? (data['penyesuaian'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];
      list.removeWhere((e) => e['id'] == penyesuaianId);
      data['penyesuaian'] = list;
      await _write(data);
    });
  }

  @override
  Future<List<CatatanServis>> ambilCatatanServis() async {
    final data = await _read();
    final list = data['catatanServis'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(_catatanServisFromJson)
        .toList();
  }

  @override
  Future<void> simpanCatatanServis(CatatanServis catatanServis) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['catatanServis'] is List)
          ? (data['catatanServis'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];

      final json = _catatanServisToJson(catatanServis);
      final index = list.indexWhere((e) => e['id'] == catatanServis.id);
      if (index >= 0) {
        list[index] = json;
      } else {
        list.add(json);
      }

      data['catatanServis'] = list;
      await _write(data);
    });
  }

  @override
  Future<void> hapusCatatanServis(String catatanServisId) async {
    await _synchronized(() async {
      final data = await _read();
      final list = (data['catatanServis'] is List)
          ? (data['catatanServis'] as List)
                .whereType<Map<String, dynamic>>()
                .toList()
          : <Map<String, dynamic>>[];
      list.removeWhere((e) => e['id'] == catatanServisId);
      data['catatanServis'] = list;
      await _write(data);
    });
  }

  @override
  Future<PengaturanPengingat?> ambilPengaturanPengingat() async {
    final data = await _read();
    final raw = data['pengaturanPengingat'];
    if (raw is! Map<String, dynamic>) return null;
    return _pengaturanPengingatFromJson(raw);
  }

  @override
  Future<void> simpanPengaturanPengingat(PengaturanPengingat pengaturan) async {
    await _synchronized(() async {
      final data = await _read();
      data['pengaturanPengingat'] = _pengaturanPengingatToJson(pengaturan);
      await _write(data);
    });
  }

  @override
  Future<BackupData> ambilBackup() async {
    final data = await _read();
    return BackupData(raw: data);
  }

  @override
  Future<void> gantiSemuaData(BackupData backup) async {
    await _synchronized(() async {
      final current = await _read();
      final hasCurrent = await _file.exists();
      if (hasCurrent) {
        final safety = File('${_file.parent.path}/.sebelum-impor.json');
        const encoder = JsonEncoder.withIndent('  ');
        await safety.writeAsString(encoder.convert(current), flush: true);
      }
      final map = Map<String, dynamic>.from(backup);
      await _write(map);
    });
  }

  File get _bakFile => File('${_file.path}.bak');

  Future<Map<String, dynamic>> _read() async {
    if (!await _file.exists()) {
      final bak = _bakFile;
      if (await bak.exists()) {
        try {
          final content = await bak.readAsString();
          final decoded = jsonDecode(content);
          if (decoded is Map<String, dynamic>) {
            await _file.writeAsString(content, flush: true);
            return decoded;
          }
        } catch (_) {}
        throw const FormatException('File data tidak dapat dibaca.');
      }
      return <String, dynamic>{};
    }

    try {
      final content = await _file.readAsString();
      if (content.trim().isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('File data tidak dapat dibaca.');
    } catch (_) {
      final bak = _bakFile;
      if (await bak.exists()) {
        try {
          final content = await bak.readAsString();
          final decoded = jsonDecode(content);
          if (decoded is Map<String, dynamic>) {
            await _file.writeAsString(content, flush: true);
            return decoded;
          }
        } catch (_) {}
      }
      throw const FormatException('File data tidak dapat dibaca.');
    }
  }

  Future<void> _write(Map<String, dynamic> data) async {
    await _file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    final content = encoder.convert(data);
    final tmp = File('${_file.path}.tmp');
    try {
      await tmp.writeAsString(content, flush: true);
      if (await _file.exists()) {
        await _file.copy('${_file.path}.bak');
      }
      await tmp.rename(_file.path);
    } catch (_) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      rethrow;
    }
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
    'perubahanTarif': p.perubahanTarif
        .map(
          (r) => <String, dynamic>{
            'tanggalBerlaku': _dateToString(r.tanggalBerlaku),
            'tarifPerPeriode': r.tarifPerPeriode,
          },
        )
        .toList(),
  };

  PerjanjianSewa _perjanjianFromJson(Map<String, dynamic> json) {
    final perubahanRaw = json['perubahanTarif'];
    final perubahan = (perubahanRaw is List)
        ? perubahanRaw
              .whereType<Map<String, dynamic>>()
              .map(
                (e) => PerubahanTarif(
                  tanggalBerlaku: _dateFromString(
                    e['tanggalBerlaku'] as String,
                  ),
                  tarifPerPeriode: (e['tarifPerPeriode'] as num).toInt(),
                ),
              )
              .toList()
        : <PerubahanTarif>[];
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
      perubahanTarif: perubahan,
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

  Map<String, dynamic> _pembayaranToJson(Pembayaran p) => {
    'id': p.id,
    'perjanjianId': p.perjanjianId,
    'tanggalBayar': _dateToString(p.tanggalBayar),
    'nominal': p.nominal,
    'catatan': p.catatan,
    'buktiFoto': p.buktiFoto,
    'alokasi': p.alokasi.map(_alokasiToJson).toList(),
  };

  Pembayaran _pembayaranFromJson(Map<String, dynamic> json) {
    final alokasiRaw = json['alokasi'];
    final alokasi = (alokasiRaw is List)
        ? alokasiRaw
              .whereType<Map<String, dynamic>>()
              .map(_alokasiFromJson)
              .toList()
        : <Alokasi>[];
    return Pembayaran(
      id: json['id'] as String,
      perjanjianId: json['perjanjianId'] as String,
      tanggalBayar: _dateFromString(json['tanggalBayar'] as String),
      nominal: (json['nominal'] as num).toInt(),
      catatan: json['catatan'] as String?,
      buktiFoto: (json['buktiFoto'] is List)
          ? (json['buktiFoto'] as List).whereType<String>().toList()
          : const <String>[],
      alokasi: alokasi,
    );
  }

  Map<String, dynamic> _alokasiToJson(Alokasi a) => {
    'id': a.id,
    'pembayaranId': a.pembayaranId,
    'kewajibanId': a.kewajibanId,
    'nominal': a.nominal,
  };

  Alokasi _alokasiFromJson(Map<String, dynamic> json) {
    return Alokasi(
      id: json['id'] as String,
      pembayaranId: json['pembayaranId'] as String,
      kewajibanId: json['kewajibanId'] as String,
      nominal: (json['nominal'] as num).toInt(),
    );
  }

  Map<String, dynamic> _penyesuaianToJson(Penyesuaian p) => {
    'id': p.id,
    'kewajibanId': p.kewajibanId,
    'perjanjianId': p.perjanjianId,
    'servisId': p.servisId,
    'tipe': p.tipe.name,
    'nominal': p.nominal,
    'alasan': p.alasan,
    'tanggalPenyesuaian': _dateToString(p.tanggalPenyesuaian),
    'catatan': p.catatan,
    'buktiFoto': p.buktiFoto,
  };

  Penyesuaian _penyesuaianFromJson(Map<String, dynamic> json) {
    return Penyesuaian(
      id: json['id'] as String,
      kewajibanId: json['kewajibanId'] as String,
      perjanjianId: json['perjanjianId'] as String?,
      servisId: json['servisId'] as String?,
      tipe: TipePenyesuaian.values.byName(json['tipe'] as String),
      nominal: (json['nominal'] as num).toInt(),
      alasan: (json['alasan'] as String?) ?? '',
      tanggalPenyesuaian: _dateFromString(json['tanggalPenyesuaian'] as String),
      catatan: json['catatan'] as String?,
      buktiFoto: (json['buktiFoto'] is List)
          ? (json['buktiFoto'] as List).whereType<String>().toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> _catatanServisToJson(CatatanServis c) => {
    'id': c.id,
    'tanggalServis': _dateToString(c.tanggalServis),
    'jenis': c.jenis,
    'biaya': c.biaya,
    'keterangan': c.keterangan,
    'buktiFoto': c.buktiFoto,
  };

  CatatanServis _catatanServisFromJson(Map<String, dynamic> json) {
    return CatatanServis(
      id: json['id'] as String,
      tanggalServis: _dateFromString(json['tanggalServis'] as String),
      jenis: (json['jenis'] as String?) ?? '',
      biaya: (json['biaya'] as num).toInt(),
      keterangan: json['keterangan'] as String?,
      buktiFoto: (json['buktiFoto'] is List)
          ? (json['buktiFoto'] as List).whereType<String>().toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> _pengaturanPengingatToJson(PengaturanPengingat p) => {
    'aktif': p.aktif,
    'jam': p.jam,
    'menit': p.menit,
  };

  PengaturanPengingat _pengaturanPengingatFromJson(Map<String, dynamic> json) {
    return PengaturanPengingat(
      aktif: json['aktif'] as bool? ?? true,
      jam: (json['jam'] as num?)?.toInt() ?? PengaturanPengingat.jamDefault,
      menit:
          (json['menit'] as num?)?.toInt() ?? PengaturanPengingat.menitDefault,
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

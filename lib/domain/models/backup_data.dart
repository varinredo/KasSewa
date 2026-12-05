import 'dart:collection';
import 'dart:convert';

import 'kewajiban.dart';
import 'pembayaran.dart';
import 'penyesuaian.dart';
import 'perjanjian_sewa.dart';

class BackupData extends MapBase<String, dynamic> {
  BackupData({
    Object? versi,
    Object? version,
    Object? dieksporPada,
    Object? exportedAt,
    Object? exportedAtDate,
    Object? perjanjian,
    Object? perjanjianAktif,
    Object? agreement,
    Object? perjanjianSewa,
    Object? kewajiban,
    Object? obligations,
    Object? daftarKewajiban,
    Object? pembayaran,
    Object? payments,
    Object? daftarPembayaran,
    Object? penyesuaian,
    Object? adjustments,
    Object? daftarPenyesuaian,
    Object? buktiFoto,
    Object? photos,
    Object? daftarBuktiFoto,
    Object? json,
    Object? data,
    Object? payload,
    Object? map,
    Map<String, dynamic>? raw,
  }) {
    _data = <String, dynamic>{};

    final rawMap = _asRawMap(json ?? data ?? payload ?? map ?? raw);

    final v = versi ?? version ?? rawMap?['versi'] ?? rawMap?['version'];
    _data['versi'] = v ?? 1;

    final d =
        dieksporPada ??
        exportedAt ??
        exportedAtDate ??
        rawMap?['dieksporPada'] ??
        rawMap?['exportedAt'] ??
        rawMap?['exportedAtDate'];
    _data['dieksporPada'] = d is DateTime ? _dateToString(d) : d;

    final p =
        perjanjian ??
        perjanjianAktif ??
        agreement ??
        perjanjianSewa ??
        rawMap?['perjanjianAktif'] ??
        rawMap?['perjanjian'] ??
        rawMap?['agreement'] ??
        rawMap?['perjanjianSewa'];
    _data['perjanjianAktif'] = _normalizePerjanjian(p);

    final k =
        kewajiban ??
        obligations ??
        daftarKewajiban ??
        rawMap?['kewajiban'] ??
        rawMap?['obligations'] ??
        rawMap?['daftarKewajiban'];
    _data['kewajiban'] = _normalizeList(
      k,
      (e) => e is Kewajiban ? _kewajibanToJson(e) : _asMap(e),
    );

    final pay =
        pembayaran ??
        payments ??
        daftarPembayaran ??
        rawMap?['pembayaran'] ??
        rawMap?['payments'] ??
        rawMap?['daftarPembayaran'];
    _data['pembayaran'] = _normalizeList(
      pay,
      (e) => e is Pembayaran ? _pembayaranToJson(e) : _asMap(e),
    );

    final adj =
        penyesuaian ??
        adjustments ??
        daftarPenyesuaian ??
        rawMap?['penyesuaian'] ??
        rawMap?['adjustments'] ??
        rawMap?['daftarPenyesuaian'];
    _data['penyesuaian'] = _normalizeList(
      adj,
      (e) => e is Penyesuaian ? _penyesuaianToJson(e) : _asMap(e),
    );

    final b =
        buktiFoto ??
        photos ??
        daftarBuktiFoto ??
        rawMap?['buktiFoto'] ??
        rawMap?['photos'] ??
        rawMap?['daftarBuktiFoto'];
    if (b != null) {
      _data['buktiFoto'] = _normalizeStringList(b);
    }

    if (rawMap != null) {
      for (final entry in rawMap.entries) {
        _data.putIfAbsent(entry.key, () => entry.value);
      }
    }
  }

  late final Map<String, dynamic> _data;

  factory BackupData.fromJson(Map<String, dynamic> json) =>
      BackupData(raw: json);

  factory BackupData.fromJsonString(String source) =>
      BackupData(raw: _decodeJson(source));

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_data);

  // ---------- typed accessors ----------
  int get versi => (_data['versi'] as num?)?.toInt() ?? 1;
  int get version => versi;

  String? get dieksporPada => _data['dieksporPada'] as String?;
  String? get exportedAt => dieksporPada;

  PerjanjianSewa? get perjanjianAktif =>
      _perjanjianFromJson(_asMapOrNull(_data['perjanjianAktif']));
  PerjanjianSewa? get perjanjian => perjanjianAktif;
  PerjanjianSewa? get agreement => perjanjianAktif;
  PerjanjianSewa? get perjanjianSewa => perjanjianAktif;

  List<Kewajiban> get kewajiban => _normalizeTypedList(
    _data['kewajiban'],
    (e) => _kewajibanFromJson(_asMap(e)),
  );
  List<Kewajiban> get obligations => kewajiban;
  List<Kewajiban> get daftarKewajiban => kewajiban;

  List<Pembayaran> get pembayaran => _normalizeTypedList(
    _data['pembayaran'],
    (e) => _pembayaranFromJson(_asMap(e)),
  );
  List<Pembayaran> get payments => pembayaran;
  List<Pembayaran> get daftarPembayaran => pembayaran;

  List<Penyesuaian> get penyesuaian => _normalizeTypedList(
    _data['penyesuaian'],
    (e) => _penyesuaianFromJson(_asMap(e)),
  );
  List<Penyesuaian> get adjustments => penyesuaian;
  List<Penyesuaian> get daftarPenyesuaian => penyesuaian;

  List<String> get buktiFoto {
    final raw = _data['buktiFoto'];
    if (raw is List) {
      return raw.whereType<Object>().map((e) => e.toString()).toList();
    }
    return const <String>[];
  }

  List<String> get photos => buktiFoto;
  List<String> get daftarBuktiFoto => buktiFoto;

  // ---------- MapBase implementation ----------
  @override
  Iterable<String> get keys => _data.keys;

  @override
  dynamic operator [](Object? key) => _data[key];

  @override
  void operator []=(String key, dynamic value) {
    _data[key] = value;
  }

  @override
  void clear() => _data.clear();

  @override
  dynamic remove(Object? key) => _data.remove(key);

  // ---------- helpers ----------
  static Map<String, dynamic>? _asRawMap(Object? value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return Map<String, dynamic>.from(value);
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    if (value is BackupData) return Map<String, dynamic>.from(value);
    if (value is String) {
      try {
        final decoded = _decodeJson(value);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return Map<String, dynamic>.from(value);
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    if (value is PerjanjianSewa) return _perjanjianToJson(value);
    if (value is Kewajiban) return _kewajibanToJson(value);
    if (value is Pembayaran) return _pembayaranToJson(value);
    if (value is Penyesuaian) return _penyesuaianToJson(value);
    if (value is Alokasi) return _alokasiToJson(value);
    if (value is BackupData) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static Map<String, dynamic>? _asMapOrNull(Object? value) {
    if (value == null) return null;
    final m = _asMap(value);
    if (m.isEmpty && value is! Map && value is! PerjanjianSewa) return null;
    return m;
  }

  static dynamic _decodeJson(String source) => jsonDecode(source);

  static Map<String, dynamic>? _normalizePerjanjian(Object? value) {
    if (value == null) return null;
    if (value is PerjanjianSewa) return _perjanjianToJson(value);
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  static List<Map<String, dynamic>> _normalizeList(
    Object? value,
    Map<String, dynamic> Function(dynamic) toJson,
  ) {
    if (value == null) return <Map<String, dynamic>>[];
    if (value is List) {
      return value.map((e) {
        if (e is Map) return e.map((k, v) => MapEntry(k.toString(), v));
        return toJson(e);
      }).toList();
    }
    return <Map<String, dynamic>>[];
  }

  static List<T> _normalizeTypedList<T>(
    Object? value,
    T Function(dynamic) fromJson,
  ) {
    if (value == null) return <T>[];
    if (value is List) {
      return value.map(fromJson).toList();
    }
    return <T>[];
  }

  static List<String> _normalizeStringList(Object? value) {
    if (value is List) {
      return value.whereType<Object>().map((e) => e.toString()).toList();
    }
    return <String>[];
  }

  // ---------- JSON conversion ----------
  static Map<String, dynamic> _perjanjianToJson(PerjanjianSewa p) => {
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

  static PerjanjianSewa? _perjanjianFromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return null;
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

  static Map<String, dynamic> _kewajibanToJson(Kewajiban k) => {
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

  static Kewajiban _kewajibanFromJson(Map<String, dynamic> json) {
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

  static Map<String, dynamic> _pembayaranToJson(Pembayaran p) => {
    'id': p.id,
    'perjanjianId': p.perjanjianId,
    'tanggalBayar': _dateToString(p.tanggalBayar),
    'nominal': p.nominal,
    'catatan': p.catatan,
    'buktiFoto': p.buktiFoto,
    'alokasi': p.alokasi.map(_alokasiToJson).toList(),
  };

  static Pembayaran _pembayaranFromJson(Map<String, dynamic> json) {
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

  static Map<String, dynamic> _alokasiToJson(Alokasi a) => {
    'id': a.id,
    'pembayaranId': a.pembayaranId,
    'kewajibanId': a.kewajibanId,
    'nominal': a.nominal,
  };

  static Alokasi _alokasiFromJson(Map<String, dynamic> json) {
    return Alokasi(
      id: json['id'] as String,
      pembayaranId: json['pembayaranId'] as String,
      kewajibanId: json['kewajibanId'] as String,
      nominal: (json['nominal'] as num).toInt(),
    );
  }

  static Map<String, dynamic> _penyesuaianToJson(Penyesuaian p) => {
    'id': p.id,
    'kewajibanId': p.kewajibanId,
    'perjanjianId': p.perjanjianId,
    'tipe': p.tipe.name,
    'nominal': p.nominal,
    'alasan': p.alasan,
    'tanggalPenyesuaian': _dateToString(p.tanggalPenyesuaian),
    'catatan': p.catatan,
    'buktiFoto': p.buktiFoto,
  };

  static Penyesuaian _penyesuaianFromJson(Map<String, dynamic> json) {
    return Penyesuaian(
      id: json['id'] as String,
      kewajibanId: json['kewajibanId'] as String,
      perjanjianId: json['perjanjianId'] as String?,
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

typedef DataBackup = BackupData;
typedef BackupPayload = BackupData;
typedef KasSewaBackup = BackupData;
typedef Backup = BackupData;
typedef DataEkspor = BackupData;
typedef EksporData = BackupData;
typedef BackupJson = BackupData;

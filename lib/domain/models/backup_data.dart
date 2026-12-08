import 'dart:collection';
import 'dart:convert';

import 'catatan_servis.dart';
import 'kewajiban.dart';
import 'pembayaran.dart';
import 'pengaturan_pengingat.dart';
import 'penyesuaian.dart';
import 'perjanjian_sewa.dart';

class BackupData extends MapBase<String, dynamic> {
  /// Versi skema payload yang didukung aplikasi ini.
  static const int versiTerbaru = 1;

  BackupData({
    Object? versi,
    Object? dieksporPada,
    Object? perjanjianAktif,
    Object? kewajiban,
    Object? pembayaran,
    Object? penyesuaian,
    Object? catatanServis,
    Object? buktiFoto,
    Object? pengaturanPengingat,
    Map<String, dynamic>? raw,
  }) {
    _data = <String, dynamic>{};

    final rawMap = _asRawMap(raw);

    final v = versi ?? rawMap?['versi'];
    _data['versi'] = v ?? 1;

    final d = dieksporPada ?? rawMap?['dieksporPada'];
    _data['dieksporPada'] = d is DateTime ? _dateToString(d) : d;

    final p = perjanjianAktif ?? rawMap?['perjanjianAktif'];
    _data['perjanjianAktif'] = _normalizePerjanjian(p);

    final k = kewajiban ?? rawMap?['kewajiban'];
    _data['kewajiban'] = _normalizeList(
      k,
      (e) => e is Kewajiban ? _kewajibanToJson(e) : _asMap(e),
    );

    final pay = pembayaran ?? rawMap?['pembayaran'];
    _data['pembayaran'] = _normalizeList(
      pay,
      (e) => e is Pembayaran ? _pembayaranToJson(e) : _asMap(e),
    );

    final adj = penyesuaian ?? rawMap?['penyesuaian'];
    _data['penyesuaian'] = _normalizeList(
      adj,
      (e) => e is Penyesuaian ? _penyesuaianToJson(e) : _asMap(e),
    );

    final cs = catatanServis ?? rawMap?['catatanServis'];
    _data['catatanServis'] = _normalizeList(
      cs,
      (e) => e is CatatanServis ? _catatanServisToJson(e) : _asMap(e),
    );

    final b = buktiFoto ?? rawMap?['buktiFoto'];
    if (b != null) {
      _data['buktiFoto'] = _normalizeStringList(b);
    }

    final pp = pengaturanPengingat ?? rawMap?['pengaturanPengingat'];
    if (pp != null) {
      if (pp is PengaturanPengingat) {
        _data['pengaturanPengingat'] = _pengaturanPengingatToJson(pp);
      } else if (pp is Map) {
        _data['pengaturanPengingat'] = Map<String, dynamic>.from(pp);
      }
    }

    if (rawMap != null) {
      for (final entry in rawMap.entries) {
        _data.putIfAbsent(entry.key, () => entry.value);
      }
    }
  }

  late final Map<String, dynamic> _data;

  factory BackupData.fromJson(Map<String, dynamic> json) {
    final versi = json['versi'];
    if (versi != null && versi is! num) {
      throw const FormatException('Versi backup tidak dikenal.');
    }
    return BackupData(raw: json);
  }

  factory BackupData.fromJsonString(String source) {
    final decoded = _decodeJson(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('File backup tidak valid.');
    }
    return BackupData.fromJson(decoded);
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_data);

  // ---------- versi ----------
  bool get versiLebihBaru => versi > versiTerbaru;

  /// Menaikkan payload versi lama ke [versiTerbaru] lewat migrasi bertahap.
  ///
  /// Melempar [ArgumentError] bila versi lebih baru dari yang didukung.
  BackupData migrasikan() {
    if (versiLebihBaru) {
      throw ArgumentError('Backup versi $versi lebih baru dari aplikasi.');
    }
    var data = toJson();
    var saatIni = versi;
    while (saatIni < versiTerbaru) {
      data = _migrasiDari(data, saatIni);
      saatIni += 1;
      data['versi'] = saatIni;
    }
    return BackupData(raw: data);
  }

  /// Migrasi satu langkah dari [dariVersi] ke versi berikutnya.
  static Map<String, dynamic> _migrasiDari(
    Map<String, dynamic> data,
    int dariVersi,
  ) {
    if (dariVersi < 1) {
      // Versi 0: payload lama tanpa penanda koleksi opsional.
      return <String, dynamic>{
        ...data,
        'catatanServis': data['catatanServis'] ?? <Object?>[],
        'buktiFoto': data['buktiFoto'] ?? <Object?>[],
      };
    }
    return data;
  }

  // ---------- typed accessors ----------
  int get versi => (_data['versi'] as num?)?.toInt() ?? 1;

  String? get dieksporPada => _data['dieksporPada'] as String?;

  PerjanjianSewa? get perjanjianAktif =>
      _perjanjianFromJson(_asMapOrNull(_data['perjanjianAktif']));

  List<Kewajiban> get kewajiban => _normalizeTypedList(
    _data['kewajiban'],
    (e) => _kewajibanFromJson(_asMap(e)),
  );

  List<Pembayaran> get pembayaran => _normalizeTypedList(
    _data['pembayaran'],
    (e) => _pembayaranFromJson(_asMap(e)),
  );

  List<Penyesuaian> get penyesuaian => _normalizeTypedList(
    _data['penyesuaian'],
    (e) => _penyesuaianFromJson(_asMap(e)),
  );

  List<CatatanServis> get catatanServis => _normalizeTypedList(
    _data['catatanServis'],
    (e) => _catatanServisFromJson(_asMap(e)),
  );

  List<String> get buktiFoto {
    final result = <String>[];
    void add(String photo) {
      if (photo.isNotEmpty && !result.contains(photo)) result.add(photo);
    }

    void addAll(Object? rawValue) {
      if (rawValue is! List) return;
      for (final entry in rawValue) {
        if (entry is String) add(entry);
      }
    }

    final raw = _data['buktiFoto'];
    if (raw is List) {
      for (final entry in raw.whereType<Object>()) {
        add(entry.toString());
      }
    }
    for (final key in const ['pembayaran', 'penyesuaian', 'catatanServis']) {
      final list = _data[key];
      if (list is! List) continue;
      for (final entry in list) {
        if (entry is Map) addAll(entry['buktiFoto']);
      }
    }
    return result;
  }

  PengaturanPengingat? get pengaturanPengingat {
    final raw = _data['pengaturanPengingat'];
    if (raw == null) return null;
    if (raw is PengaturanPengingat) return raw;
    return _pengaturanPengingatFromJson(_asMap(raw));
  }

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
  static Map<String, dynamic>? _asRawMap(Map<String, dynamic>? value) {
    if (value == null) return null;
    return Map<String, dynamic>.from(value);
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
    if (value is CatatanServis) return _catatanServisToJson(value);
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

  static dynamic _decodeJson(String source) => jsonDecode(source);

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
    'servisId': p.servisId,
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

  static Map<String, dynamic> _catatanServisToJson(CatatanServis c) => {
    'id': c.id,
    'tanggalServis': _dateToString(c.tanggalServis),
    'jenis': c.jenis,
    'biaya': c.biaya,
    'keterangan': c.keterangan,
    'buktiFoto': c.buktiFoto,
  };

  static CatatanServis _catatanServisFromJson(Map<String, dynamic> json) {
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

  static String _dateToString(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static DateTime _dateFromString(String s) {
    final parts = s.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  static Map<String, dynamic>? _normalizePerjanjian(Object? value) {
    if (value == null) return null;
    if (value is PerjanjianSewa) return _perjanjianToJson(value);
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  static Map<String, dynamic> _pengaturanPengingatToJson(
    PengaturanPengingat p,
  ) => <String, dynamic>{'aktif': p.aktif, 'jam': p.jam, 'menit': p.menit};

  static PengaturanPengingat _pengaturanPengingatFromJson(
    Map<String, dynamic> json,
  ) => PengaturanPengingat(
    aktif: json['aktif'] as bool? ?? true,
    jam: (json['jam'] as num?)?.toInt() ?? PengaturanPengingat.jamDefault,
    menit: (json['menit'] as num?)?.toInt() ?? PengaturanPengingat.menitDefault,
  );
}

# 03: Tautkan Penyesuaian ke Kewajiban dari Catatan Servis

**What to build:** Dari detail Catatan Servis, pengguna dapat menautkan biaya servis ke satu Kewajiban dengan membuat Penyesuaian. Satu Catatan Servis dapat memiliki beberapa Penyesuaian ke Kewajiban berbeda. Detail menampilkan daftar Penyesuaian tertaut dan menyediakan aksi lepas tautan yang tidak menghapus Penyesuaian. Total dan status Kewajiban dihitung ulang setelah tautan berubah.

**Blocked by:** 01 - Catatan Servis tercatat & tampil di riwayat

**Status:** wontfix
Superseded by: `.scratch/design-system-conformance` (DESIGN.md). Jangan diimplementasikan.

## Acceptance criteria

- [ ] Dari detail, pengguna memilih Kewajiban lalu membuat Penyesuaian tertaut dengan porsi nominal, tipe (default Potongan), tanggal, dan catatan.
- [ ] Satu Catatan Servis dapat menautkan beberapa Penyesuaian ke Kewajiban yang berbeda.
- [ ] Detail menampilkan daftar Penyesuaian tertaut (Kewajiban, tipe, nominal).
- [ ] Aksi lepas tautan mengosongkan `catatanServisId` tetapi Penyesuaian tetap ada dan tetap memengaruhi Kewajiban.
- [ ] Total/status Kewajiban dihitung ulang setelah tautan dibuat atau dilepas.
- [ ] `catatanServisId` ikut terserialisasi di file dan backup; backup lama tanpa field tersebut terbaca sebagai `null`.
- [ ] Tes domain dan widget untuk penautan/pelepasan lulus.

## Canonical API
- Model: `Penyesuaian.catatanServisId` (`String?`).
- Repository: `simpanPenyesuaian(Penyesuaian)` (yang sudah ada).
- Service: `tambahPenyesuaian({kewajiban/kewajibanId, tipe, nominal, alasan, tanggalPenyesuaian, catatan, buktiFoto, catatanServisId})`, `lepasTautanPenyesuaian({first/id})`.

## Out of scope
- Perhitungan sisa dan pembagian otomatis lintas periode.
- Sinkronisasi otomatis saat Catatan Servis diedit.
- Penghapusan Catatan Servis yang melepas tautan (tiket 05).

# 05: Penyesuaian Kewajiban (Potongan/Biaya Tambahan) + periode dibebaskan

**What to build:** Pengguna bisa menambah, mengedit, dan menghapus Penyesuaian pada Kewajiban. Penyesuaian memiliki tipe Potongan atau Biaya Tambahan, nominal, alasan, tanggal/catatan, dan (slot) bukti foto opsional. Total tagihan Kewajiban dihitung sebagai nominal dasar periode minus total Potongan plus total Biaya Tambahan. Kasus libur/mobil non-operasional/servis yang dipotong ke sewa dapat dicatat sebagai Penyesuaian; periode dibebaskan dapat direpresentasikan dengan total tagihan 0 dan catatan alasan.

**Blocked by:** 01 - Fondasi app + setup Perjanjian Sewa + Kewajiban periode berjalan

**Status:** done

## Acceptance criteria

- [x] Pengguna bisa membuat Penyesuaian tipe Potongan dan Biaya Tambahan pada Kewajiban dengan nominal, alasan, dan tanggal/catatan.
- [x] Total tagihan Kewajiban = nominal dasar - total Potongan + total Biaya Tambahan; nominal dasar tetap terlihat.
- [x] Status/sisa Kewajiban dihitung ulang setelah tambah/edit/hapus Penyesuaian.
- [x] Periode dibebaskan dapat dicatat (total tagihan 0) dengan catatan alasan, dan tampil jelas di UI.
- [x] Pengguna bisa mengedit/hapus Penyesuaian dan hasil perhitungan kembali benar.
- [x] Tes domain mencakup potongan, biaya tambahan, kombinasi keduanya, periode nol/dibebaskan, dan recalculation.

## Canonical API
- Model: `Penyesuaian` (`lib/domain/models/penyesuaian.dart`).
- Repository: `ambilPenyesuaianUntukKewajiban(String)`, `ambilPenyesuaianUntukPerjanjian(String)`, `simpanPenyesuaian(Penyesuaian)`, `hapusPenyesuaian(String)`.
- Service: `tambahPenyesuaian({kewajiban/kewajibanId, tipe, nominal, alasan, tanggalPenyesuaian, catatan, buktiFoto})`, `editPenyesuaian({first/id, ...})`, `hapusPenyesuaian({first/id})`, `simpanPenyesuaian(...)` (upsert), `ambilPenyesuaian({kewajibanId/perjanjianId})`.

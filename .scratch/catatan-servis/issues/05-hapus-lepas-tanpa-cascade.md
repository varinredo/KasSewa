# 05: Hapus/lepas tanpa cascade

**What to build:** Menghapus Catatan Servis tidak pernah menghapus data finansial. Semua Penyesuaian tertaut dilepas (`catatanServisId` menjadi null) setelah konfirmasi yang menyebut jumlahnya, dan tetap memengaruhi Kewajiban. Sebaliknya, menghapus Penyesuaian tidak menyentuh Catatan Servis.

**Blocked by:** 03 - Tautkan Penyesuaian ke Kewajiban dari Catatan Servis

**Status:** wontfix
Superseded by: `.scratch/design-system-conformance` (DESIGN.md). Jangan diimplementasikan.

## Acceptance criteria

- [ ] Konfirmasi hapus Catatan Servis menyebut jumlah Penyesuaian yang akan dilepas.
- [ ] Setelah hapus, semua Penyesuaian tertaut tetap ada dengan `catatanServisId = null` dan total Kewajiban tidak berubah.
- [ ] Menghapus Penyesuaian tidak mengubah atau menghapus Catatan Servis.
- [ ] Tidak ada jalur cascade delete di kedua arah.
- [ ] Tes regresi dua arah lulus.

## Canonical API
- Model: `Penyesuaian.catatanServisId` (`String?`).
- Repository: `hapusCatatanServis(String)`, `simpanPenyesuaian(Penyesuaian)`, `hapusPenyesuaian(String)` (yang sudah ada).
- Service: `hapusCatatanServis({first/id})` (melepas semua tautan sebelum menghapus), `hapusPenyesuaian({first/id})` (yang sudah ada, tidak menyentuh Catatan Servis).

## Out of scope
- Cascade delete dari Catatan Servis ke Penyesuaian.
- Penghapusan Kewajiban.

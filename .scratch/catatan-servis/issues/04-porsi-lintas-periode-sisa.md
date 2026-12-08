# 04: Porsi lintas periode: sisa, peringatan, bagikan, sesuaikan

**What to build:** Pengguna melihat berapa dari biaya servis yang sudah dibebankan dan berapa sisanya, termasuk saat biaya melebihi satu Periode Sewa. Daftar dan detail menampilkan `biaya / teralokasi / sisa`; peringatan muncul bila jumlah porsi tidak sama dengan biaya; pengguna dapat membagikan sisa ke periode berikutnya atau menyesuaikan porsi secara eksplisit. Sisa tidak pernah berpindah periode diam-diam.

**Blocked by:** 03 - Tautkan Penyesuaian ke Kewajiban dari Catatan Servis

**Status:** wontfix
Superseded by: `.scratch/design-system-conformance` (DESIGN.md). Jangan diimplementasikan.

## Acceptance criteria

- [ ] `teralokasi` = jumlah nominal Penyesuaian tertaut dan `sisa` = biaya - teralokasi ditampilkan di daftar (badge) dan detail.
- [ ] Banner peringatan tampil saat `sisa != 0` (termasuk `sisa < 0` untuk kelebihan beban).
- [ ] Porsi default saat menautkan = `min(sisa servis, sisa Kewajiban)`.
- [ ] Aksi "bagikan sisa" mendistribusikan sisa ke Kewajiban berurutan setelah konfirmasi dan tidak berjalan otomatis tanpa aksi pengguna.
- [ ] Aksi "sesuaikan porsi" mengusulkan porsi baru dan hanya menyimpan setelah konfirmasi eksplisit.
- [ ] Edit Catatan Servis tidak mengubah nominal Penyesuaian tertaut.
- [ ] Tes domain distribusi sisa dan widget test peringatan/badge lulus.

## Canonical API
- Model: `CatatanServis` (tidak ada field baru; nilai turunan dihitung di UI/service).
- Repository: `ambilKewajibanUntukPerjanjian(String)`, `ambilPenyesuaianUntukKewajiban(String)` (yang sudah ada).
- Service: `bagikanSisaServis({first/id})` (membuat Penyesuaian Potongan pada Kewajiban berurutan sampai sisa habis dan mengembalikan daftar Penyesuaian yang dibuat), `editPenyesuaian({first/id, ...})` (yang sudah ada, untuk sesuaikan porsi).

## Out of scope
- Auto-carry sisa ke periode berikutnya tanpa aksi pengguna.
- Penegakan keras `Σ porsi == biaya`.
- Pembagian ke Kewajiban di luar Perjanjian Sewa aktif.

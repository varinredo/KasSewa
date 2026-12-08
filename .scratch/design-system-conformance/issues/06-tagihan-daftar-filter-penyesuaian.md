# 06: Tagihan: daftar, filter, detail, Penyesuaian

**What to build:** Tab Tagihan yang menampilkan total sisa, filter status, kartu Periode yang bisa di-expand, dan pengelolaan Penyesuaian (tambah/edit/hapus) termasuk foto, batas potongan, dan konfirmasi bila Tagihan Lunas.

**Blocked by:** 02, 03.

**Status:** done

- [x] Header `Total sisa` dari seluruh Tagihan, tabular (`SCR-13`).
- [x] Filter `Semua`/`Belum Lunas`/`Lunas`; hasil kosong menampilkan pesan + `Reset filter` (`SCR-14`).
- [x] Kartu memuat Periode, StatusChip, rentang, JT, Nominal, Sisa, `Detail`/`Tutup`, dan `Sesuaikan` (`SCR-15`, `SCR-57`).
- [x] Expand menampilkan daftar Penyesuaian dengan tipe, alasan, nominal, catatan, edit/hapus (`SCR-16`).
- [x] Dialog menangani Potongan/Biaya tambahan, foto maks 3, potongan ≤ total, dan konfirmasi status terbuka kembali (`SCR-49`).
- [x] Hapus Penyesuaian memakai ConfirmDialog; aksi disembunyikan saat Sewa nonaktif (`SCR-17`, `SCR-18`).
- [x] Widget test mencakup filter kosong, expand, tambah/edit/hapus, dan Tagihan Lunas.

## Canonical API
- Model: `Kewajiban`, `Penyesuaian`, `TipePenyesuaian` (existing).
- Repository: `ambilPenyesuaianUntukKewajiban`, `simpanPenyesuaian`, `hapusPenyesuaian` (existing).
- Service: `tambahPenyesuaian`, `editPenyesuaian`, `hapusPenyesuaian` (existing).

## Out of scope
- Tautan Servis (ticket 11).
- Filter yang dipertahankan antar tab (reset disengaja).

## Comments

`9965fdf`: Tagihan: total sisa, filter status, kartu Periode expand, dan pengelolaan Penyesuaian termasuk foto, batas potongan, konfirmasi Lunas, dan read-only saat nonaktif.

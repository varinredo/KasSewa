# 08: Riwayat Pembayaran — alokasi, edit/hapus, alokasikan sisa

**What to build:** Riwayat **Pembayaran** dengan rincian **Alokasi**, aksi edit/hapus yang aman, tombol `Alokasikan sisa`, dan FAB untuk mencatat **Pembayaran** baru.

**Blocked by:** 01 — Fondasi UI; 05 — Form Pembayaran

**Status:** done

## Canonical API
- Model: `Pembayaran`, `Alokasi` (yang sudah ada).
- Repository: `ambilPembayaranUntukPerjanjian`, `simpanPembayaran`, `hapusPembayaran` (yang sudah ada).
- Service: `ambilRiwayatPembayaran`, `editPembayaran`, `hapusPembayaran`, `alokasikanSisa` (yang sudah ada).

## Acceptance criteria

- [x] Kartu menampilkan tanggal, nominal, total teralokasi, sisa belum dialokasikan, dan catatan jika ada.
- [x] Detail expandable menampilkan **Alokasi** per **Kewajiban**.
- [x] `Edit` membuka form dengan data dan alokasi terisi.
- [x] `Hapus` memakai dialog konfirmasi dan menyegarkan daftar setelahnya.
- [x] `Alokasikan sisa` hanya tampil saat sisa > 0 dan memperbarui daftar setelah berhasil.
- [x] FAB `Catat Pembayaran` membuka form pembayaran.
- [x] Empty state dan error state memakai komponen bersama.
- [x] Widget test mencakup expand, edit, hapus dengan konfirmasi, dan alokasikan sisa.

## Out of scope

- Perubahan form Pembayaran (tiket 05), termasuk validasi alokasi dan FIFO.
- UI Bukti Foto pada Pembayaran.
- Perubahan aturan domain alokasi/FIFO atau alokasi manual per Kewajiban dari layar riwayat.
- Multi-**Perjanjian Sewa**, pagination, dan pengelompokan riwayat per bulan.
- Notifikasi atas sisa **Pembayaran** yang belum dialokasikan.

## Comments

- Commit `d3032bd`: riwayat **Pembayaran** dengan kartu nominal, rincian **Alokasi** expandable, edit/hapus terkonfirmasi, aksi `Alokasikan sisa`, dan widget test layar.
- 2026-12-07: Perbaikan review di `678adc6` (pakai `SectionCard`, target sentuh 48, umpan balik `Alokasikan sisa` akurat, retry pemuatan nama **Kewajiban**, aksi responsif). `sh scripts/check.sh` lulus.

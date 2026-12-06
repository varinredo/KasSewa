# 05: Form Pembayaran

**What to build:** Form catat/edit **Pembayaran** yang menonjolkan nominal, mendukung isi otomatis FIFO, hanya menampilkan **Kewajiban** terbuka, menampilkan ringkasan alokasi, dan memvalidasi over-allocation.

**Blocked by:** 01 — Fondasi UI

**Status:** done

## Canonical API
- Model: `Pembayaran`, `Alokasi`, `Kewajiban` (yang sudah ada).
- Repository: `simpanPembayaran`, `ambilKewajibanUntukPerjanjian` (yang sudah ada).
- Service: `catatPembayaran`, `editPembayaran`, `ambilKewajiban` (yang sudah ada).

## Acceptance criteria

- [x] Tanggal bayar default hari ini dan bisa diubah lewat date picker.
- [x] Nominal memakai `MoneyField`; catatan opsional.
- [x] `Isi otomatis (FIFO)` mengisi alokasi ke **Kewajiban** terbuka sesuai urutan periode.
- [x] Alokasi kosong tetap berarti FIFO otomatis saat disimpan.
- [x] Hanya **Kewajiban** dengan sisa > 0 yang tampil; saat edit, **Kewajiban** yang sudah dialokasikan tetap tampil.
- [x] Ringkasan `Total dialokasikan` dan `Sisa belum dialokasikan` diperbarui saat input berubah.
- [x] Total alokasi melebihi nominal ditolak dengan error inline.
- [x] Setelah sukses, layar kembali dan menampilkan konfirmasi sukses.
- [x] Widget test mencakup FIFO, filter **Kewajiban**, validasi over-allocation, dan prefill edit.

## Comments

- 2026-12-07: Implementasi selesai di `ed52427`. Form memakai MoneyField, FIFO, filter Kewajiban, ringkasan alokasi, validasi over-allocation, SnackBar sukses. `sh scripts/check.sh` lulus.
- 2026-12-07: Perbaikan review di `80b1f75` (ErrorRetry saat gagal muat, SnackBar ikon/durasi, hapus error saat input berubah). `sh scripts/check.sh` lulus.

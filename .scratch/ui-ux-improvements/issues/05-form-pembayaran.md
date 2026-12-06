# 05: Form Pembayaran

**What to build:** Form catat/edit **Pembayaran** yang menonjolkan nominal, mendukung isi otomatis FIFO, hanya menampilkan **Kewajiban** terbuka, menampilkan ringkasan alokasi, dan memvalidasi over-allocation.

**Blocked by:** 01 — Fondasi UI

**Status:** ready-for-agent

## Canonical API
- Model: `Pembayaran`, `Alokasi`, `Kewajiban` (yang sudah ada).
- Repository: `simpanPembayaran`, `ambilKewajibanUntukPerjanjian` (yang sudah ada).
- Service: `catatPembayaran`, `editPembayaran`, `ambilKewajiban` (yang sudah ada).

## Acceptance criteria

- [ ] Tanggal bayar default hari ini dan bisa diubah lewat date picker.
- [ ] Nominal memakai `MoneyField`; catatan opsional.
- [ ] `Isi otomatis (FIFO)` mengisi alokasi ke **Kewajiban** terbuka sesuai urutan periode.
- [ ] Alokasi kosong tetap berarti FIFO otomatis saat disimpan.
- [ ] Hanya **Kewajiban** dengan sisa > 0 yang tampil; saat edit, **Kewajiban** yang sudah dialokasikan tetap tampil.
- [ ] Ringkasan `Total dialokasikan` dan `Sisa belum dialokasikan` diperbarui saat input berubah.
- [ ] Total alokasi melebihi nominal ditolak dengan error inline.
- [ ] Setelah sukses, layar kembali dan menampilkan konfirmasi sukses.
- [ ] Widget test mencakup FIFO, filter **Kewajiban**, validasi over-allocation, dan prefill edit.

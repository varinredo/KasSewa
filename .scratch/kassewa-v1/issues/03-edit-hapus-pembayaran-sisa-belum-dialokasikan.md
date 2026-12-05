# 03: Edit/hapus Pembayaran + sisa belum dialokasikan

**What to build:** Pengguna bisa mengedit atau menghapus Pembayaran yang salah input. Saat edit/hapus, Alokasi terkait diperbarui dan status/sisa Kewajiban dihitung ulang otomatis. Sistem juga mengizinkan Pembayaran disimpan meski ada sisa nominal belum dialokasikan; sisa tersebut terlihat jelas dan bisa dialokasikan kemudian.

**Blocked by:** 02 - Catat Pembayaran + Alokasi FIFO + riwayat dasar

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Pengguna bisa mengedit tanggal/nominal/catatan Pembayaran dan perubahan Alokasi serta status Kewajiban terhitung ulang.
- [ ] Pengguna bisa menghapus Pembayaran; setelah hapus, Alokasi hilang dan status/sisa Kewajiban kembali benar.
- [ ] Pembayaran boleh memiliki sisa nominal belum dialokasikan; sisa tampil di detail/riwayat Pembayaran.
- [ ] Pengguna bisa melengkapi alokasi sisa nominal ke Kewajiban yang masih belum lunas kemudian.
- [ ] Tidak ada status Kewajiban manual yang bisa inkonsisten setelah edit/hapus/alokasi ulang.
- [ ] Tes domain mencakup edit nominal/tanggal, hapus pembayaran, dan perilaku sisa belum dialokasikan.

## Canonical API (untuk implementasi/test)
- Model: `Pembayaran`, `Alokasi` (`lib/domain/models/pembayaran.dart`).
- Repository: `ambilPembayaranUntukPerjanjian(String)`, `simpanPembayaran(Pembayaran)`, `hapusPembayaran(String)`.
- Service: `editPembayaran({id, tanggalBayar, nominal, catatan, alokasi})`, `hapusPembayaran({id})`, `alokasikanSisa({id})`, `ambilKewajiban()`, `ambilRiwayatPembayaran()`.
- Kosakata: gunakan istilah `GLOSSARY.md` (`Pembayaran`, `Alokasi`, `Kewajiban`, `Tunggakan`).

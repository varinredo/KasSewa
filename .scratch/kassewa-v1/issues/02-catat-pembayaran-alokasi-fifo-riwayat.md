# 02: Catat Pembayaran + Alokasi FIFO + riwayat dasar

**What to build:** Pengguna bisa mencatat Pembayaran dengan tanggal, nominal aktual (fleksibel), dan catatan opsional. Saat disimpan, sistem default mengalokasikan nominal ke Kewajiban paling lama yang belum lunas (FIFO) sampai nominal habis atau tidak ada kewajiban terbuka. Status Kewajiban (Belum Bayar/Sebagian/Lunas) dan indikator Terlambat/total Tunggakan dihitung ulang dari Alokasi. Pengguna bisa melihat riwayat Pembayaran dan daftar Kewajiban dengan statusnya.

**Blocked by:** 01 - Fondasi app + setup Perjanjian Sewa + Kewajiban periode berjalan

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Pengguna bisa mencatat Pembayaran dengan tanggal dan nominal aktual; nominal tidak harus sama dengan tarif periode.
- [ ] Alokasi default berjalan FIFO ke Kewajiban tertua yang belum lunas/berstatus Sebagian.
- [ ] Pembayaran parsial menghasilkan Kewajiban Sebagian dengan sisa benar; pembayaran penuh menghasilkan Lunas.
- [ ] Satu Pembayaran bisa dialokasikan ke lebih dari satu Kewajiban (contoh bayar 2 periode sekaligus).
- [ ] Total Tunggakan dan status Kewajiban diperbarui otomatis setelah simpan.
- [ ] Riwayat Pembayaran menampilkan tanggal, nominal, jumlah teralokasi, dan indikator bukti (placeholder sampai fitur foto).
- [ ] Tes domain mencakup FIFO, parsial, lunas penuh, bayar gabungan multi-periode, dan perhitungan Terlambat turunan.

## Canonical API (untuk implementasi/test)
- Model: `Pembayaran`, `Alokasi` (`lib/domain/models/pembayaran.dart`).
- Repository: `ambilPembayaranUntukPerjanjian(String)`, `simpanPembayaran(Pembayaran)`.
- Service: `catatPembayaran({tanggalBayar, nominal, catatan, alokasi})`, `ambilKewajiban()`, `ambilRiwayatPembayaran()`.
- Kosakata: gunakan istilah `GLOSSARY.md` (`Pembayaran`, `Alokasi`, `Kewajiban`, `Tunggakan`).

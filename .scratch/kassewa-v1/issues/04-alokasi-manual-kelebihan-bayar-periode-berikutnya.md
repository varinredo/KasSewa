# 04: Alokasi manual + kelebihan bayar ke periode berikutnya

**What to build:** Pengguna bisa mengubah alokasi default sebelum menyimpan Pembayaran (alokasi manual). Kelebihan bayar boleh dialokasikan ke Periode Sewa berikutnya sebagai uang muka. Jika periode berikutnya belum ada karena aturan generate-hanya-sampai-periode-berjalan, sistem membuat periode berikutnya lebih awal hanya saat dibutuhkan untuk alokasi tersebut (tidak generate jauh ke depan).

**Blocked by:** 02 - Catat Pembayaran + Alokasi FIFO + riwayat dasar

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Pengguna dapat menyesuaikan alokasi Pembayaran secara manual sebelum simpan (mengganti hasil default FIFO).
- [ ] Kelebihan bayar bisa dialokasikan ke Kewajiban periode berikutnya.
- [ ] Periode berikutnya hanya dibuat lebih awal ketika pengguna memang mengalokasikan kelebihan ke periode itu; tidak ada generate massal periode masa depan.
- [ ] Sisa Kewajiban dan status periode target tetap benar setelah alokasi manual/advance.
- [ ] Tes domain mencakup override manual, overpayment ke periode berikutnya, dan aturan pembuatan periode lebih awal hanya saat dibutuhkan.

## Canonical API (untuk implementasi/test)
- Model: `Pembayaran`, `Alokasi` (`lib/domain/models/pembayaran.dart`).
- Repository: `ambilPembayaranUntukPerjanjian(String)`, `simpanPembayaran(Pembayaran)`, `hapusPembayaran(String)`.
- Service: `catatPembayaran({tanggalBayar, nominal, catatan, alokasi})`, `editPembayaran({id, tanggalBayar, nominal, catatan, alokasi})`, `ambilKewajiban()`, `ambilRiwayatPembayaran()`.
- Kosakata: gunakan istilah `GLOSSARY.md` (`Pembayaran`, `Alokasi`, `Kewajiban`, `Tunggakan`).

# 03: Perjanjian Sewa Nonaktif

**What to build:** Saat **Perjanjian Sewa** sudah nonaktif, Beranda menampilkan ringkasan **Perjanjian Sewa Nonaktif** dengan statistik dan akses riwayat, bukan empty state setup yang menyesatkan.

**Blocked by:** 02 — Beranda aktif & setup

**Status:** done

## Canonical API
- Model: `DashboardNonaktif` dengan `perjanjian`, `jumlahPeriode`, `totalTunggakan`, `totalDibayar`.
- Repository: tidak ada perubahan.
- Service: `lihatDashboard` mengembalikan `DashboardNonaktif` saat perjanjian tersimpan tetapi tidak aktif.

## Acceptance criteria

- [x] `lihatDashboard` mengembalikan `DashboardButuhSetup` hanya saat tidak ada **Perjanjian Sewa** sama sekali.
- [x] `DashboardNonaktif.totalDibayar` adalah jumlah nominal **Pembayaran** yang tercatat, bukan hanya yang teralokasi.
- [x] `DashboardNonaktif.jumlahPeriode` adalah jumlah **Kewajiban** dan `totalTunggakan` memakai perhitungan yang sudah ada.
- [x] Beranda nonaktif menampilkan tanggal mulai/berakhir, tarif, jumlah periode, total dibayar, dan total **Tunggakan**.
- [x] Beranda nonaktif menyediakan akses `Riwayat Kewajiban` dan `Riwayat Pembayaran`.
- [x] Tidak ada CTA `Buat Perjanjian Sewa` saat perjanjian nonaktif.
- [x] Tes domain mencakup transisi setup → aktif → nonaktif dan perhitungan total.
- [x] Widget test mencakup Beranda nonaktif.

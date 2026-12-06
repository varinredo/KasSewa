# 03: Perjanjian Sewa Nonaktif

**What to build:** Saat **Perjanjian Sewa** sudah nonaktif, Beranda menampilkan ringkasan **Perjanjian Sewa Nonaktif** dengan statistik dan akses riwayat, bukan empty state setup yang menyesatkan.

**Blocked by:** 02 — Beranda aktif & setup

**Status:** ready-for-agent

## Canonical API
- Model: `DashboardNonaktif` dengan `perjanjian`, `jumlahPeriode`, `totalTunggakan`, `totalDibayar`.
- Repository: tidak ada perubahan.
- Service: `lihatDashboard` mengembalikan `DashboardNonaktif` saat perjanjian tersimpan tetapi tidak aktif.

## Acceptance criteria

- [ ] `lihatDashboard` mengembalikan `DashboardButuhSetup` hanya saat tidak ada **Perjanjian Sewa** sama sekali.
- [ ] `DashboardNonaktif.totalDibayar` adalah jumlah nominal **Pembayaran** yang tercatat, bukan hanya yang teralokasi.
- [ ] `DashboardNonaktif.jumlahPeriode` adalah jumlah **Kewajiban** dan `totalTunggakan` memakai perhitungan yang sudah ada.
- [ ] Beranda nonaktif menampilkan tanggal mulai/berakhir, tarif, jumlah periode, total dibayar, dan total **Tunggakan**.
- [ ] Beranda nonaktif menyediakan akses `Riwayat Kewajiban` dan `Riwayat Pembayaran`.
- [ ] Tidak ada CTA `Buat Perjanjian Sewa` saat perjanjian nonaktif.
- [ ] Tes domain mencakup transisi setup → aktif → nonaktif dan perhitungan total.
- [ ] Widget test mencakup Beranda nonaktif.

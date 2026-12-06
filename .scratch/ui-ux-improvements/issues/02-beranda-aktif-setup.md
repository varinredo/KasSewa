# 02: Beranda aktif & setup

**What to build:** Beranda menampilkan kondisi **Perjanjian Sewa** aktif dengan hero **Periode Sewa** berjalan, **Tunggakan**, ringkasan perjanjian, dan quick actions. Saat belum ada perjanjian, Beranda menampilkan empty state setup dengan CTA.

**Blocked by:** 01 — Fondasi UI

**Status:** ready-for-agent

## Canonical API
- Model: `DashboardAktif`, `DashboardButuhSetup`, `Kewajiban`, `PerjanjianSewa` (yang sudah ada).
- Repository: tidak ada perubahan.
- Service: `lihatDashboard` (yang sudah ada).

## Acceptance criteria

- [ ] Hero menampilkan status **Kewajiban** (`Belum Bayar`/`Sebagian`/`Lunas`), nominal, sisa, dan tanggal jatuh tempo.
- [ ] Card **Tunggakan** menampilkan total dan penjelasan; warna error hanya saat total > 0.
- [ ] Ringkasan **Perjanjian Sewa** menampilkan mobil, pemberi sewa, tarif per **Periode Sewa**, dan tanggal mulai.
- [ ] `Catat Pembayaran` membuka form; `Riwayat Kewajiban`, `Riwayat Pembayaran`, dan `Pengaturan` berpindah tab.
- [ ] Saat belum ada perjanjian, tampil empty state dengan CTA `Buat Perjanjian Sewa`.
- [ ] Loading dan error state memakai komponen bersama; error menyediakan `Coba lagi`.
- [ ] Widget test mencakup state aktif dan setup.

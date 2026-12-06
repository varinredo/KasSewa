# 02: Beranda aktif & setup

**What to build:** Beranda menampilkan kondisi **Perjanjian Sewa** aktif dengan hero **Periode Sewa** berjalan, **Tunggakan**, ringkasan perjanjian, dan quick actions. Saat belum ada perjanjian, Beranda menampilkan empty state setup dengan CTA.

**Blocked by:** 01 — Fondasi UI

**Status:** done

## Canonical API
- Model: `DashboardAktif`, `DashboardButuhSetup`, `Kewajiban`, `PerjanjianSewa` (yang sudah ada).
- Repository: tidak ada perubahan.
- Service: `lihatDashboard` (yang sudah ada).

## Acceptance criteria

- [x] Hero menampilkan status **Kewajiban** (`Belum Bayar`/`Sebagian`/`Lunas`), nominal, sisa, dan tanggal jatuh tempo.
- [x] Card **Tunggakan** menampilkan total dan penjelasan; warna error hanya saat total > 0.
- [x] Ringkasan **Perjanjian Sewa** menampilkan mobil, pemberi sewa, tarif per **Periode Sewa**, dan tanggal mulai.
- [x] `Catat Pembayaran` membuka form; `Riwayat Kewajiban`, `Riwayat Pembayaran`, dan `Pengaturan` berpindah tab.
- [x] Saat belum ada perjanjian, tampil empty state dengan CTA `Buat Perjanjian Sewa`.
- [x] Loading dan error state memakai komponen bersama; error menyediakan `Coba lagi`.
- [x] Widget test mencakup state aktif dan setup.

## Comments

- 2026-12-07: Implementasi selesai di `3e2dfc9`. `sh scripts/check.sh` lulus.

- 2026-12-07: Perbaikan review di `801d691` (urutan hero & progress memakai totalDialokasikan).

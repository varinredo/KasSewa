# 03: AppShell lima tab, label UI, badge

**What to build:** Shell dengan lima tab sesuai `NAV-01`: Beranda, Tagihan, Pembayaran, Servis, Pengaturan. Tab Servis tampil dengan empty state sampai fitur Servis datang, label UI memakai `Tagihan`, badge Tunggakan tampil di tab Tagihan, dan tab dibangun ulang saat dipilih.

**Blocked by:** 01, 02.

**Status:** done

- [x] NavigationBar berisi lima tab dengan ikon/urutan §5; `Pembayaran` tetap di tengah.
- [x] Tab `Servis` ada dan menampilkan empty state sementara (belum ada FAB).
- [x] Badge titik tanpa angka muncul di tab Tagihan hanya bila Tunggakan > 0.
- [x] Berpindah tab membangun ulang body (scroll/filter reset, `NAV-05`).
- [x] Label UI memakai `Tagihan`, bukan `Kewajiban`; AppBar root mengikuti `NAV-06` (`KasSewa` untuk Beranda).
- [x] Konten dibatasi 600 dan NavigationBar full width (`NAV-10`).

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Out of scope
- Isi tab Servis (ticket 10–11).
- Perubahan copy selain label navigasi.

## Comments

`e8fb4d1`: AppShell lima tab dengan label Tagihan, badge Tunggakan, body dibangun ulang saat pindah tab, dan konten 600.

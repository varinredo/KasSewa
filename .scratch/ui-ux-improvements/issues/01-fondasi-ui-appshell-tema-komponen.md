# 01: Fondasi UI — AppShell, tema, tokens, komponen bersama

**What to build:** Aplikasi memakai `AppShell` dengan bottom navigation 4 tab (Beranda, Kewajiban, Pembayaran, Pengaturan). Tab body dibuat ulang saat dipilih agar data segar. Tema light/dark mengikuti sistem, konten dibatasi lebar 600, dan komponen dasar tersedia untuk layar berikutnya.

**Blocked by:** None (can start immediately)

**Status:** done

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan; layar menerima `KasSewaService` yang sudah ada.
- UI: `AppShell`, design tokens, dan komponen bersama adalah detail implementasi, bukan canonical API domain.

## Acceptance criteria

- [x] Bottom navigation menampilkan Beranda, Kewajiban, Pembayaran, Pengaturan dan berpindah layar dengan benar.
- [x] Tab yang dipilih memuat ulang datanya; detail/form tetap memakai push route.
- [x] Tema light/dark mengikuti `ThemeMode.system`; tidak ada warna status hardcoded di widget.
- [x] Token spacing/radius dan wrapper `maxWidth: 600` dipakai konsisten.
- [x] Komponen bersama tersedia: `SectionCard`, `StatTile`, `StatusChip`, `MoneyField`, `EmptyState`, `ErrorRetry`, `LoadingView`, `ConfirmDialog`.
- [x] Formatter nominal ribuan dan parser-nya punya unit test.
- [x] Widget test memverifikasi navigasi 4 tab dan pemuatan ulang data saat tab dipilih.

## Comments

- 2026-12-06: Implementasi selesai di `5942060` dan `12b5838`. `sh scripts/check.sh` lulus (format, analyze, full test).

# 05: Beranda tiga state

**What to build:** Beranda yang menjawab status Sewa dalam satu pandangan untuk tiga kondisi: aktif (hero Periode berjalan, Tunggakan, ringkasan Sewa, satu CTA), nonaktif (ringkasan, tiga StatTile, dua tombol riwayat, `Lunasi Tunggakan` bila perlu), dan butuh setup (EmptyState + CTA).

**Blocked by:** 03, 04.

**Status:** ready-for-agent

- [ ] State aktif: hero memuat status, nominal, sisa, jatuh tempo, progress; hanya hero memakai `headlineMedium`; Tunggakan memakai `titleMedium` + `error` (`SCR-06`).
- [ ] Progress `primary` di atas track `surfaceContainerHighest`, label persen tabular, 100% saat total nol (`SCR-07`).
- [ ] Tunggakan 0 tampil netral dengan `Tidak ada Tunggakan`; > 0 memakai `error` (`SCR-08`).
- [ ] Hanya satu `FilledButton` `Catat Pembayaran`; tidak ada grid shortcut (`SCR-09`).
- [ ] State nonaktif: tiga StatTile, `Lihat Tagihan`, `Lihat Pembayaran`, dan `Lunasi Tunggakan` bila Tunggakan > 0 (`SCR-11`).
- [ ] State setup: `Belum ada Sewa` + `Buat Sewa` membuka onboarding (`SCR-12`).

## Canonical API
- Model: `DashboardState` (`DashboardAktif`, `DashboardNonaktif`, `DashboardButuhSetup`) (existing).
- Repository: tidak ada perubahan.
- Service: `KasSewaService.lihatDashboard` (existing).

## Out of scope
- Ringkasan tarif atau ubah tarif (ticket 12).
- Notifikasi.

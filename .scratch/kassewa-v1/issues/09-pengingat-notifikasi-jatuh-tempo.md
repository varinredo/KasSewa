# 09: Pengingat notifikasi jatuh tempo lokal

**What to build:** Pengguna bisa mengaktifkan atau menonaktifkan pengingat notifikasi lokal untuk Kewajiban. Default pengingat pada hari jatuh tempo pukul 08:00 waktu perangkat, dengan opsi ubah jam. Notifikasi hanya relevan untuk Kewajiban yang belum Lunas.

**Blocked by:** 01 - Fondasi app + setup Perjanjian Sewa + Kewajiban periode berjalan

**Status:** done

## Acceptance criteria

- [x] Pengguna bisa mengaktifkan/menonaktifkan pengingat dari pengaturan aplikasi.
- [x] Waktu pengingat default 08:00 waktu perangkat dan bisa diubah pengguna.
- [x] Pengingat terjadwal untuk hari jatuh tempo Kewajiban periode berjalan/terkait.
- [x] Kewajiban yang sudah Lunas tidak memicu notifikasi pengingat.
- [x] Perilaku reminder tetap lokal/offline (tanpa backend).
- [x] Tes domain/aplikasi mencakup eligibility pengingat (due day, belum lunas, setting aktif/nonaktif); adapter scheduler notifikasi diuji tipis sesuai seam.

## Canonical API
- Model: `PengaturanPengingat` (`aktif`, `jam`, `menit`) — pengaturan lokal pengingat.
- Repository: `ambilPengaturanPengingat()`, `simpanPengaturanPengingat(PengaturanPengingat)`.
- Service: `aturPengingat({aktif, jam, menit})`, `eligibilitasPengingat(Kewajiban, DateTime)`.
- Kosakata: gunakan istilah `GLOSSARY.md`.

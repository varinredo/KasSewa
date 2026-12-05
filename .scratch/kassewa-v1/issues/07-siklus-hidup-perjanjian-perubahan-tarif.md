# 07: Siklus hidup Perjanjian Sewa + perubahan tarif ke depan

**What to build:** Pengguna bisa menonaktifkan Perjanjian Sewa dengan tanggal selesai; setelah nonaktif, Periode Sewa berhenti bertambah setelah tanggal selesai tetapi seluruh riwayat tetap ada. Pengguna juga bisa mengubah tarif dengan tanggal berlaku ke depan; Periode Sewa yang mulai pada/setelah tanggal berlaku memakai tarif baru, sedangkan periode lama mempertahankan snapshot tarif lama.

**Blocked by:** 01 - Fondasi app + setup Perjanjian Sewa + Kewajiban periode berjalan

**Status:** done

## Acceptance criteria

- [ ] Pengguna bisa menandai Perjanjian Sewa sebagai Nonaktif dengan tanggal selesai.
- [ ] Tidak ada Periode Sewa baru yang dihasilkan setelah tanggal selesai perjanjian nonaktif.
- [ ] Riwayat Kewajiban/Pembayaran/Penyesuaian tetap dapat dilihat setelah perjanjian nonaktif.
- [ ] Pengguna bisa mengatur tarif baru dengan tanggal berlaku.
- [ ] Periode yang mulai sebelum tanggal berlaku tetap memakai tarif lama; periode pada/setelah tanggal berlaku memakai tarif baru.
- [ ] Tes domain mencakup nonaktif + stop generation dan forward-only rate change dengan snapshot.

## Canonical API
- Model: `PerjanjianSewa` (`aktif`, `tanggalBerakhir`, `perubahanTarif`), `PerubahanTarif` (`lib/domain/models/perjanjian_sewa.dart`).
- Repository: `ambilPerjanjianAktif`, `simpanPerjanjian`.
- Service: `nonaktifkanPerjanjianSewa({tanggalBerakhir})`, `ubahTarif({tarifBaru, tanggalBerlaku})`.
- Kosakata: gunakan istilah `GLOSSARY.md` (`Perjanjian Sewa`, `Periode Sewa`, `Kewajiban`).

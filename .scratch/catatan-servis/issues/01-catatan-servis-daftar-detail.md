# 01: Catatan Servis tercatat & tampil di riwayat

**What to build:** Pengguna dapat mencatat satu kejadian servis mobil dan melihatnya kembali. Layar Riwayat Servis dibuka dari baris aksi Beranda, menampilkan daftar terbaru lebih dulu, dan tap item membuka detail read-only. Catatan tersimpan di penyimpanan lokal dan ikut dalam backup; backup lama yang belum punya data servis tetap dapat dipulihkan.

**Blocked by:** None (can start immediately)

**Status:** wontfix
Superseded by: `.scratch/design-system-conformance` (DESIGN.md). Jangan diimplementasikan.

## Acceptance criteria

- [ ] Pengguna dapat membuka Riwayat Servis dari tombol di baris aksi Beranda.
- [ ] Pengguna dapat membuat Catatan Servis dengan tanggal, uraian, jenis wajib, dan biaya > 0; bengkel, odometer, catatan, dan bukti foto opsional.
- [ ] Daftar menampilkan catatan terbaru lebih dulu (tanggal, jenis, uraian, biaya) dan detail menampilkan seluruh field.
- [ ] Catatan Servis tersimpan ke file lokal dan ikut diekspor; impor backup lama tanpa kunci `catatanServis` tetap berhasil dan menghasilkan daftar kosong.
- [ ] Empty state dan error retry tampil sesuai matriks state yang ada.
- [ ] Tes domain (service) dan widget untuk alur ini lulus.

## Canonical API
- Model: `CatatanServis` (`id`, `tanggalServis`, `uraian`, `jenis`, `biaya`, `bengkel`, `odometerKm`, `catatan`, `buktiFoto`), `JenisServis` (`oli`, `ban`, `rem`, `ac`, `mesin`, `kelistrikan`, `bodi`, `lainnya`).
- Repository: `ambilCatatanServis()`, `simpanCatatanServis(CatatanServis)`.
- Service: `tambahCatatanServis({tanggalServis, uraian, jenis, biaya, bengkel, odometerKm, catatan, buktiFoto})`, `ambilRiwayatServis()`.

## Out of scope
- Edit dan hapus Catatan Servis.
- Tautan ke Kewajiban/Penyesuaian.
- Prediksi servis berikutnya atau pengingat berbasis odometer.

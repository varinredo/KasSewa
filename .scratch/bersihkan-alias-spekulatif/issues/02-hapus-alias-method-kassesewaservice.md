# 02: Hapus alias method di KasSewaService

**What to build:** `KasSewaService` hanya mengekspos nama method kanonik (`catatPembayaran`, `editPembayaran`, `hapusPembayaran`, `alokasikanSisa`, `simpanPembayaran`, `ambilKewajiban`/alias kanonik yang ada di Canonical API, `ambilRiwayatPembayaran`/`ambilPembayaran`, dan method perjanjian). Semua alias method spekulatif (`buatPembayaran`, `simpanPembayaranService`, `tambahPembayaran`, `rekamPembayaran`, `ubahPembayaran`, `perbaruiPembayaran`, `updatePembayaran`, `deletePembayaran`, `removePembayaran`, `lengkapiAlokasi`, `alokasiSisa`, `alokasikanSisaPembayaran`, `lengkapiAlokasiSisa`, dan alias query yang tidak kanonik) dihapus.

**Blocked by:** 01 - Hapus alias di model Pembayaran & Alokasi

**Status:** ready-for-agent

- [ ] Tidak ada method alias spekulatif yang tersisa di `KasSewaService`.
- [ ] Method kanonik tetap berfungsi.
- [ ] `flutter analyze` bersih setelah perubahan ini.

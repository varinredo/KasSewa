# 08: Riwayat Pembayaran — alokasi, edit/hapus, alokasikan sisa

**What to build:** Riwayat **Pembayaran** dengan rincian **Alokasi**, aksi edit/hapus yang aman, tombol `Alokasikan sisa`, dan FAB untuk mencatat **Pembayaran** baru.

**Blocked by:** 01 — Fondasi UI; 05 — Form Pembayaran

**Status:** ready-for-agent

## Canonical API
- Model: `Pembayaran`, `Alokasi` (yang sudah ada).
- Repository: `ambilPembayaranUntukPerjanjian`, `simpanPembayaran`, `hapusPembayaran` (yang sudah ada).
- Service: `ambilRiwayatPembayaran`, `editPembayaran`, `hapusPembayaran`, `alokasikanSisa` (yang sudah ada).

## Acceptance criteria

- [ ] Kartu menampilkan tanggal, nominal, total teralokasi, sisa belum dialokasikan, dan catatan jika ada.
- [ ] Detail expandable menampilkan **Alokasi** per **Kewajiban**.
- [ ] `Edit` membuka form dengan data dan alokasi terisi.
- [ ] `Hapus` memakai dialog konfirmasi dan menyegarkan daftar setelahnya.
- [ ] `Alokasikan sisa` hanya tampil saat sisa > 0 dan memperbarui daftar setelah berhasil.
- [ ] FAB `Catat Pembayaran` membuka form pembayaran.
- [ ] Empty state dan error state memakai komponen bersama.
- [ ] Widget test mencakup expand, edit, hapus dengan konfirmasi, dan alokasikan sisa.

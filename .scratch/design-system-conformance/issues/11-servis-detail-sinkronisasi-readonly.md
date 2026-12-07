# 11: Servis: detail, sinkronisasi tautan, read-only

**What to build:** Detail Servis dengan semua field, foto, Tagihan terkait, dan aksi edit/hapus; Penyesuaian yang berasal dari Servis hanya bisa diubah lewat Servis; status Tagihan dihitung ulang; dan semua aksi Servis/Penyesuaian menjadi read-only saat Sewa nonaktif.

**Blocked by:** 10.

**Status:** ready-for-agent

- [ ] Detail menampilkan field, foto, Tagihan terkait, `Edit`/`Hapus` (`SCR-40`).
- [ ] Edit biaya Servis memperbarui nominal dan tanggal Penyesuaian terkait (`SCR-38`).
- [ ] Penyesuaian terkait tidak bisa diedit/dihapus dari layar Tagihan (`SCR-38`).
- [ ] Hapus Servis memakai konfirmasi yang menyebut Penyesuaian ikut terhapus dan kemungkinan status berubah (`SCR-39`).
- [ ] Setelah hapus, status Tagihan dihitung ulang.
- [ ] Saat Sewa nonaktif, Servis dan Penyesuaian read-only; hanya Pembayaran yang bisa berubah (`SCR-41`).

## Canonical API
- Model: `CatatanServis`, `Penyesuaian.servisId` (ticket 09).
- Repository: `hapusCatatanServis` (ticket 09).
- Service: `editCatatanServis`, `hapusCatatanServis` (ticket 09).

## Out of scope
- Daftar dan form (ticket 10).
- Pembayaran setelah nonaktif (sudah ada).

# 07: Penyesuaian — tambah/edit/hapus

**What to build:** Pengguna bisa menambah, mengedit, dan menghapus **Penyesuaian** pada **Kewajiban** lewat dialog yang tervalidasi, dengan konfirmasi hapus dan refresh total/status.

**Blocked by:** 06 — Riwayat Kewajiban filter & detail

**Status:** done

## Canonical API
- Model: `Penyesuaian`, `TipePenyesuaian` (yang sudah ada).
- Repository: `simpanPenyesuaian`, `hapusPenyesuaian` (yang sudah ada).
- Service: `tambahPenyesuaian`, `editPenyesuaian`, `hapusPenyesuaian` (yang sudah ada).

## Acceptance criteria

- [x] Dialog tambah mendukung tipe `Potongan` dan `Biaya Tambahan`.
- [x] Nominal memakai `MoneyField`; alasan wajib; catatan opsional.
- [x] **Penyesuaian** yang sudah ada bisa diedit dengan nilai terisi.
- [x] Hapus **Penyesuaian** memakai dialog konfirmasi.
- [x] Setelah tambah/edit/hapus, total, sisa, dan status **Kewajiban** langsung diperbarui.
- [x] Error validasi tampil inline di dialog.
- [x] Widget test mencakup tambah, edit, dan hapus dengan konfirmasi.
- [x] Tes domain memverifikasi recalculation setelah perubahan **Penyesuaian**.

## Comments

- 2026-12-07: Implementasi selesai. Dialog `Penyesuaian` dengan `MoneyField`, validasi inline, tanggal, prefill edit, aksi edit/hapus per baris, `ConfirmDialog` destruktif, dan reload total/sisa/status. `sh scripts/check.sh` lulus. Commit `f318cd8`.
- 2026-12-07: Perbaikan review di `176ca4f` (snackbar sukses hanya setelah refresh berhasil, label tipe terpusat, duplikasi dialog dihapus, catatan nullable, urutan field sesuai desain). `sh scripts/check.sh` lulus.

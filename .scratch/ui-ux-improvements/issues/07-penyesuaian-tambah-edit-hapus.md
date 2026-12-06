# 07: Penyesuaian — tambah/edit/hapus

**What to build:** Pengguna bisa menambah, mengedit, dan menghapus **Penyesuaian** pada **Kewajiban** lewat dialog yang tervalidasi, dengan konfirmasi hapus dan refresh total/status.

**Blocked by:** 06 — Riwayat Kewajiban filter & detail

**Status:** ready-for-agent

## Canonical API
- Model: `Penyesuaian`, `TipePenyesuaian` (yang sudah ada).
- Repository: `simpanPenyesuaian`, `hapusPenyesuaian` (yang sudah ada).
- Service: `tambahPenyesuaian`, `editPenyesuaian`, `hapusPenyesuaian` (yang sudah ada).

## Acceptance criteria

- [ ] Dialog tambah mendukung tipe `Potongan` dan `Biaya Tambahan`.
- [ ] Nominal memakai `MoneyField`; alasan wajib; catatan opsional.
- [ ] **Penyesuaian** yang sudah ada bisa diedit dengan nilai terisi.
- [ ] Hapus **Penyesuaian** memakai dialog konfirmasi.
- [ ] Setelah tambah/edit/hapus, total, sisa, dan status **Kewajiban** langsung diperbarui.
- [ ] Error validasi tampil inline di dialog.
- [ ] Widget test mencakup tambah, edit, dan hapus dengan konfirmasi.
- [ ] Tes domain memverifikasi recalculation setelah perubahan **Penyesuaian**.

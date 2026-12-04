# 06: Bukti Foto pada Pembayaran & Penyesuaian

**What to build:** Pengguna bisa melampirkan 0 sampai banyak Bukti Foto ke Pembayaran dan ke Penyesuaian, dari kamera atau galeri. Bukti Foto disimpan lokal di storage aplikasi dan dapat dilihat kembali atau dihapus. Alur tambah/edit Pembayaran dan Penyesuaian tetap konsisten dengan lampiran foto.

**Blocked by:** 03 - Edit/hapus Pembayaran + sisa belum dialokasikan; 05 - Penyesuaian Kewajiban (Potongan/Biaya Tambahan) + periode dibebaskan

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Pengguna bisa menambah Bukti Foto dari kamera atau galeri pada Pembayaran (0..n).
- [ ] Pengguna bisa menambah Bukti Foto dari kamera atau galeri pada Penyesuaian (0..n).
- [ ] Bukti Foto tersimpan lokal dan tetap bisa dibuka setelah app ditutup/dibuka ulang.
- [ ] Pengguna bisa melihat dan menghapus Bukti Foto yang terlampir.
- [ ] Edit/hapus Pembayaran atau Penyesuaian tidak meninggalkan referensi Bukti Foto yang rusak.
- [ ] Tes aplikasi/domain mencakup metadata lampiran dan perilaku hapus/edit record berlampiran (adapter kamera/galeri diuji tipis sesuai seam).

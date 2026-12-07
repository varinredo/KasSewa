# 06: Bukti Foto pada Pembayaran & Penyesuaian

**What to build:** Pengguna bisa melampirkan 0 sampai banyak Bukti Foto ke Pembayaran dan ke Penyesuaian, dari kamera atau galeri. Bukti Foto disimpan lokal di storage aplikasi dan dapat dilihat kembali atau dihapus. Alur tambah/edit Pembayaran dan Penyesuaian tetap konsisten dengan lampiran foto.

**Blocked by:** 03 - Edit/hapus Pembayaran + sisa belum dialokasikan; 05 - Penyesuaian Kewajiban (Potongan/Biaya Tambahan) + periode dibebaskan

**Status:** done

## Acceptance criteria

- [x] Pengguna bisa menambah Bukti Foto dari kamera atau galeri pada Pembayaran (0..n).
- [x] Pengguna bisa menambah Bukti Foto dari kamera atau galeri pada Penyesuaian (0..n).
- [x] Bukti Foto tersimpan lokal dan tetap bisa dibuka setelah app ditutup/dibuka ulang.
- [x] Pengguna bisa melihat dan menghapus Bukti Foto yang terlampir.
- [x] Edit/hapus Pembayaran atau Penyesuaian tidak meninggalkan referensi Bukti Foto yang rusak.
- [x] Tes aplikasi/domain mencakup metadata lampiran dan perilaku hapus/edit record berlampiran (adapter kamera/galeri diuji tipis sesuai seam).

## Canonical API (untuk implementasi/test)
- Model: `Pembayaran` (`buktiFoto`), `Penyesuaian` (`buktiFoto`) (`lib/domain/models/pembayaran.dart`, `lib/domain/models/penyesuaian.dart`).
- Repository: `ambilPembayaranUntukPerjanjian(String)`, `simpanPembayaran(Pembayaran)`, `hapusPembayaran(String)`, `ambilPenyesuaianUntukKewajiban(String)`, `simpanPenyesuaian(Penyesuaian)`, `hapusPenyesuaian(String)`.
- Service: `catatPembayaran({tanggalBayar, nominal, catatan, alokasi, buktiFoto})`, `editPembayaran({first/id, tanggalBayar, nominal, catatan, alokasi, buktiFoto})`, `hapusPembayaran({first/id})`, `tambahPenyesuaian({kewajiban/kewajibanId, tipe, nominal, alasan, tanggalPenyesuaian, catatan, buktiFoto})`, `editPenyesuaian({first/id, ..., buktiFoto})`, `hapusPenyesuaian({first/id})`, `simpanPembayaran(...)` (upsert), `simpanPenyesuaian(...)` (upsert).
- Kosakata: gunakan istilah `GLOSSARY.md` (`Bukti Foto`, `Pembayaran`, `Penyesuaian`).

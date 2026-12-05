# 08: Backup ekspor/impor (replace-all)

**What to build:** Pengguna bisa mengekspor seluruh data aplikasi ke satu file backup lokal (termasuk Perjanjian Sewa, Periode Sewa/Kewajiban, Pembayaran, Alokasi, Penyesuaian, dan Bukti Foto). Pengguna bisa mengimpor file backup tersebut; impor mengganti seluruh data aplikasi saat ini hanya setelah konfirmasi eksplisit.

**Blocked by:** 04 - Alokasi manual + kelebihan bayar ke periode berikutnya; 06 - Bukti Foto pada Pembayaran & Penyesuaian; 07 - Siklus hidup Perjanjian Sewa + perubahan tarif ke depan

**Status:** done

## Acceptance criteria

- [ ] Pengguna bisa mengekspor data ke satu file backup lokal yang bisa dibagikan/disimpan.
- [ ] Backup mencakup data domain dan Bukti Foto yang dibutuhkan untuk restore lengkap.
- [ ] Pengguna bisa memilih file backup untuk impor.
- [ ] Sebelum impor dijalankan, ada konfirmasi eksplisit bahwa seluruh data saat ini akan diganti.
- [ ] Setelah impor sukses, data aplikasi mencerminkan isi backup (replace-all), bukan merge.
- [ ] Jika impor gagal, data lama tidak rusak sebagian (gagal aman sebisa mungkin pada boundary aplikasi).
- [ ] Tes aplikasi/domain mencakup bentuk payload backup/restore dan semantik replace-all; adapter file picker/share diuji tipis sesuai seam.

## Canonical API
- Model: `BackupData` (`lib/domain/models/backup_data.dart`) — payload backup: `versi`, `dieksporPada`, `perjanjianAktif`, `kewajiban`, `pembayaran`, `penyesuaian`, `buktiFoto`; serialisasi `toJson()`/`fromJson()`.
- Repository: `ambilBackup()`, `gantiSemuaData(BackupData)` (replace-all).
- Service: `eksporBackup()`, `imporBackup(backup)` (replace-all setelah konfirmasi eksplisit di UI).
- Kosakata: gunakan istilah `GLOSSARY.md`.

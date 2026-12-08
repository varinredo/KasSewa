# 08: Pembayaran: form catat/edit

**What to build:** Form Pembayaran yang lengkap: tanggal maksimal hari ini, nominal 9 digit, catatan, foto, rincian per Tagihan dengan `Isi otomatis`, batas alokasi per Tagihan, penggabungan duplikat, ringkasan sisa, dan konfirmasi saat edit mengecilkan nominal.

**Blocked by:** 02, 03, 07.

**Status:** done

- [x] Tanggal default hari ini dan tidak bisa masa depan (`SCR-60`).
- [x] Nominal paling menonjol setelah tanggal; `MoneyField` 9 digit (`SCR-25`).
- [x] Hanya Tagihan sisa > 0 yang tampil; saat edit, Tagihan yang sudah punya Alokasi tetap tampil (`SCR-26`).
- [x] Manual: total ≤ nominal dan tiap Alokasi ≤ sisa Tagihan tujuan; error inline (`SCR-27`).
- [x] `Isi otomatis` hanya mengisi saat ditekan; perubahan nominal tidak mengisi ulang (`SCR-28`).
- [x] Alokasi ganda digabung saat simpan; `Total dirinci`/`Sisa belum dibagi` selalu terlihat; sisa boleh > 0 (`SCR-29`, `SCR-65`, `SCR-66`).
- [x] Tanpa Tagihan terbuka: pesan `Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.` dan simpan tetap aktif (`SCR-30`).
- [x] Edit yang mengecilkan nominal meminta konfirmasi berisi Alokasi yang dipotong (`SCR-24`).
- [x] Simpan full width, disabled + spinner; sukses pop + SnackBar `Pembayaran tersimpan` (`SCR-31`, `SCR-32`).

## Canonical API
- Model: `Pembayaran`, `Alokasi` (existing).
- Repository: `simpanPembayaran` (existing).
- Service: `simpanPembayaran`, `catatPembayaran`, `editPembayaran` (existing).

## Out of scope
- Daftar riwayat (ticket 07).
- Foto di Servis/Penyesuaian (komponen disediakan ticket 02).

## Comments

`6937bec`: Form Pembayaran catat/edit: tanggal maksimal hari ini, nominal 9 digit, rincian per Tagihan dengan Isi otomatis, validasi batas alokasi, penggabungan duplikat, dan konfirmasi saat nominal mengecil.

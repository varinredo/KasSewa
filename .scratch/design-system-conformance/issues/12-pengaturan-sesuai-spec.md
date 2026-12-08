# 12: Pengaturan sesuai spec

**What to build:** Pengaturan lengkap: kartu Sewa dengan `Edit Sewa`, `Ubah Tarif` ber-preview, `Nonaktifkan Sewa` dengan batas tanggal; pengingat dengan UX izin; kartu Data; `Tentang`; dan state nonaktif yang jujur.

**Blocked by:** 02, 03.

**Status:** done

- [x] `Edit Sewa` mengubah identitas mobil, pemberi sewa, dan catatan; bukan tanggal mulai/tarif (`SCR-64`).
- [x] `Ubah Tarif` menampilkan preview per Periode termasuk status yang berubah; konfirmasi menyebutnya (`SCR-42`, `SCR-50`).
- [x] `Nonaktifkan Sewa` dibatasi `mulai ≤ berakhir ≤ hari ini`, mempertahankan Periode lama, dan memakai ConfirmDialog (`SCR-43`).
- [x] Saat nonaktif, `Ubah Tarif` dan `Nonaktifkan Sewa` disabled; tidak ada reaktivasi (`SCR-41`).
- [x] Pengingat: switch + TimeField, langsung tersimpan; izin ditolak menampilkan pesan dan `Buka pengaturan sistem` bila permanen (`SCR-44`, `SCR-45`).
- [x] `Tentang` membuka halaman versi + lisensi (`SCR-56`).
- [x] Widget test mencakup state nonaktif, ubah tarif, dan izin ditolak.

## Canonical API
- Model: `PerjanjianSewa`, `PengaturanPengingat` (existing).
- Repository: `simpanPerjanjian`, `simpanPengaturanPengingat` (existing).
- Service: `editPerjanjianSewa(...)` (baru), `ubahTarif`, `nonaktifkanPerjanjianSewa`, `aturPengingat` (existing).

## Out of scope
- Backup (ticket 13).
- Notifikasi (ticket 14).

## Comments

`59627b0`: Pengaturan: Edit Sewa, Ubah Tarif ber-preview, Nonaktifkan Sewa berbatas tanggal, pengingat dengan UX izin, Tentang, dan state nonaktif.

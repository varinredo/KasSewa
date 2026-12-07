# 02: Edit & hapus Catatan Servis

**What to build:** Pengguna dapat memperbaiki atau menghapus catatan servis yang salah. Form edit memakai validasi yang sama dengan pembuatan, dan hapus meminta konfirmasi sebelum menghilangkan catatan dari riwayat.

**Blocked by:** 01 - Catatan Servis tercatat & tampil di riwayat

**Status:** wontfix
Superseded by: `.scratch/design-system-conformance` (DESIGN.md). Jangan diimplementasikan.

## Acceptance criteria

- [ ] Pengguna dapat mengedit semua field Catatan Servis dan perubahan langsung tampil di daftar/detail.
- [ ] Pengguna dapat menghapus Catatan Servis setelah konfirmasi; catatan hilang dari riwayat.
- [ ] Validasi menolak tanggal kosong, uraian kosong, jenis kosong, biaya <= 0, dan odometer negatif.
- [ ] Tes domain untuk edit/hapus/validasi dan widget test form lulus.

## Canonical API
- Model: `CatatanServis` (tidak ada field baru).
- Repository: `hapusCatatanServis(String)`.
- Service: `editCatatanServis({first/id, tanggalServis, uraian, jenis, biaya, bengkel, odometerKm, catatan, buktiFoto})`, `hapusCatatanServis({first/id})`.

## Out of scope
- Penghapusan bertautan ke Penyesuaian (dibahas di tiket 05).
- Sinkronisasi nominal ke Penyesuaian tertaut.

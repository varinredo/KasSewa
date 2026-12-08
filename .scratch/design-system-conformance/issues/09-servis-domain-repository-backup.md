# 09: Servis: domain, repository, backup, Canonical API

**What to build:** Model `CatatanServis` sesuai `DESIGN.md` (jenis bebas, biaya, keterangan, foto), tautan 1:1 ke `Penyesuaian` lewat `servisId`, operasi repository dan service, round-trip backup, migrasi backup lama, serta pembaruan `docs/canonical-api.md`. Ini menggantikan arah backlog `catatan-servis` lama.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] `CatatanServis` tersimpan dan terbaca dari file repository.
- [x] `Penyesuaian.servisId` nullable; backup lama tanpa field tetap terbaca.
- [x] Service membuat tepat satu Penyesuaian saat Servis ditautkan; edit Servis menyinkronkan nominal, tanggal, dan alasan Penyesuaian terkait.
- [x] Hapus Servis menghapus Penyesuaian terkait dan menghitung ulang status Tagihan.
- [x] Backup round-trip memuat `catatanServis`; bukti foto Servis ikut daftar foto backup.
- [x] `docs/canonical-api.md` diperbarui dan `scripts/check.sh` hijau.

## Canonical API
- Model: `CatatanServis { id, tanggalServis, jenis, biaya, keterangan?, buktiFoto }`; `Penyesuaian.servisId` (nullable).
- Repository: `ambilCatatanServis()`, `simpanCatatanServis(CatatanServis)`, `hapusCatatanServis(String)`.
- Service: `ambilRiwayatServis()`, `tambahCatatanServis(...)`, `editCatatanServis({first/id, ...})`, `hapusCatatanServis({first/id})`; `tambahPenyesuaian(..., servisId?)`.

## Out of scope
- Layar Servis (ticket 10–11).
- Model 1:N tanpa sinkronisasi dari backlog lama.
- Bengkel, odometer, atau enum jenis servis (tidak ada di `DESIGN.md`).

## Comments

`46928bc`: Domain CatatanServis + tautan 1:1 Penyesuaian.servisId, operasi repository/service, round-trip backup, migrasi backup lama, dan docs/canonical-api.md.

# 15: Aksesibilitas, state, dan verifikasi akhir

**What to build:** Sapuan akhir yang membuat seluruh aplikasi memenuhi §8 dan §9: semantics untuk baris expand/progress/foto, target 48, text scale 200%, istilah terlarang, tabel state per layar, ikon adaptive/monochrome, dan `scripts/check.sh` hijau.

**Blocked by:** 01–14.

**Status:** done

- [x] `A11Y-13`–`A11Y-15` diterapkan dan diuji.
- [x] Target sentuh ≥ 48 dan text scale 200% tanpa overflow di layar utama.
- [x] Tidak ada istilah terlarang (`invoice`, `transaksi`, `cicilan`, `error` mentah) di UI (`CPY-11`).
- [x] Setiap layar punya state loading/empty/error/success sesuai tabelnya.
- [x] Ikon adaptive + monochrome valid dan tidak ada logo Flutter (`AST-01`–`AST-07`).
- [x] `sh scripts/check.sh` hijau dan checklist §9 tercentang.

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Out of scope
- Fitur baru.
- Golden test penuh.

## Comments

`92aefed`: Sapuan aksesibilitas (semantics expand/progress/foto, target 48, text scale 200%, reduce motion), state layar, istilah terlarang, ikon brand, dan checklist §9.

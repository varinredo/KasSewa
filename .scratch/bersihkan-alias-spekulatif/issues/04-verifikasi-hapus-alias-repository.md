# 04: Hapus alias repository & verifikasi akhir

**What to build:** Alias `deletePembayaran` dan `removePembayaran` di `KasSewaRepository` dihapus. Seluruh pemanggil diperbarui ke `hapusPembayaran` bila ada (diprediksi tidak ada). Guardrail penuh dijalankan: `flutter analyze` bersih dan `flutter test` lulus.

**Blocked by:** 03 - Hapus alias parameter di KasSewaService

**Status:** resolved

- [x] Tidak ada alias spekulatif tersisa di repository.
- [x] Tidak ada pemanggil yang memakai alias.
- [x] `flutter analyze` bersih.
- [x] `flutter test` lulus penuh.

## Answer

Verifikasi akhir (issue 04) selesai:

- Guardrail `scripts/check_no_speculative_aliases.sh` lulus: tidak ada alias spekulatif di `lib/` dan `test/`.
- `KasSewaRepository` hanya mengekspos `hapusPembayaran(String)`; alias `hapusPembayaranById`/`deletePembayaran`/`removePembayaran` sudah dihapus (commit e46c6a0) dan tidak ada pemanggil.
- `flutter analyze`: No issues found.
- `flutter test`: All tests passed (27 tests).
- Pre-commit hook (`.githooks/pre-commit`) lulus penuh: alias check + `dart format` + analyze + test.

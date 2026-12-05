# 04: Hapus alias repository & verifikasi akhir

**What to build:** Alias `deletePembayaran` dan `removePembayaran` di `KasSewaRepository` dihapus. Seluruh pemanggil diperbarui ke `hapusPembayaran` bila ada (diprediksi tidak ada). Guardrail penuh dijalankan: `flutter analyze` bersih dan `flutter test` lulus.

**Blocked by:** 03 - Hapus alias parameter di KasSewaService

**Status:** ready-for-agent

- [ ] Tidak ada alias spekulatif tersisa di repository.
- [ ] Tidak ada pemanggil yang memakai alias.
- [ ] `flutter analyze` bersih.
- [ ] `flutter test` lulus penuh.

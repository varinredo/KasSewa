# 04: Hapus Bukti Foto bisa dibatalkan dan file yatim dibersihkan

**What to build:** The app owner can remove a photo while editing, cancel the edit, and still see the original photo on the saved record. After a successful save, only the removed files are deleted. Deleted Pembayaran, deleted Penyesuaian, and cancelled forms no longer leave photo files behind forever; a startup sweep removes unreferenced files and keeps every referenced one.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] `FotoBuktiField` no longer deletes a file when a photo is removed. It emits the updated list and the removed paths to the parent form.
- [x] Pembayaran and Servis forms keep the removed paths and delete them through the existing photo gateway only after the service save succeeds. A cancelled or failed save deletes nothing.
- [x] A pure sweep helper deletes files in the app's photo folder whose absolute path is not in the referenced set. It only touches that folder, resolves absolute paths, and does not follow symlinks.
- [x] The referenced set comes from `BackupData.buktiFoto`, which already aggregates Pembayaran, Penyesuaian, and Catatan Servis.
- [x] The app calls the sweep once during bootstrap, after a successful data read and before the first form can open.
- [x] `hapusPembayaran` and `hapusPenyesuaian` do not delete files. Their photos are removed by the next startup sweep.
- [x] Tests cover: remove + cancel calls no delete and the saved record still references the original path; remove + save deletes only the removed paths after success; the sweep removes an unreferenced file, keeps a referenced file, and ignores a file outside its folder.
- [x] `docs/canonical-api.md` is updated for `bersihkanTidakTerpakai`. `sh scripts/check.sh` passes.

## Canonical API
- Model: `BackupData.buktiFoto` is the referenced set; no model change.
- Repository: unchanged. `hapusPembayaran` and `hapusPenyesuaian` remain free of file I/O.
- Service: `hapusPembayaran` and `hapusPenyesuaian` keep their signatures and behavior; no photo deletion in the domain.
- Gateway: `FotoBuktiGateway` adds `bersihkanTidakTerpakai(Set<String>)`.

## Out of scope
- Restoring photos from an imported zip (ticket 03).
- Reminder scheduling (ticket 05).
- File store crash safety (ticket 01) and import validation (ticket 02).
- Photo compression, image formats, and folder layout changes.
- A user-facing storage manager or manual cleanup button.

## Comments
- 1907dc6 implement perbaikan audit

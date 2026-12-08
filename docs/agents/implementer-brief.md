# Implementer subagent brief

Brief standar untuk subagent yang mengerjakan satu ticket di worktree sendiri.

## Langkah

1. **Worktree + branch.** `tools.opencode.worktree_create({name})` mengembalikan worktree dalam keadaan detached HEAD. Langsung buat branch: `git switch -c <nama-branch>`.
2. **Dependensi.** `flutter pub get` di worktree (setiap worktree punya `.dart_tool` sendiri).
3. **Basis.** Pastikan branch berangkat dari integration branch: `git merge-base --is-ancestor <integration> HEAD`; jika gagal, `git reset --hard <integration>`.
4. **Baca kontrak.** Ticket di `.scratch/<spec>/issues/`, lalu `spec.md`, `AGENTS.md`, `CODING_STANDARDS.md`, `GLOSSARY.md`, `DESIGN.md` untuk aturan yang tersentuh, dan `docs/flutter-gotchas.md`.
5. **Skill.** Untuk app Flutter: `flutter-apply-architecture-best-practices`, lalu `tdd`.
6. **Implementasi.** Penuhi semua acceptance criteria; hormati bagian "Out of scope". Jangan edit file spec/ticket.
7. **Iterasi.** `dart format .` lalu `sh scripts/check.sh --fast` sambil mengerjakan. Jika beberapa agent berjalan paralel, jangan jalankan suite penuh berulang kali (lihat `docs/flutter-gotchas.md`).
8. **Gate.** Sebelum lapor selesai: `sh scripts/check.sh` penuh (bukan `--fast`) hijau.
9. **Sinkronisasi.** `git merge <integration>` di branch sendiri; selesaikan konflik dan pastikan gate tetap hijau.
10. **Commit.** Commit konvensional di branch sendiri. Jangan pernah push, jangan sentuh worktree lain.

## Kriteria selesai

- Semua acceptance criteria ticket tertutup test atau alasan eksplisit.
- `sh scripts/check.sh` penuh hijau di branch yang sudah di-merge dengan tip integration.
- Laporan: branch, path worktree, SHA commit, hasil `check.sh`, catatan/blocker.

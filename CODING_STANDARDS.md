# Coding Standards

Aturan di sini untuk judgement call yang tidak tertangkap analyzer/formatter/test.

- **Kosakata domain:** string UI, nama tipe, dan nama test pakai istilah `GLOSSARY.md`. Jangan pakai sinonim yang ditandai "Hindari" di glossary (contoh: "mingguan/minggu kalender" untuk Periode Sewa).
- **Seam domain:** logika bisnis di `lib/domain/` tetap pure Dart; akses waktu lewat `Clock`, akses data lewat `KasSewaRepository`. UI/platform sebagai adapter tipis.

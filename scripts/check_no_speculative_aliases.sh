#!/usr/bin/env sh
set -e

# Banned speculative alias identifiers (see docs/canonical-api.md).
PATTERN='\b(tanggalPembayaran|nominalBayar|nominalPembayaran|jumlahBayar|alokasis|daftarAlokasi|allocations|daftarAlokasis|hapusPembayaranById|deletePembayaran|removePembayaran|jumlahTeralokasi|jumlahBelumDialokasikan|buatPembayaran|simpanPembayaranService|tambahPembayaran|rekamPembayaran|ubahPembayaran|perbaruiPembayaran|updatePembayaran|lengkapiAlokasi|alokasiSisa|alokasikanSisaPembayaran|lengkapiAlokasiSisa|catatPenyesuaian|buatPenyesuaian|ubahPenyesuaian|perbaruiPenyesuaian|updatePenyesuaian|hapusPenyesuaianById|JenisPenyesuaian|nonaktifkanPerjanjian|tandaiNonaktif|akhiriPerjanjian|akhiriPerjanjianSewa|ubahTarifPerjanjian|ubahTarifPerjanjianSewa|ubahTarifPerPeriode|aturTarifBaru|gantiTarif|setTarifBaru|tanggalSelesai|endDate|tanggalBerakhirPerjanjian|tanggalSelesaiPerjanjian|berlakuMulai|tanggalEfektif|effectiveDate|mulaiBerlaku|tanggalBerlakuTarif|tanggalMulaiBerlaku|tanggalBerlakuTarifBaru|eksporData|exportBackup|buatBackup|ambilDataBackup|imporData|importBackup|pulihkanBackup|restoreBackup|pulihkanData|ambilSemuaData)\b'

if grep -RInE "$PATTERN" lib/ test/ ; then
  echo "Speculative alias identifier found (see docs/canonical-api.md)."
  exit 1
fi

# Standalone alias params as named arguments / parameters: `tanggal:` / `jumlah:` / `reason:` / `note:` / `berlaku:`.
# `jenis` is not listed: it is a canonical field of `CatatanServis` (docs/canonical-api.md).
if grep -RInE '\b(tanggal|jumlah|reason|note|berlaku):' lib/ test/ ; then
  echo "Speculative alias named argument found."
  exit 1
fi

# Domain services must not override noSuchMethod (canonical API, no catch-all).
if grep -RIn 'noSuchMethod' lib/domain/services/ ; then
  echo "noSuchMethod override found in domain services (see CODING_STANDARDS.md)."
  exit 1
fi

# Repository boundary must stay typed (no dynamic).
if grep -RInE 'dynamic' lib/domain/repositories/ ; then
  echo "Untyped repository boundary found."
  exit 1
fi

# Speculative type aliases (typedef X = Y) are not allowed unless listed
# in the Canonical API (see CODING_STANDARDS.md).
if grep -RInE 'typedef[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=' lib/ test/ ; then
  echo "Speculative type alias found (see CODING_STANDARDS.md)."
  exit 1
fi

echo "No speculative aliases found."
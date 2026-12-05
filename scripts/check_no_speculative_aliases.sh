#!/usr/bin/env sh
set -e

# Banned speculative alias identifiers (see docs/canonical-api.md).
PATTERN='\b(tanggalPembayaran|nominalBayar|nominalPembayaran|jumlahBayar|alokasis|daftarAlokasi|allocations|daftarAlokasis|hapusPembayaranById|deletePembayaran|removePembayaran|jumlahTeralokasi|jumlahBelumDialokasikan|buatPembayaran|simpanPembayaranService|tambahPembayaran|rekamPembayaran|ubahPembayaran|perbaruiPembayaran|updatePembayaran|lengkapiAlokasi|alokasiSisa|alokasikanSisaPembayaran|lengkapiAlokasiSisa|catatPenyesuaian|buatPenyesuaian|ubahPenyesuaian|perbaruiPenyesuaian|updatePenyesuaian|hapusPenyesuaianById|JenisPenyesuaian)\b'

if grep -RInE "$PATTERN" lib/ test/ ; then
  echo "Speculative alias identifier found (see docs/canonical-api.md)."
  exit 1
fi

# Standalone alias params as named arguments / parameters: `tanggal:` / `jumlah:` / `jenis:` / `reason:` / `note:`
if grep -RInE '\b(tanggal|jumlah|jenis|reason|note):' lib/ test/ ; then
  echo "Speculative alias named argument found."
  exit 1
fi

# Repository boundary must stay typed (no dynamic).
if grep -RInE 'dynamic' lib/domain/repositories/ ; then
  echo "Untyped repository boundary found."
  exit 1
fi

echo "No speculative aliases found."
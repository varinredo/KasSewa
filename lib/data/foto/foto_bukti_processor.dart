import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Sisi terpanjang foto bukti setelah diproses (DESIGN.md §4.1).
const int sisiMaksimalFotoBukti = 1600;

/// Kualitas JPEG foto bukti (DESIGN.md §4.1).
const int kualitasJpegFotoBukti = 80;

/// Memproses foto bukti: bakar orientasi EXIF, resize sisi terpanjang ke
/// [sisiMaksimalFotoBukti], encode JPEG [kualitasJpegFotoBukti], lalu buang
/// EXIF. Mengembalikan null bila [input] bukan gambar yang dikenali.
Uint8List? prosesFotoBukti(Uint8List input) {
  final decoded = img.decodeImage(input);
  if (decoded == null) return null;

  final oriented = img.bakeOrientation(decoded);
  final resized = _resize(oriented);
  // JPEG encoder menulis APP1 hanya bila EXIF tidak kosong; set kosong
  // memastikan metadata kamera/GPS tidak ikut tersimpan.
  resized.exif = img.ExifData();

  return Uint8List.fromList(
    img.encodeJpg(resized, quality: kualitasJpegFotoBukti),
  );
}

img.Image _resize(img.Image image) {
  final terpanjang = image.width > image.height ? image.width : image.height;
  if (terpanjang <= sisiMaksimalFotoBukti) return image;
  if (image.width >= image.height) {
    return img.copyResize(
      image,
      width: sisiMaksimalFotoBukti,
      interpolation: img.Interpolation.average,
    );
  }
  return img.copyResize(
    image,
    height: sisiMaksimalFotoBukti,
    interpolation: img.Interpolation.average,
  );
}

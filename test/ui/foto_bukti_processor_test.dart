import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:kassewa/data/foto/foto_bukti_processor.dart';

void main() {
  test('resize sisi terpanjang ke 1600 px tanpa memperbesar', () {
    final besar = img.Image(width: 2000, height: 1000);
    img.fill(besar, color: img.ColorRgb8(10, 20, 30));
    final hasilBesar = prosesFotoBukti(
      Uint8List.fromList(img.encodeJpg(besar)),
    );
    expect(hasilBesar, isNotNull);
    final decodedBesar = img.decodeJpg(hasilBesar!)!;
    expect(decodedBesar.width, 1600);
    expect(decodedBesar.height, 800);

    final kecil = img.Image(width: 800, height: 400);
    img.fill(kecil, color: img.ColorRgb8(10, 20, 30));
    final hasilKecil = prosesFotoBukti(
      Uint8List.fromList(img.encodeJpg(kecil)),
    );
    final decodedKecil = img.decodeJpg(hasilKecil!)!;
    expect(decodedKecil.width, 800);
    expect(decodedKecil.height, 400);
  });

  test('EXIF dibuang dari hasil JPEG', () {
    final sumber = img.Image(width: 300, height: 200);
    img.fill(sumber, color: img.ColorRgb8(1, 2, 3));
    sumber.exif['ifd0'][0x010F] = img.IfdValueAscii('KameraUji');
    final masukan = Uint8List.fromList(img.encodeJpg(sumber));
    expect(img.decodeJpg(masukan)!.exif.isEmpty, isFalse);

    final hasil = prosesFotoBukti(masukan);

    expect(hasil, isNotNull);
    expect(img.decodeJpg(hasil!)!.exif.isEmpty, isTrue);
  });

  test('orientasi EXIF dibakar sebelum EXIF dibuang', () {
    final sumber = img.Image(width: 300, height: 200);
    img.fill(sumber, color: img.ColorRgb8(1, 2, 3));
    sumber.exif['ifd0'][0x0112] = img.IfdValueShort(6);
    final masukan = Uint8List.fromList(img.encodeJpg(sumber));

    final hasil = prosesFotoBukti(masukan);

    final decoded = img.decodeJpg(hasil!)!;
    expect(decoded.width, 200);
    expect(decoded.height, 300);
    expect(decoded.exif.isEmpty, isTrue);
  });

  test('input yang bukan gambar mengembalikan null', () {
    expect(prosesFotoBukti(Uint8List.fromList([1, 2, 3])), isNull);
  });
}

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Verifikasi aset brand & ikon aplikasi (DESIGN.md AST-01–AST-07):
/// adaptive icon Android dengan layer monochrome, foreground di safe zone,
/// tanpa logo Flutter.
void main() {
  const densitas = <String, double>{
    'mdpi': 1,
    'hdpi': 1.5,
    'xhdpi': 2,
    'xxhdpi': 3,
    'xxxhdpi': 4,
  };

  img.Image bacaPng(String path) {
    final bytes = File(path).readAsBytesSync();
    final image = img.decodePng(bytes);
    expect(image, isNotNull);
    return image!;
  }

  test(
    'adaptive icon memakai background solid, foreground, dan monochrome',
    () {
      final xml = File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      ).readAsStringSync();

      expect(
        xml,
        contains(
          '<background android:drawable="@color/ic_launcher_background"',
        ),
      );
      expect(
        xml,
        contains(
          '<foreground android:drawable="@mipmap/ic_launcher_foreground"',
        ),
      );
      expect(
        xml,
        contains(
          '<monochrome android:drawable="@mipmap/ic_launcher_monochrome"',
        ),
      );

      final colors = File('android/app/src/main/res/values/colors.xml')
          .readAsStringSync();
      expect(colors.toUpperCase(), contains('#006A60'));
    },
  );

  test('setiap densitas punya layer foreground dan monochrome 108dp', () {
    for (final entry in densitas.entries) {
      final skala = entry.value;
      for (final layer in ['foreground', 'monochrome']) {
        final path =
            'android/app/src/main/res/mipmap-${entry.key}/ic_launcher_$layer.png';
        final image = bacaPng(path);
        expect(image.width, (108 * skala).round());
        expect(image.height, (108 * skala).round());
      }

      final legacy = bacaPng(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      );
      expect(legacy.width, (48 * skala).round());
      expect(legacy.height, (48 * skala).round());
    }
  });

  test('layer monochrome satu warna tanpa fill bertumpuk (AST-07)', () {
    for (final densitasName in densitas.keys) {
      final image = bacaPng(
        'android/app/src/main/res/mipmap-$densitasName/ic_launcher_monochrome.png',
      );
      final warna = <int>{};
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final px = image.getPixel(x, y);
          if (px.a > 0) {
            warna.add(
              (px.r.toInt() << 16) | (px.g.toInt() << 8) | px.b.toInt(),
            );
          }
        }
      }
      expect(warna, hasLength(1));
      expect(warna.single, 0xFFFFFF);
    }
  });

  test('foreground berada di dalam safe zone 66/108 (AST-02)', () {
    for (final entry in densitas.entries) {
      final path =
          'android/app/src/main/res/mipmap-${entry.key}/ic_launcher_foreground.png';
      final image = bacaPng(path);
      final size = image.width;
      final safe = size * 66 / 108;
      // Toleransi 2% untuk stroke anti-alias di tepi glyph.
      final toleransi = size * 0.02;

      var minX = size, minY = size, maxX = 0, maxY = 0;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          if (image.getPixel(x, y).a > 16) {
            minX = math.min(minX, x);
            minY = math.min(minY, y);
            maxX = math.max(maxX, x);
            maxY = math.max(maxY, y);
          }
        }
      }

      final lebar = maxX - minX;
      final tinggi = maxY - minY;
      expect(lebar, lessThanOrEqualTo(safe + toleransi));
      expect(tinggi, lessThanOrEqualTo(safe + toleransi));
      expect((minX + maxX) / 2, closeTo(size / 2, toleransi));
      expect((minY + maxY) / 2, closeTo(size / 2, toleransi));
    }
  });

  test(
    'ikon legacy memakai bidang teal, bukan logo Flutter (AST-01/AST-03)',
    () {
      const teal = (0, 106, 96);
      for (final densitasName in densitas.keys) {
        final image = bacaPng(
          'android/app/src/main/res/mipmap-$densitasName/ic_launcher.png',
        );
        final hitung = <int, int>{};
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            final px = image.getPixel(x, y);
            if (px.a == 0) continue;
            final key =
                (px.r.toInt() << 16) | (px.g.toInt() << 8) | px.b.toInt();
            hitung[key] = (hitung[key] ?? 0) + 1;
          }
        }
        final dominan = hitung.entries.reduce(
          (a, b) => a.value >= b.value ? a : b,
        );
        final merah = (dominan.key >> 16) & 0xFF;
        final hijau = (dominan.key >> 8) & 0xFF;
        final biru = dominan.key & 0xFF;
        expect((merah, hijau, biru), teal);
      }
    },
  );

  test('aset sumber brand lengkap dan tanpa teks (AST-04/AST-06)', () {
    for (final nama in [
      'app_icon.svg',
      'app_icon.png',
      'app_icon_foreground.svg',
      'app_icon_foreground.png',
      'app_icon_monochrome.svg',
      'app_icon_monochrome.png',
    ]) {
      expect(File('assets/branding/$nama').existsSync(), isTrue);
    }
    for (final nama in [
      'app_icon.svg',
      'app_icon_foreground.svg',
      'app_icon_monochrome.svg',
    ]) {
      final svg = File('assets/branding/$nama').readAsStringSync();
      expect(svg.toLowerCase(), isNot(contains('<text')));
    }
    final lisensi = File('assets/branding/LICENSES.md').readAsStringSync();
    expect(lisensi, isNotEmpty);
    expect(lisensi.toLowerCase(), contains('lucide'));
  });

  test('tidak ada logo Flutter di launcher, splash, atau aset brand', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));

    for (final path in [
      'android/app/src/main/res/drawable/launch_background.xml',
      'android/app/src/main/res/drawable-v21/launch_background.xml',
    ]) {
      expect(
        File(path).readAsStringSync().toLowerCase(),
        isNot(contains('flutter')),
      );
    }

    final aset = Directory('assets/branding')
        .listSync()
        .whereType<File>()
        .map((file) => file.path.toLowerCase());
    expect(aset.where((path) => path.contains('flutter')), isEmpty);
  });
}

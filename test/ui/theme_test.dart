import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/app.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';
import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/ui/core/tokens.dart';

import '../helpers/fakes.dart';

const _warnaTerang = <String, Color>{
  'primary': Color(0xFF006A60),
  'onPrimary': Color(0xFFFFFFFF),
  'primaryContainer': Color(0xFF9FF2E4),
  'onPrimaryContainer': Color(0xFF00201C),
  'tertiary': Color(0xFF456179),
  'tertiaryContainer': Color(0xFFC8E6FF),
  'error': Color(0xFFBA1A1A),
  'errorContainer': Color(0xFFFFDAD6),
  'surface': Color(0xFFF5FAF7),
  'surfaceContainerLowest': Color(0xFFFFFFFF),
  'surfaceContainerLow': Color(0xFFFFFFFF),
  'surfaceContainer': Color(0xFFEFF5F1),
  'surfaceContainerHigh': Color(0xFFE9EFEB),
  'surfaceContainerHighest': Color(0xFFDEE4E0),
  'onSurface': Color(0xFF171D1B),
  'onSurfaceVariant': Color(0xFF3F4946),
  'outline': Color(0xFF6F7975),
  'outlineVariant': Color(0xFFBEC9C5),
  'inverseSurface': Color(0xFF2B3230),
  'onInverseSurface': Color(0xFFECF2EE),
};

const _warnaGelap = <String, Color>{
  'primary': Color(0xFF4FD8C4),
  'onPrimary': Color(0xFF003731),
  'primaryContainer': Color(0xFF005048),
  'onPrimaryContainer': Color(0xFF9FF2E4),
  'tertiary': Color(0xFFADCAE6),
  'tertiaryContainer': Color(0xFF294B61),
  'error': Color(0xFFFFB4AB),
  'errorContainer': Color(0xFF93000A),
  'surface': Color(0xFF0E1513),
  'surfaceContainerLowest': Color(0xFF090F0D),
  'surfaceContainerLow': Color(0xFF171D1B),
  'surfaceContainer': Color(0xFF1A211F),
  'surfaceContainerHigh': Color(0xFF252B29),
  'surfaceContainerHighest': Color(0xFF303734),
  'onSurface': Color(0xFFDEE4E0),
  'onSurfaceVariant': Color(0xFFBEC9C5),
  'outline': Color(0xFF89938F),
  'outlineVariant': Color(0xFF3F4946),
  'inverseSurface': Color(0xFFDEE4E0),
  'onInverseSurface': Color(0xFF2B3230),
};

const _peranWarnaTabel = <String>{
  'primary',
  'onPrimary',
  'primaryContainer',
  'onPrimaryContainer',
  'tertiary',
  'tertiaryContainer',
  'error',
  'errorContainer',
  'surface',
  'surfaceContainerLowest',
  'surfaceContainerLow',
  'surfaceContainer',
  'surfaceContainerHigh',
  'surfaceContainerHighest',
  'onSurface',
  'onSurfaceVariant',
  'outline',
  'outlineVariant',
  'inverseSurface',
  'onInverseSurface',
};

void main() {
  group('skema warna §3.1', () {
    test('light di-generate dari seed teal lalu ditimpa tabel', () {
      final scheme = KasSewaTheme.light.colorScheme;
      final generated = ColorScheme.fromSeed(
        seedColor: KasSewaTheme.seed,
        brightness: Brightness.light,
      );

      expect(scheme.brightness, Brightness.light);
      _warnaTerang.forEach((nama, warna) {
        expect(_peranWarna(scheme, nama), warna);
      });
      expect(scheme.secondary, generated.secondary);
      expect(KasSewaTheme.light.scaffoldBackgroundColor, scheme.surface);
    });

    test('dark di-generate dari seed teal lalu ditimpa tabel', () {
      final scheme = KasSewaTheme.dark.colorScheme;
      final generated = ColorScheme.fromSeed(
        seedColor: KasSewaTheme.seed,
        brightness: Brightness.dark,
      );

      expect(scheme.brightness, Brightness.dark);
      _warnaGelap.forEach((nama, warna) {
        expect(_peranWarna(scheme, nama), warna);
      });
      expect(scheme.secondary, generated.secondary);
      expect(KasSewaTheme.dark.scaffoldBackgroundColor, scheme.surface);
    });
  });

  group('tipografi §3.2', () {
    for (final (nama, theme) in [
      ('light', KasSewaTheme.light),
      ('dark', KasSewaTheme.dark),
    ]) {
      test('$nama hanya Manrope, empat ukuran, dua weight', () {
        final text = theme.textTheme;
        for (final style in _semuaStyle(text)) {
          expect(style.fontFamily, 'Manrope');
          expect(style.fontSize, isIn(const [28.0, 16.0, 14.0, 11.0]));
          expect(style.fontWeight, isIn([FontWeight.w400, FontWeight.w600]));
        }

        expect(text.headlineMedium!.fontSize, 28);
        expect(text.headlineMedium!.fontWeight, FontWeight.w600);
        expect(text.titleMedium!.fontSize, 16);
        expect(text.titleMedium!.fontWeight, FontWeight.w600);
        expect(text.bodyMedium!.fontSize, 14);
        expect(text.bodyMedium!.fontWeight, FontWeight.w400);
        expect(text.labelSmall!.fontSize, 11);
        expect(text.labelSmall!.fontWeight, FontWeight.w600);
      });
    }

    test('hero memakai tabular figures untuk MoneyText', () {
      expect(
        KasSewaTheme.light.textTheme.headlineMedium!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });
  });

  group('pemetaan komponen §3.2', () {
    final theme = KasSewaTheme.light;
    final scheme = theme.colorScheme;
    final text = theme.textTheme;

    test('AppBar memakai titleMedium w600', () {
      expect(theme.appBarTheme.titleTextStyle?.fontSize, 16);
      expect(theme.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w600);
      expect(theme.appBarTheme.titleTextStyle?.color, scheme.onSurface);
    });

    test('tombol memakai bodyMedium w600', () {
      for (final style in [
        theme.filledButtonTheme.style,
        theme.elevatedButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
      ]) {
        final teks = style!.textStyle!.resolve(<WidgetState>{});
        expect(teks?.fontSize, 14);
        expect(teks?.fontWeight, FontWeight.w600);
      }
    });

    test('NavigationBar memakai labelSmall w600 untuk dua state', () {
      final label = theme.navigationBarTheme.labelTextStyle!;
      for (final states in [
        <WidgetState>{},
        {WidgetState.selected},
      ]) {
        final teks = label.resolve(states);
        expect(teks?.fontSize, 11);
        expect(teks?.fontWeight, FontWeight.w600);
      }
      expect(label.resolve(<WidgetState>{})?.color, scheme.onSurfaceVariant);
      expect(label.resolve({WidgetState.selected})?.color, scheme.onSurface);
    });

    test('input memakai permukaan input dan radius input', () {
      final input = theme.inputDecorationTheme;
      expect(input.filled, isTrue);
      expect(input.fillColor, scheme.surfaceContainerLowest);
      expect(
        (input.border! as OutlineInputBorder).borderRadius,
        BorderRadius.circular(AppRadius.input),
      );
    });

    test('dialog memakai titleMedium w600 di atas surfaceContainerHigh', () {
      expect(theme.dialogTheme.backgroundColor, scheme.surfaceContainerHigh);
      expect(theme.dialogTheme.titleTextStyle?.fontSize, 16);
      expect(theme.dialogTheme.titleTextStyle?.fontWeight, FontWeight.w600);
    });

    test('chip memakai labelSmall w600', () {
      expect(theme.chipTheme.labelStyle?.fontSize, 11);
      expect(theme.chipTheme.labelStyle?.fontWeight, FontWeight.w600);
      expect(theme.chipTheme.shape, isA<StadiumBorder>());
    });

    test('hero MoneyText adalah headlineMedium w600', () {
      expect(text.headlineMedium!.fontWeight, FontWeight.w600);
      expect(text.headlineMedium!.fontSize, 28);
    });
  });

  group('radius dan elevasi §3.4', () {
    final theme = KasSewaTheme.light;

    test('AppRadius.control = 4', () {
      expect(AppRadius.control, 4);
    });

    test('kartu 12 elevasi 1', () {
      expect(_radius(theme.cardTheme.shape), AppRadius.card);
      expect(theme.cardTheme.elevation, 1);
    });

    test('dialog, sheet, dan picker 16', () {
      expect(_radius(theme.dialogTheme.shape), AppRadius.dialog);
      expect(_radius(theme.bottomSheetTheme.shape), AppRadius.dialog);
      expect(_radius(theme.datePickerTheme.shape), AppRadius.dialog);
    });

    test('tombol 12 elevasi 0', () {
      for (final style in [
        theme.filledButtonTheme.style,
        theme.elevatedButtonTheme.style,
        theme.outlinedButtonTheme.style,
      ]) {
        expect(
          _radius(style!.shape!.resolve(<WidgetState>{})),
          AppRadius.button,
        );
      }
      expect(
        theme.filledButtonTheme.style!.elevation?.resolve(<WidgetState>{}),
        0,
      );
    });

    test('FAB 12 elevasi 2', () {
      expect(_radius(theme.floatingActionButtonTheme.shape), AppRadius.button);
      expect(theme.floatingActionButtonTheme.elevation, 2);
    });

    test('input 12 tanpa elevasi', () {
      expect(
        (theme.inputDecorationTheme.border! as OutlineInputBorder)
            .borderRadius
            .topLeft
            .x,
        AppRadius.input,
      );
    });

    test('chip dan indikator NavigationBar berbentuk pill', () {
      expect(theme.chipTheme.shape, isA<StadiumBorder>());
      expect(theme.navigationBarTheme.indicatorShape, isA<StadiumBorder>());
      expect(theme.chipTheme.elevation, 0);
    });

    test('SnackBar 12 elevasi 0', () {
      expect(_radius(theme.snackBarTheme.shape), AppRadius.button);
      expect(theme.snackBarTheme.elevation, 0);
    });

    test('Checkbox 4', () {
      expect(_radius(theme.checkboxTheme.shape), AppRadius.control);
    });
  });

  group('kontras A11Y-05', () {
    for (final (nama, theme) in [
      ('light', KasSewaTheme.light),
      ('dark', KasSewaTheme.dark),
    ]) {
      test('$nama: pasangan teks utama minimal 4.5:1', () {
        const pasangan = [
          ('onSurface', 'surface'),
          ('onSurface', 'surfaceContainerLow'),
          ('onSurfaceVariant', 'surface'),
          ('onSurfaceVariant', 'surfaceContainerLow'),
          ('primary', 'surface'),
          ('onPrimary', 'primary'),
          ('onPrimaryContainer', 'primaryContainer'),
          ('tertiary', 'surface'),
          ('error', 'surface'),
          ('onInverseSurface', 'inverseSurface'),
        ];
        for (final (depan, belakang) in pasangan) {
          final rasio = _kontras(
            _peranWarna(theme.colorScheme, depan),
            _peranWarna(theme.colorScheme, belakang),
          );
          expect(rasio, greaterThanOrEqualTo(4.5));
        }
      });
    }
  });

  group('larangan style mentah', () {
    test('tidak ada warna mentah di luar app_theme', () {
      _harapkanTidakAda(
        RegExp(r'Colors\.|Color\(0x|Color\.fromARGB|Color\.fromRGBO'),
        kecualikanAppTheme: true,
      );
    });

    test('tidak ada fontFamily di luar app_theme', () {
      _harapkanTidakAda(RegExp('fontFamily'), kecualikanAppTheme: true);
    });

    test('tidak ada fontSize manual', () {
      _harapkanTidakAda(RegExp('fontSize:'));
    });

    test('tidak ada role teks di luar empat role', () {
      _harapkanTidakAda(
        RegExp(
          r'textTheme\.(displayLarge|displayMedium|displaySmall|headlineLarge|'
          r'headlineSmall|titleLarge|titleSmall|bodyLarge|bodySmall|'
          r'labelLarge|labelMedium)',
        ),
      );
    });

    test('tidak ada weight di luar w400 dan w600', () {
      _harapkanTidakAda(
        RegExp(r'FontWeight\.(w100|w200|w300|w500|w700|w800|w900|bold)'),
      );
    });

    test('tidak ada radius mentah di luar app_theme dan tokens', () {
      _harapkanTidakAda(
        RegExp(r'BorderRadius\.circular\([0-9]|Radius\.circular\([0-9]'),
        kecualikanAppTheme: true,
        kecualikanTokens: true,
      );
    });

    test('tidak ada TextStyle mentah dengan argumen bernama', () {
      _harapkanTidakAda(
        RegExp(r'TextStyle\(\s*[a-zA-Z_]+:'),
        kecualikanAppTheme: true,
        kecualikanTokens: true,
      );
    });

    test('COL-10: hanya peran warna tabel §3.1', () {
      final pelanggaran = <String>[];
      for (final file in _fileUi()) {
        if (file.path.endsWith('app_theme.dart')) continue;
        final isi = file.readAsStringSync();
        for (final match in RegExp(
          r'\b(?:colorScheme|scheme)\.([a-zA-Z][a-zA-Z0-9]*)',
        ).allMatches(isi)) {
          final peran = match.group(1)!;
          if (!_peranWarnaTabel.contains(peran)) {
            pelanggaran.add('${file.path}:$peran');
          }
        }
      }
      expect(pelanggaran, isEmpty);
    });
  });

  group('mode tema mengikuti sistem', () {
    testWidgets('mengikuti mode gelap dari sistem', (tester) async {
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );

      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );

      await tester.pumpWidget(KasSewaApp(service: service));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      expect(app.darkTheme, isNotNull);

      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('mengikuti mode terang dari sistem', (tester) async {
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.light;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );

      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );

      await tester.pumpWidget(KasSewaApp(service: service));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.light);
    });
  });
}

Color _peranWarna(ColorScheme scheme, String nama) => switch (nama) {
  'primary' => scheme.primary,
  'onPrimary' => scheme.onPrimary,
  'primaryContainer' => scheme.primaryContainer,
  'onPrimaryContainer' => scheme.onPrimaryContainer,
  'tertiary' => scheme.tertiary,
  'tertiaryContainer' => scheme.tertiaryContainer,
  'error' => scheme.error,
  'errorContainer' => scheme.errorContainer,
  'surface' => scheme.surface,
  'surfaceContainerLowest' => scheme.surfaceContainerLowest,
  'surfaceContainerLow' => scheme.surfaceContainerLow,
  'surfaceContainer' => scheme.surfaceContainer,
  'surfaceContainerHigh' => scheme.surfaceContainerHigh,
  'surfaceContainerHighest' => scheme.surfaceContainerHighest,
  'onSurface' => scheme.onSurface,
  'onSurfaceVariant' => scheme.onSurfaceVariant,
  'outline' => scheme.outline,
  'outlineVariant' => scheme.outlineVariant,
  'inverseSurface' => scheme.inverseSurface,
  'onInverseSurface' => scheme.onInverseSurface,
  _ => throw ArgumentError('Peran warna tidak dikenal: $nama'),
};

Iterable<TextStyle> _semuaStyle(TextTheme text) sync* {
  final semua = <TextStyle?>[
    text.displayLarge,
    text.displayMedium,
    text.displaySmall,
    text.headlineLarge,
    text.headlineMedium,
    text.headlineSmall,
    text.titleLarge,
    text.titleMedium,
    text.titleSmall,
    text.bodyLarge,
    text.bodyMedium,
    text.bodySmall,
    text.labelLarge,
    text.labelMedium,
    text.labelSmall,
  ];
  for (final style in semua) {
    expect(style, isNotNull);
    yield style!;
  }
}

double? _radius(ShapeBorder? shape) {
  if (shape is RoundedRectangleBorder) {
    final radius = shape.borderRadius;
    if (radius is BorderRadius) return radius.topLeft.x;
  }
  return null;
}

double _kontras(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final terang = la > lb ? la : lb;
  final gelap = la > lb ? lb : la;
  return (terang + 0.05) / (gelap + 0.05);
}

List<File> _fileUi() {
  final files = <File>[];
  final root = Directory('lib/ui');
  for (final entity in root.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      files.add(entity);
    }
  }
  files.sort((a, b) => a.path.compareTo(b.path));
  return files;
}

Iterable<String> _pelanggaran(
  RegExp pola, {
  bool kecualikanAppTheme = false,
  bool kecualikanTokens = false,
}) sync* {
  for (final file in _fileUi()) {
    final path = file.path;
    if (kecualikanAppTheme && path.endsWith('app_theme.dart')) continue;
    if (kecualikanTokens && path.endsWith('tokens.dart')) continue;
    final isi = file.readAsStringSync();
    for (final match in pola.allMatches(isi)) {
      final baris = '\n'.allMatches(isi.substring(0, match.start)).length + 1;
      yield '$path:$baris: ${match.group(0)}';
    }
  }
}

void _harapkanTidakAda(
  RegExp pola, {
  bool kecualikanAppTheme = false,
  bool kecualikanTokens = false,
}) {
  expect(
    _pelanggaran(
      pola,
      kecualikanAppTheme: kecualikanAppTheme,
      kecualikanTokens: kecualikanTokens,
    ).toList(),
    isEmpty,
  );
}

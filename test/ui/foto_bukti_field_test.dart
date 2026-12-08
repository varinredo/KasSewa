import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'package:kassewa/ui/core/app_theme.dart';
import 'package:kassewa/domain/services/foto_bukti_gateway.dart';
import 'package:kassewa/ui/core/widgets/foto_bukti_field.dart';

class _FakeFotoBuktiGateway implements FotoBuktiGateway {
  final List<SumberFoto> diambil = [];
  final List<String> dihapus = [];
  String? hasil;
  Object? error;

  @override
  Future<String?> ambil(SumberFoto sumber) async {
    diambil.add(sumber);
    if (error != null) throw error!;
    return hasil;
  }

  @override
  Future<void> hapus(String path) async {
    if (error != null) throw error!;
    dihapus.add(path);
  }

  @override
  Future<void> bersihkanTidakTerpakai(Set<String> referenced) async {}
}

Directory _dirSementara() {
  final dir = Directory.systemTemp.createTempSync('foto_bukti_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

String _tulisFoto(Directory dir, String nama) {
  final file = File('${dir.path}/$nama');
  file.writeAsBytesSync(img.encodePng(img.Image(width: 8, height: 8)));
  return file.path;
}

Widget _app({
  required _FakeFotoBuktiGateway gateway,
  required List<String> fotos,
  required ValueChanged<List<String>> onChanged,
  bool enabled = true,
}) {
  return MaterialApp(
    theme: KasSewaTheme.light,
    home: Scaffold(
      body: FotoBuktiField(
        fotos: fotos,
        gateway: gateway,
        enabled: enabled,
        onChanged: onChanged,
      ),
    ),
  );
}

void main() {
  testWidgets('FotoBuktiField kosong menampilkan tombol Tambah foto', (
    WidgetTester tester,
  ) async {
    final gateway = _FakeFotoBuktiGateway();
    await tester.pumpWidget(
      _app(gateway: gateway, fotos: const [], onChanged: (_) {}),
    );

    expect(find.text('Tambah foto'), findsOneWidget);
    expect(find.byTooltip('Hapus foto 1'), findsNothing);
  });

  testWidgets('menambah foto lewat galeri memanggil gateway dan onChanged', (
    WidgetTester tester,
  ) async {
    final dir = _dirSementara();
    final path = _tulisFoto(dir, 'a.png');
    final gateway = _FakeFotoBuktiGateway()..hasil = path;
    List<String>? tersimpan;
    await tester.pumpWidget(
      _app(
        gateway: gateway,
        fotos: const [],
        onChanged: (value) => tersimpan = value,
      ),
    );

    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    expect(find.text('Kamera'), findsOneWidget);
    expect(find.text('Galeri'), findsOneWidget);

    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();

    expect(gateway.diambil, [SumberFoto.galeri]);
    expect(tersimpan, [path]);
    expect(find.byTooltip('Hapus foto 1'), findsOneWidget);
  });

  testWidgets('menambah foto lewat kamera memakai sumber kamera', (
    WidgetTester tester,
  ) async {
    final dir = _dirSementara();
    final gateway = _FakeFotoBuktiGateway()..hasil = _tulisFoto(dir, 'a.png');
    await tester.pumpWidget(
      _app(gateway: gateway, fotos: const [], onChanged: (_) {}),
    );

    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kamera'));
    await tester.pumpAndSettle();

    expect(gateway.diambil, [SumberFoto.kamera]);
  });

  testWidgets('thumbnail berukuran 64 dan bisa dihapus sebelum simpan', (
    WidgetTester tester,
  ) async {
    final dir = _dirSementara();
    final path = _tulisFoto(dir, 'a.png');
    final gateway = _FakeFotoBuktiGateway();
    List<String>? tersimpan;
    await tester.pumpWidget(
      _app(
        gateway: gateway,
        fotos: [path],
        onChanged: (value) => tersimpan = value,
      ),
    );

    expect(tester.getSize(find.byType(Image).first), const Size(64, 64));

    await tester.tap(find.byTooltip('Hapus foto 1'));
    await tester.pumpAndSettle();

    expect(gateway.dihapus, isEmpty);
    expect(tersimpan, isEmpty);
    expect(find.byTooltip('Hapus foto 1'), findsNothing);
  });

  testWidgets('maksimal tiga foto: tombol tambah nonaktif saat penuh', (
    WidgetTester tester,
  ) async {
    final dir = _dirSementara();
    final fotos = [
      _tulisFoto(dir, 'a.png'),
      _tulisFoto(dir, 'b.png'),
      _tulisFoto(dir, 'c.png'),
    ];
    await tester.pumpWidget(
      _app(gateway: _FakeFotoBuktiGateway(), fotos: fotos, onChanged: (_) {}),
    );

    final tombol = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Tambah foto'),
    );
    expect(tombol.onPressed, isNull);
    expect(find.byTooltip('Hapus foto 3'), findsOneWidget);
  });

  testWidgets('disabled menonaktifkan tambah dan hapus foto', (
    WidgetTester tester,
  ) async {
    final dir = _dirSementara();
    final path = _tulisFoto(dir, 'a.png');
    await tester.pumpWidget(
      _app(
        gateway: _FakeFotoBuktiGateway(),
        fotos: [path],
        onChanged: (_) {},
        enabled: false,
      ),
    );

    final tambah = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Tambah foto'),
    );
    final hapus = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.close),
    );
    expect(tambah.onPressed, isNull);
    expect(hapus.onPressed, isNull);
  });

  testWidgets('error dari gateway ditampilkan inline', (
    WidgetTester tester,
  ) async {
    final gateway = _FakeFotoBuktiGateway()..error = Exception('gagal');
    await tester.pumpWidget(
      _app(gateway: gateway, fotos: const [], onChanged: (_) {}),
    );

    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal menambah foto. Coba lagi.'), findsOneWidget);
  });

  testWidgets('tombol tambah punya label aksesibilitas Tambah foto', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        gateway: _FakeFotoBuktiGateway(),
        fotos: const [],
        onChanged: (_) {},
      ),
    );

    expect(find.bySemanticsLabel('Tambah foto'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'thumbnail mengumumkan Foto bukti N dan Hapus foto N dengan target 48 (A11Y-15)',
    (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();
      final dir = _dirSementara();
      final path = _tulisFoto(dir, 'a.png');
      await tester.pumpWidget(
        _app(
          gateway: _FakeFotoBuktiGateway(),
          fotos: [path],
          onChanged: (_) {},
        ),
      );

      expect(find.bySemanticsLabel('Foto bukti 1'), findsOneWidget);
      expect(
        tester.getSemantics(find.widgetWithIcon(IconButton, Icons.close)),
        isSemantics(tooltip: 'Hapus foto 1', hasTapAction: true),
      );

      final hapus = tester.getSize(
        find.widgetWithIcon(IconButton, Icons.close),
      );
      expect(hapus.width, greaterThanOrEqualTo(48));
      expect(hapus.height, greaterThanOrEqualTo(48));
      semantics.dispose();
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/components/klapper_dialog.dart';
import 'package:klapper_mobile/design_system/components/klapper_sheet.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/gallery/klapper_gallery.dart';

/// GOLDEN PER KOMPONEN — DoD Fase 1: "jika seseorang (atau AI) mengubah
/// komponen dan tampilannya berubah, golden test gagal".
///
/// Daftarnya bukan tabel kedua: ini `klapperGallerySections`, daftar yang sama
/// yang dirender galeri. Case yang masuk galeri otomatis punya golden, case
/// yang dihapus otomatis kehilangan goldennya.
///
/// Referensi visual ditulis ulang dengan
/// `flutter test --update-goldens test/golden_components_test.dart`.
///
/// Font di golden adalah box-test font (tidak ada font nyata di lingkungan
/// test) sehingga glifnya blok lebar. Yang diuji bukan keindahan: yang diuji
/// perubahan piksel pada geometri, warna, dan tipografi.
final _goldenKey = UniqueKey();

const _modes = [('light', ThemeMode.light), ('dark', ThemeMode.dark)];

void main() {
  setUpAll(() {
    // Kursor teks berkedip dengan timer. Tanpa flag ini golden case berisi
    // TextField bergantung pada frame mana yang kebetulan menampilkan kursor.
    EditableText.debugDeterministicCursor = true;
  });

  for (final (namaMode, tema) in _modes) {
    testWidgets('setiap contoh punya golden · $namaMode', (tester) async {
      // Tinggi longgar: komponen setinggi kertas A4 tidak boleh terpotong
      // oleh tinggi viewport saat ditangkap.
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (var si = 0; si < klapperGallerySections.length; si++) {
        final section = klapperGallerySections[si];
        for (var ci = 0; ci < section.cases.length; ci++) {
          final item = section.cases[ci];
          // Caption adalah label pengembang dan sengaja tidak dibingkai —
          // ia bukan bagian yang dibandingkan.
          await tester.pumpWidget(_bingkai(item, tema));
          // Durasi tetap, bukan pumpAndSettle: skeleton dan tombol `busy`
          // beranimasi selamanya, dan fadenya harus jatuh di frame yang sama
          // di setiap jalan.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          await expectLater(
            find.byKey(_goldenKey),
            matchesGoldenFile(_namaGolden(si, ci, item, namaMode)),
          );
        }
      }
    });
  }

  // Transformasi §11 adalah perubahan tampilan, bukan hanya perubahan angka:
  // tabel kembali berkolom, duaUp jadi dua kolom, nav tetap lima tujuan.
  const seksiLebar = [
    'Tabel & paginasi (§6, §11)',
    'Kontrol teks (§6, §8.1)',
    'Pola navigasi (§7, ux.md §12)',
  ];

  for (final judul in seksiLebar) {
    final si = klapperGallerySections.indexWhere((s) => s.title == judul);
    testWidgets('contoh "$judul" di 700dp punya golden', (tester) async {
      expect(
        si,
        greaterThanOrEqualTo(0),
        reason: 'seksi hilang dari daftar contoh',
      );
      tester.view.physicalSize = const Size(700, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final section = klapperGallerySections[si];
      for (var ci = 0; ci < section.cases.length; ci++) {
        for (final (namaMode, tema) in _modes) {
          await tester.pumpWidget(_bingkai(section.cases[ci], tema));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          await expectLater(
            find.byKey(_goldenKey),
            matchesGoldenFile(
              _namaGolden(si, ci, section.cases[ci], namaMode, lebar: true),
            ),
          );
        }
      }
    });
  }

  // Permukaan modal tidak bisa dirender sendirian — ia lahir dari overlay.
  // Jadi golden-nya lewat galeri sungguhan dan meniru copy yang sudah ada di
  // daftar contoh, bukan salinan copy yang ditulis kedua kali di sini.
  for (final (tombol, jenis, julukan) in [
    ('Dialog', KlapperDialog, 'dialog'),
    ('Sheet', KlapperSheet, 'sheet'),
  ]) {
    for (final (namaMode, tema) in _modes) {
      testWidgets('$tombol terbuka · $namaMode', (tester) async {
        await bukaDanRekam(tester, tema, tombol);

        expect(find.byType(jenis), findsOneWidget);
        await expectLater(
          find.byType(jenis),
          matchesGoldenFile(
            'goldens/components/modal_${julukan}_$namaMode.png',
          ),
        );
      });
    }
  }

  for (final (label, julukan) in [
    ('Toast sukses', 'sukses'),
    ('Toast galat', 'galat'),
  ]) {
    for (final (namaMode, tema) in _modes) {
      testWidgets('$label tampil · $namaMode', (tester) async {
        await bukaDanRekam(tester, tema, label);

        expect(find.byType(SnackBar), findsOneWidget);
        await expectLater(
          find.byType(SnackBar),
          matchesGoldenFile('goldens/components/toast_$julukan-$namaMode.png'),
        );
      });
    }
  }
}

Widget _galeri(ThemeMode mode) => MaterialApp(
  theme: KlapperTheme.light(),
  darkTheme: KlapperTheme.dark(),
  themeMode: mode,
  home: const Scaffold(body: KlapperGallery()),
);

/// `03-01_terisi_390_light.png` — indeks dulu supaya nama tetap unik bila dua
/// caption mirip, slug kedua supaya kegagalan bisa dibaca tanpa membuka daftar.
String _namaGolden(
  int si,
  int ci,
  KlapperGalleryCase item,
  String mode, {
  bool lebar = false,
}) {
  final slug = _slug(item.caption);
  return 'goldens/components/'
      '${si.toString().padLeft(2, '0')}-${ci.toString().padLeft(2, '0')}'
      '${slug.isEmpty ? '' : '_$slug'}_${lebar ? 700 : 390}_$mode.png';
}

String _slug(String teks) => teks
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '')
    .split('-')
    .take(2)
    .join('-');

Widget _bingkai(KlapperGalleryCase item, ThemeMode mode) => MaterialApp(
  theme: KlapperTheme.light(),
  darkTheme: KlapperTheme.dark(),
  themeMode: mode,
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(KlapperSpacing.s24),
        child: RepaintBoundary(key: _goldenKey, child: item.child),
      ),
    ),
  ),
);

/// Gulir ListView sampai target muncul, lalu tarik ia benar-benar ke dalam
/// layar. `ListView` malas: teks bisa "sudah ditemukan" sementara kotaknya
/// masih di bawah viewport, dan tap di sana tidak mengenai apa pun.
Future<void> gulirSampai(WidgetTester tester, Finder target) async {
  final daftar = find.byType(ListView).first;
  for (var i = 0; i < 60; i++) {
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.pump();
      return;
    }
    await tester.drag(daftar, const Offset(0, -400));
    await tester.pump();
    await tester.pump();
  }
  fail('target tidak pernah muncul di galeri');
}

/// Frames tetap, bukan `pumpAndSettle`: galeri punya skeleton dan tombol
/// `busy` yang beranimasi selamanya, jadi settle akan timeout selalu —
/// bukan hanya ketika tapnya meleset.
Future<void> bukaDanRekam(
  WidgetTester tester,
  ThemeMode mode,
  String tombol,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_galeri(mode));
  await gulirSampai(tester, find.text(tombol));
  await tester.tap(find.text(tombol));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/gallery/klapper_gallery.dart';

/// GALERI — smoke test layout.
///
/// `ListView` hanya membangun yang terlihat, jadi contoh di bawah layar tidak
/// pernah dilayout kalau test berhenti di atas. Test ini menggulir sampai
/// seksi terakhir: overflow, constraint tak berhingga, dan teks yang keluar
/// dari kapalnya baru bisa terbukti tidak terjadi kalau benar-benar dirender.
///
/// Sengaja tidak ada `pumpAndSettle`: skeleton dan tombol `busy` beranimasi
/// terus, jadi settle tidak akan pernah selesai.
void main() {
  const seksiTerakhir = 'Pola navigasi (§7, ux.md §12)';

  Widget galeri(Brightness brightness) => MaterialApp(
    theme: KlapperTheme.light(),
    darkTheme: KlapperTheme.dark(),
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    home: const Scaffold(body: KlapperGallery()),
  );

  Future<void> gulirSampaiHabis(WidgetTester tester) async {
    final daftar = find.byType(ListView).first;
    for (var i = 0; i < 60; i++) {
      if (find.text(seksiTerakhir).evaluate().isNotEmpty) return;
      await tester.drag(daftar, const Offset(0, -400));
      await tester.pump();
      await tester.pump();
    }
    fail('galeri tidak pernah mencapai seksi terakhir');
  }

  for (final (lebar, tinggi, nama) in [
    (390.0, 844.0, 'ponsel'),
    (700.0, 900.0, 'tablet'),
    (1280.0, 900.0, 'lebar'),
  ]) {
    testWidgets('setiap contoh terrender di $nama, dua mode', (tester) async {
      await tester.binding.setSurfaceSize(Size(lebar, tinggi));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final mode in [Brightness.light, Brightness.dark]) {
        await tester.pumpWidget(galeri(mode));
        await tester.pump();
        await gulirSampaiHabis(tester);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('teks 200% tidak memecahkan galeri (DESIGN.md §11)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(galeri(Brightness.light));
    await tester.pump();
    await gulirSampaiHabis(tester);
    expect(tester.takeException(), isNull);
  });
}

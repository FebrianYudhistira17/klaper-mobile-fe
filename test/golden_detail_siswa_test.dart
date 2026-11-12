import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';

/// Golden test layar pilot — RESPONSIF §11 (edisi III.1, mobile-only):
/// tiga ambang × dua theme.
/// Jalankan `flutter test --update-goldens test/golden_detail_siswa_test.dart`
/// untuk menulis ulang referensi visual.
import 'support/penyedia_uji.dart';

void main() {
  for (final (mode, theme) in [
    ('light', ThemeMode.light),
    ('dark', ThemeMode.dark),
  ]) {
    for (final (tag, size) in [
      ('phone', const Size(390, 844)), // < 600 — satu kolom, sheet penuh
      ('tablet', const Size(700, 900)), // 600–839 — dua kolom, sheet 560
      (
        'beyond', // ≥ 840 — dilayoutkan sebagai tablet, konten dibatasi 560
        const Size(1280, 900),
      ),
    ]) {
      testWidgets('detail siswa · $mode · $tag', (tester) async {
        _setViewport(tester, size);

        await tester.pumpWidget(
          _Harness(themeMode: theme, siswaId: FixtureSiswa.aktif.id),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/detail_${mode}_$tag.png'),
        );
      });
    }
  }

  testWidgets('riwayat status dengan event SUPERSEDED · light · phone', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(
      _Harness(
        themeMode: ThemeMode.light,
        siswaId: FixtureSiswa.putusDenganKoreksi.id,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riwayat Status'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/detail_light_riwayat.png'),
    );
  });

  testWidgets('teks 200% — layout tidak boleh pecah (DESIGN.md §11)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    _setViewport(tester, const Size(390, 2000));

    await tester.pumpWidget(
      _Harness(themeMode: ThemeMode.light, siswaId: FixtureSiswa.aktif.id),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

/// Set viewport fisik + DPR 1.0; `reset()` mengembalikan keduanya.
void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

class _Harness extends StatelessWidget {
  const _Harness({required this.themeMode, required this.siswaId});

  final ThemeMode themeMode;
  final String siswaId;

  @override
  Widget build(BuildContext context) {
    return scopeUji(
      child: MaterialApp(
        theme: KlapperTheme.light(),
        darkTheme: KlapperTheme.dark(),
        themeMode: themeMode,
        home: DetailSiswaScreen(siswaId: siswaId),
      ),
    );
  }
}

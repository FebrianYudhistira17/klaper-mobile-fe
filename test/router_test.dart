import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:klapper_mobile/app/placeholder_layar.dart';
import 'package:klapper_mobile/app/router.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_bottom_nav.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/beranda/screens/beranda_screen.dart';
import 'package:klapper_mobile/features/persetujuan/screens/antrean_persetujuan_screen.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/screens/cari_siswa_screen.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';
import 'package:klapper_mobile/main.dart' show KlapperApp;

import 'support/penyedia_uji.dart';

/// Salinan mentah peta rute ux.md §4.2. Kalau daftar ini dan router berbeda,
/// yang salah adalah kodenya — bukan daftarnya.
const _petaDokumen = <String>[
  '/beranda',
  '/siswa',
  '/siswa/baru',
  '/siswa/:id',
  '/siswa/:id/wali',
  '/siswa/:id/alamat',
  '/siswa/:id/riwayat-kelas',
  '/siswa/:id/riwayat-status',
  '/siswa/:id/atribut',
  '/siswa/:id/perubahan',
  '/import',
  '/klapper',
  '/klapper/:angkatan',
  '/persetujuan',
  '/temuan',
  '/laporan',
  '/audit',
  '/pengaturan',
  '/verifikasi/:token',
];

/// Jalan pohon rute menjadi pola lengkap (`/siswa/:id/wali`), karena
/// go_router 17 menyimpan `path` per butir, bukan pola gabungannya.
List<String> _pola(RouteBase route, {String induk = ''}) {
  final hasil = <String>[];

  void tambah(String path, List<RouteBase> anak) {
    final penuh = path.startsWith('/') ? '$induk$path' : '$induk/$path';
    hasil.add(penuh);
    for (final c in anak) {
      hasil.addAll(_pola(c, induk: penuh));
    }
  }

  if (route case final GoRoute r) {
    tambah(r.path, r.routes);
  } else if (route case final StatefulShellRoute s) {
    for (final cabang in s.branches) {
      for (final r in cabang.routes) {
        hasil.addAll(_pola(r, induk: induk));
      }
    }
  } else if (route case final ShellRoute s) {
    for (final r in s.routes) {
      hasil.addAll(_pola(r, induk: induk));
    }
  }
  return hasil;
}

Future<GoRouter> _pasang(WidgetTester tester, {String? lokasi}) async {
  final container = wadahUji();
  addTearDown(container.dispose);
  final router = container.read(routerProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: KlapperTheme.light(),
        darkTheme: KlapperTheme.dark(),
        themeMode: ThemeMode.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (lokasi != null) {
    router.go(lokasi);
    await tester.pumpAndSettle();
  }
  return router;
}

void main() {
  testWidgets('Akar aplikasi memakai router, bukan satu home tetap', (
    tester,
  ) async {
    await tester.pumpWidget(scopeUji(child: const KlapperApp()));
    await tester.pumpAndSettle();

    expect(find.byType(CariSiswaScreen), findsOneWidget);
    expect(find.byType(KlapperBottomNav), findsOneWidget);
  });

  testWidgets('peta rute persis ux.md §4.2', (tester) async {
    final router = await _pasang(tester);
    final terpasang = [for (final r in router.configuration.routes) ..._pola(r)]
      ..sort();

    expect(terpasang, [..._petaDokumen]..sort());
  });

  testWidgets('lima tujuan bottom nav §12, berurutan seperti dokumen', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/beranda');

    expect(find.byType(KlapperBottomNav), findsOneWidget);
    expect(KlapperNavGoals.semua.map((d) => d.label).toList(), [
      'Beranda',
      'Cari',
      'Persetujuan',
      'Klapper',
      'Akun',
    ]);
    // Di dalam baris, bukan di layar: judul placeholder bisa memakai kata
    // yang sama dengan label tujuan.
    for (final (i, label) in [
      'Beranda',
      'Cari',
      'Persetujuan',
      'Klapper',
      'Akun',
    ].indexed) {
      expect(
        find.descendant(
          of: find.byType(KlapperBottomNav),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: '§12 tujuan ke-${i + 1}',
      );
    }
  });

  testWidgets('menyentuh tujuan mengubah rute dan index aktif', (tester) async {
    final router = await _pasang(tester, lokasi: '/beranda');

    await tester.tap(find.text('Klapper'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, '/klapper');

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    // §4.2 tidak mendaftar /akun; tujuan "Akun" (§12) dipetakan ke rute
    // pengaturan yang memang terdaftar.
    expect(router.state.matchedLocation, '/pengaturan');
    expect(find.text('Layar Akun belum dibangun'), findsOneWidget);
  });

  testWidgets('/siswa/:id adalah layar pilot, bukan placeholder', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/siswa/${FixtureSiswa.aktif.id}');

    expect(find.byType(DetailSiswaScreen), findsOneWidget);
    expect(find.text('Nayla Nurhaliza Prasetyo'), findsOneWidget);
    expect(find.byType(KlapperPlaceholderScreen), findsNothing);
    expect(find.byType(KlapperBottomNav), findsOneWidget);
  });

  testWidgets('Beranda menampilkan layar dasbor per peran (§6.1)', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/beranda');
    expect(find.byType(BerandaScreen), findsOneWidget);
    expect(find.byType(KlapperPlaceholderScreen), findsNothing);
    expect(find.text('Temuan TINGGI'), findsOneWidget);
  });

  testWidgets('aplikasi dibuka pada layar yang sudah dibangun', (tester) async {
    await _pasang(tester);
    expect(find.byType(CariSiswaScreen), findsOneWidget);
  });

  testWidgets('placeholder menyebut rujukan dokumen, bukan mengarang layar', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/import');

    expect(find.text('Layar Impor belum dibangun'), findsOneWidget);
    expect(
      find.textContaining('§5.2'),
      findsOneWidget,
      reason: 'pembaca harus tahu bagian mana yang mendefinisikan layar',
    );
  });

  testWidgets('/persetujuan adalah antrean, bukan placeholder (§6.6)', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/persetujuan');

    expect(find.byType(AntreanPersetujuanScreen), findsOneWidget);
    expect(find.byType(KlapperPlaceholderScreen), findsNothing);
    expect(find.byType(KlapperBottomNav), findsOneWidget);
  });

  testWidgets('enam tab profil §4.3 punya rute sendiri', (tester) async {
    await _pasang(tester, lokasi: '/siswa/${FixtureSiswa.aktif.id}/wali');

    expect(find.text('Layar Wali belum dibangun'), findsOneWidget);
    expect(find.byType(DetailSiswaScreen), findsNothing);
    expect(
      find.byType(KlapperBottomNav),
      findsOneWidget,
      reason: 'masih di dalam cabang Cari',
    );
  });

  testWidgets('rute di luar lima tujuan dibuka tanpa baris navigasi', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/audit');

    expect(find.text('Layar Audit belum dibangun'), findsOneWidget);
    expect(find.byType(KlapperBottomNav), findsNothing);
  });

  testWidgets('/verifikasi/:token publik — parameter rute tampil', (
    tester,
  ) async {
    await _pasang(tester, lokasi: '/verifikasi/t-9f3');

    // Dua: judul app bar dan rujukan di badan placeholder.
    expect(find.textContaining('Verifikasi t-9f3'), findsWidgets);
    expect(find.textContaining('§6.8'), findsOneWidget);
    expect(find.byType(KlapperBottomNav), findsNothing);
  });
}

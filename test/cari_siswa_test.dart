import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:klapper_mobile/app/router.dart';
import 'package:klapper_mobile/design_system/components/klapper_empty_state.dart';
import 'package:klapper_mobile/design_system/components/klapper_error_state.dart';
import 'package:klapper_mobile/design_system/components/klapper_list_row.dart';
import 'package:klapper_mobile/design_system/components/klapper_skeleton.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_bottom_nav.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/siswa/data/mock_repository.dart';
import 'package:klapper_mobile/features/siswa/screens/cari_siswa_screen.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';

import 'support/penyedia_uji.dart';
import 'support/semantik.dart';

/// Layar ini dipasang lewat peta rute sungguhan: baris hasilnya menavigasi ke
/// `/siswa/:id`, dan navigasi itu bagian dari yang diuji. `initialLocation`
/// sudah `/siswa`, jadi satu pump saja cukup untuk layar pertama — [sampai]
/// `false` dipakai uji yang justru MEMERLUKAN data belum datang (rangka).
Future<GoRouter> _pasang(
  WidgetTester tester,
  MockSiswaRepository repo, {
  bool sampai = true,
}) async {
  final container = wadahUji(siswa: repo);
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
  await tester.pump();
  if (sampai) await tester.pumpAndSettle();
  return router;
}

Future<void> _cari(WidgetTester tester, String kueri) async {
  await tester.enterText(find.byType(TextField), kueri);
  // Enter melewati debounce; jeda 300 ms tetap diuji di uji terpisah.
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sebelum mengetik: yang tampil adalah DAFTARNYA (§4.2, §6.2)', (
    tester,
  ) async {
    await _pasang(tester, MockSiswaRepository(delay: Duration.zero));

    // §5.11 — keterangan NIK tampil SEBELUM mengetik.
    expect(
      find.textContaining('Pencarian dengan NIK dibatasi peran'),
      findsOneWidget,
    );
    // §6.2 menempelkan pencarian pada daftar, jadi keadaan "belum mencari"
    // bukan keadaan kosong: barisnya sudah ada sebelum siapa pun mengetik.
    expect(find.byType(KlapperListRow), findsWidgets);
    expect(find.byType(KlapperEmptyState), findsNothing);
    expect(find.byType(KlapperSkeleton), findsNothing);
    expect(find.byType(KlapperErrorState), findsNothing);
    // §11.8 berlaku di jalur daftar, bukan hanya di jalur hasil cari.
    expect(find.text('Rafiq Hidayat'), findsNothing);
  });

  testWidgets('kolom baris persis transformasi tabel→daftar DESIGN.md §11', (
    tester,
  ) async {
    await _pasang(tester, MockSiswaRepository(delay: Duration.zero));

    await _cari(tester, 'Nayla');
    final baris = find.byType(KlapperListRow);
    // baris 1: NIS mono + Nama (+ alias bila berbeda dari nama resmi)
    expect(
      find.descendant(
        of: baris,
        matching: find.text('Nayla Nurhaliza Prasetyo (Nayla Prasetyo)'),
      ),
      findsOneWidget,
      reason: '§6.2: alias tampil bila berbeda dari nama resmi (AC-13)',
    );
    expect(
      find.descendant(of: baris, matching: find.text('241107')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: baris,
        matching: find.textContaining('NISN 0071234567'),
      ),
      findsNothing,
      reason:
          'NISN adalah kolom yang dicari (§5.11), bukan yang didaftar (§6.2)',
    );
    // baris 2: Rombel + badge Status; trailing: ikon terverifikasi tunggal
    expect(
      find.descendant(of: baris, matching: find.textContaining('XII TKR 1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: baris, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    // Ikon tanpa label semantik tidak sampai ke pembaca layar — dan §14 tidak
    // mengizinkan kolom terverifikasi hilang begitu saja di mobile. Yang
    // dibaca adalah pohon semantik hasil layout, bukan parameter widget.
    final semantik = tester.ensureSemantics();
    await tester.pump();
    expect(
      pohonSemantik().where((d) => d.label.contains('Terverifikasi')).length,
      1,
      reason: 'satu ikon terverifikasi di trailing = satu label terbaca',
    );
    // Handle ditutup di sini, bukan lewat addTearDown: verifikasi akhir
    // flutter_test berjalan sebelum callback tearDown.
    semantik.dispose();
  });

  testWidgets('satu kolom menemukan nama, NIS, NISN (§5.11)', (tester) async {
    final repo = MockSiswaRepository(delay: Duration.zero);
    await _pasang(tester, repo);

    for (final kueri in ['Nayla', '241107', '0071234567']) {
      await _cari(tester, kueri);
      expect(
        find.textContaining('Nayla Nurhaliza Prasetyo'),
        findsOneWidget,
        reason: 'kueri "$kueri" harus menemukan rekaman yang sama',
      );
    }
  });

  testWidgets('NIS lama menemukan rekamannya (AC-12, AC-34)', (tester) async {
    await _pasang(tester, MockSiswaRepository(delay: Duration.zero));

    await _cari(tester, '230144');
    expect(find.text('Ahmad Fauzan Ramadhan'), findsOneWidget);
  });

  testWidgets('arsip tidak muncul; anonim muncul dengan pseudonim (AC-52)', (
    tester,
  ) async {
    await _pasang(tester, MockSiswaRepository(delay: Duration.zero));

    // 'Rafiq Hidayat' adalah nama rekaman arsip hasil merge; dia hanya muncul
    // sebagai awalan dari 'Rafiq Hidayat Wibowo' yang aktif. Yang dibandingkan
    // jumlah barisnya, bukan teks mentah — teks yang diketik juga tinggal di
    // kolom, jadi find.text('Rafiq Hidayat') tidak pernah nol.
    await _cari(tester, 'Rafiq Hidayat');
    expect(find.text('Rafiq Hidayat Wibowo'), findsOneWidget);
    expect(
      find.byType(KlapperListRow),
      findsOneWidget,
      reason: 'rekaman arsip tidak boleh ikut terhitung di hasil (§11.8)',
    );

    await _cari(tester, 'SISWA-000123');
    expect(
      find.widgetWithText(KlapperListRow, 'SISWA-000123'),
      findsOneWidget,
      reason: 'anonim tetap tampil dan tetap dihitung (§11.8)',
    );
  });

  testWidgets('hasil tidak cocok: copy kanonik §10 + "Hapus filter"', (
    tester,
  ) async {
    await _pasang(tester, MockSiswaRepository(delay: Duration.zero));

    await _cari(tester, 'tidak ada yang namanya ini');
    expect(find.text('Tidak ada siswa yang cocok'), findsOneWidget);
    expect(
      find.text('Coba ubah kata kunci atau hapus filter.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Hapus filter'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada siswa yang cocok'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
      reason: 'kolom ikut dibersihkan, bukan hanya state',
    );
    // Hapus filter kembali ke daftar (§6.2), bukan ke layar kosong.
    expect(find.byType(KlapperListRow), findsWidgets);
  });

  testWidgets(
    'debounce 300 ms: hasil belum diminta saat jemari masih gerak (§13)',
    (tester) async {
      await _pasang(tester, MockSiswaRepository(delay: Duration.zero));
      final barisAwal = find.byType(KlapperListRow).evaluate().length;
      expect(
        barisAwal,
        greaterThan(0),
        reason: 'daftar tampil sebelum mengetik',
      );

      await tester.enterText(find.byType(TextField), 'Nayla');
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byType(KlapperListRow).evaluate().length,
        barisAwal,
        reason:
            'sebelum 300 ms belum ada bacaan: yang tampil masih daftar utuh',
      );

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.byType(KlapperListRow), findsOneWidget);
      expect(find.textContaining('Nayla Nurhaliza Prasetyo'), findsOneWidget);
    },
  );

  testWidgets('pemuatan pertama: rangka geometri baris, tanpa spinner (§13)', (
    tester,
  ) async {
    // Rangka hanya untuk bacaan PERTAMA. Begitu ada nilai, §13 menuntut daftar
    // lama tetap tampil — jadi cabang ini diuji dari mount dingin.
    await _pasang(
      tester,
      MockSiswaRepository(delay: const Duration(milliseconds: 200)),
      sampai: false,
    );

    expect(find.byType(KlapperSkeleton), findsWidgets);
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: '§10: loading daftar = skeleton geometri baris',
    );
    expect(find.byType(KlapperListRow), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(KlapperSkeleton), findsNothing);
    expect(find.byType(KlapperListRow), findsWidgets);
  });

  testWidgets('daftar lama tidak dikosongkan saat hasil baru dihitung (§13)', (
    tester,
  ) async {
    await _pasang(
      tester,
      MockSiswaRepository(delay: const Duration(milliseconds: 200)),
    );

    await _cari(tester, 'Nayla');
    expect(find.textContaining('Nayla Nurhaliza Prasetyo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bagas');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(
      find.textContaining('Nayla Nurhaliza Prasetyo'),
      findsOneWidget,
      reason: 'hasil lama tetap tinggal sampai yang baru datang',
    );
    expect(find.byType(KlapperSkeleton), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Bagas Alfarizqi Santoso'), findsOneWidget);
    expect(find.textContaining('Nayla Nurhaliza Prasetyo'), findsNothing);
  });

  testWidgets('keadaan galat: sebab + Coba ulang (§10, §8.3)', (tester) async {
    final repo = MockSiswaRepository(delay: Duration.zero)..gagalakan = true;
    await _pasang(tester, repo);

    await _cari(tester, 'Nayla');
    expect(find.text('Data siswa gagal dimuat'), findsOneWidget);
    expect(find.text('Coba ulang'), findsOneWidget);

    repo.gagalakan = false;
    await tester.tap(find.text('Coba ulang'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nayla Nurhaliza Prasetyo'), findsOneWidget);
  });

  testWidgets('baris hasil membuka /siswa/:id dan baris nav tetap ada', (
    tester,
  ) async {
    final router = await _pasang(
      tester,
      MockSiswaRepository(delay: Duration.zero),
    );

    await _cari(tester, 'Nayla');
    await tester.tap(find.textContaining('Nayla Nurhaliza Prasetyo'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailSiswaScreen), findsOneWidget);
    expect(router.state.matchedLocation, '/siswa/s-001');
    expect(find.byType(KlapperBottomNav), findsOneWidget);
    expect(find.byType(CariSiswaScreen), findsNothing);
  });
}

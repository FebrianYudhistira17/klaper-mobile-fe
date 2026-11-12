import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/app/sesi.dart';
import 'package:klapper_mobile/core/peran.dart';
import 'package:klapper_mobile/design_system/components/klapper_button.dart';
import 'package:klapper_mobile/design_system/components/klapper_empty_state.dart';
import 'package:klapper_mobile/design_system/components/klapper_error_state.dart';
import 'package:klapper_mobile/design_system/components/klapper_skeleton.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/persetujuan/data/fixture_pengajuan.dart';
import 'package:klapper_mobile/features/persetujuan/data/mock_repository.dart';
import 'package:klapper_mobile/features/persetujuan/models/pengajuan.dart';
import 'package:klapper_mobile/features/persetujuan/screens/antrean_persetujuan_screen.dart';

import 'support/penyedia_uji.dart';

/// Aktor fixture hari ini — sesi belum punya login (§5.14), jadi nama akun yang
/// dipakai layar adalah konstanta ini. Uji AC-03 membutuhkannya sebagai
/// `pembuat` supaya guard benar-benar terjadi di layar.
const _aktorSesi = 'pengguna aktif (fixture)';

Future<void> _pasang(
  WidgetTester tester,
  MockPersetujuanRepository repo, {
  Peran peran = Peran.superAdmin,
  bool sampai = true,
}) async {
  final container = wadahUji(persetujuan: repo);
  addTearDown(container.dispose);
  container.read(sesiProvider.notifier).gantiPeran(peran);
  // ListView hanya membangun yang terlihat. Di 600dp tiga kartu antrean tidak
  // muat, dan hitungan kartu akan mengukur viewport — bukan isinya — jadi uji
  // ini memakai kanvas tinggi dan membiarkan `findsNWidgets` berarti "butir".
  tester.view
    ..physicalSize = const Size(1200, 4800)
    ..devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: KlapperTheme.light(),
        home: const AntreanPersetujuanScreen(),
      ),
    ),
  );
  await tester.pump();
  if (sampai) await tester.pumpAndSettle();
}

/// Kartu yang memuat [penanda]. Aksi selalu dicari di dalam kartunya sendiri:
/// §12 membuat setiap kartu satu unit keputusan, dan tiga kartu punya tombol
/// dengan label yang sama.
Finder _kartu(String penanda) =>
    find.ancestor(of: find.text(penanda), matching: find.byType(Card));

Finder _tombol(String kartu, String label) => find.descendant(
  of: _kartu(kartu),
  matching: find.widgetWithText(KlapperButton, label),
);

KlapperButton _widgetTombol(WidgetTester tester, String kartu, String label) =>
    tester.widget<KlapperButton>(_tombol(kartu, label));

Future<void> _ketikCatatan(
  WidgetTester tester,
  String kartu,
  String isi,
) async {
  await tester.enterText(
    find.descendant(of: _kartu(kartu), matching: find.byType(TextField)),
    isi,
  );
  await tester.pump();
}

void main() {
  testWidgets('§6.6: dua bagian, satu kartu per butir', (tester) async {
    await _pasang(tester, MockPersetujuanRepository(delay: Duration.zero));

    expect(find.text('Event status/mutasi'), findsOneWidget);
    expect(find.text('Klapper'), findsOneWidget);
    // pg-001 (status), pg-004 (klapper), kg-002 (kenaikan) — tiga keputusan.
    expect(find.byType(Card), findsNWidgets(3));

    // Yang sudah diputuskan tidak pernah ikut antrean: bukan hanya kartunya
    // hilang, isi keputusannya juga tidak tampil lagi.
    expect(find.text('421.5/101/SMK-2-SGR/2026'), findsNothing);
    expect(
      find.text('Lembar persetujuan kepala sekolah belum bertanda tangan'),
      findsNothing,
    );
  });

  testWidgets('kartu event status menyebut siswa, transisi, tanggal efektif, '
      'dan alasan (§5.9)', (tester) async {
    await _pasang(tester, MockPersetujuanRepository(delay: Duration.zero));

    expect(find.text('Nayla Nurhaliza Prasetyo'), findsOneWidget);
    expect(find.text('241107'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Cuti'), findsOneWidget);
    expect(find.text('Tanggal efektif'), findsOneWidget);
    expect(find.text('1 Desember 2026'), findsOneWidget);
    expect(
      find.text('Cuti satu semester karena alasan keluarga'),
      findsOneWidget,
    );
  });

  testWidgets('kelompok = satu kartu dengan nomor SK + tanggal + jumlah event '
      '(§6.6, AC-45)', (tester) async {
    await _pasang(tester, MockPersetujuanRepository(delay: Duration.zero));

    expect(find.text('Kenaikan kelas massal'), findsOneWidget);
    expect(find.text('421.5/102/SMK-2-SGR/2026'), findsOneWidget);
    expect(find.text('1 Juli 2026'), findsOneWidget);
    expect(find.text('Nomor SK'), findsOneWidget);
    // pg-005 hanya tampil sebagai kelompok: satu judul, satu label jumlah
    // event — tidak ada kartu kedua untuk pengajuan yang sama.
    expect(find.text('Setujui kelompok'), findsOneWidget);
    expect(find.text('Event'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
  });

  testWidgets('setujui satu pengajuan: kartu hilang dan keputusan tercatat '
      '(§5.9, AC-03)', (tester) async {
    final repo = MockPersetujuanRepository(delay: Duration.zero);
    await _pasang(tester, repo);

    await tester.tap(
      find.descendant(of: _kartu('241107'), matching: find.text('Setujui')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Cuti satu semester karena alasan keluarga'),
      findsNothing,
    );
    expect(repo.keputusanTercatat, hasLength(1));
    expect(repo.keputusanTercatat.single.aktor, _aktorSesi);
    expect(repo.keputusanTercatat.single.jenis, JenisKeputusan.setuju);
  });

  testWidgets('menolak butuh alasan: tombol terkunci sampai catatan diisi '
      '(§12, §17)', (tester) async {
    final repo = MockPersetujuanRepository(delay: Duration.zero);
    await _pasang(tester, repo);

    await tester.tap(_tombol('Koreksi', 'Tolak dengan catatan'));
    await tester.pumpAndSettle();

    // Alasan menempel di kartu yang sama — tidak ada sheet, tidak ada dialog.
    expect(find.text('Catatan'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(
      _widgetTombol(tester, 'Koreksi', 'Tolak dengan catatan').onPressed,
      isNull,
    );
    expect(repo.keputusanTercatat, isEmpty);

    await _ketikCatatan(
      tester,
      'Koreksi',
      'Nomor baris berubah di luar koreksi',
    );
    expect(
      _widgetTombol(tester, 'Koreksi', 'Tolak dengan catatan').onPressed,
      isNotNull,
    );

    await tester.tap(_tombol('Koreksi', 'Tolak dengan catatan'));
    await tester.pumpAndSettle();

    expect(repo.keputusanTercatat, hasLength(1));
    expect(repo.keputusanTercatat.single.jenis, JenisKeputusan.tolak);
    expect(
      repo.keputusanTercatat.single.catatan,
      'Nomor baris berubah di luar koreksi',
    );
    expect(find.text('Koreksi'), findsNothing);
  });

  testWidgets('satu keputusan untuk seluruh anggota kelompok, pada satu SK '
      '(AC-22)', (tester) async {
    final repo = MockPersetujuanRepository(delay: Duration.zero);
    await _pasang(tester, repo);

    await tester.tap(find.text('Setujui kelompok'));
    await tester.pumpAndSettle();

    expect(find.text('421.5/102/SMK-2-SGR/2026'), findsNothing);
    final keputusan = repo.keputusanTercatat;
    // Satu objek keputusan, satu kelompok: audit per event ditulis di lapisan
    // repository, layar hanya boleh menghasilkan satu keputusan.
    expect(keputusan, hasLength(1));
    expect(keputusan.single.kelompokId, 'kg-002');
    // Dua butir lain tetap menunggu — persetujuan kelompok tidak menyapunya.
    expect(find.byType(Card), findsNWidgets(2));
  });

  testWidgets('pengajuan milik sendiri tidak punya tombol setujui, dan '
      'alasannya ditampilkan (§5.5, §18 butir 6)', (tester) async {
    final sendiri = FixturePengajuan.menunggu.copyWith(pembuat: _aktorSesi);
    final repo = MockPersetujuanRepository(
      delay: Duration.zero,
      pengajuan: [sendiri],
      kelompok: [],
    );
    await _pasang(tester, repo);

    expect(
      find.text('Anda pembuat pengajuan ini; penyetuju harus SUPER_ADMIN lain'),
      findsOneWidget,
    );
    expect(find.text('Setujui'), findsNothing);
    expect(find.text('Tolak dengan catatan'), findsNothing);
    // Kartunya tetap terbaca: yang hilang hanya aksinya.
    expect(
      find.text('Cuti satu semester karena alasan keluarga'),
      findsOneWidget,
    );
  });

  testWidgets('peran tanpa hak memutuskan tidak melihat aksinya (§4.1)', (
    tester,
  ) async {
    await _pasang(
      tester,
      MockPersetujuanRepository(delay: Duration.zero),
      peran: Peran.operatorTu,
    );

    expect(find.byType(Card), findsNWidgets(3));
    expect(find.byType(KlapperButton), findsNothing);
  });

  testWidgets('antrean kosong memakai copy kanonik §10', (tester) async {
    await _pasang(
      tester,
      MockPersetujuanRepository(
        delay: Duration.zero,
        pengajuan: [],
        kelompok: [],
      ),
    );

    expect(find.byType(KlapperEmptyState), findsOneWidget);
    expect(find.text('Antrean bersih'), findsOneWidget);
    expect(
      find.text('Tidak ada pengajuan menunggu keputusan Anda.'),
      findsOneWidget,
    );
  });

  testWidgets('pemuatan pertama: rangka kartu, tanpa spinner (§10)', (
    tester,
  ) async {
    await _pasang(
      tester,
      MockPersetujuanRepository(delay: const Duration(milliseconds: 200)),
      sampai: false,
    );

    expect(find.byType(KlapperSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(KlapperEmptyState), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(KlapperSkeleton), findsNothing);
    expect(find.byType(Card), findsNWidgets(3));
  });

  testWidgets('gagal baca: sebab + jalan keluar, dan pulih saat dibaca ulang '
      '(§10)', (tester) async {
    final repo = MockPersetujuanRepository(delay: Duration.zero)
      ..gagalakan = true;
    await _pasang(tester, repo);

    expect(find.byType(KlapperErrorState), findsOneWidget);
    expect(find.text('Antrean persetujuan gagal dimuat'), findsOneWidget);

    repo.gagalakan = false;
    await tester.tap(find.text('Coba ulang'));
    await tester.pumpAndSettle();

    expect(find.byType(KlapperErrorState), findsNothing);
    expect(find.byType(Card), findsNWidgets(3));
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/components/klapper_skeleton.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/data/mock_repository.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';

import 'support/penyedia_uji.dart';

void main() {
  late MockSiswaRepository repo;
  Widget bungkus(Widget child) => bungkusUji(child, siswa: repo);

  setUp(() => repo = MockSiswaRepository(delay: Duration.zero));

  testWidgets('keadaan data: header menjawab siapa/status/kelas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nayla Nurhaliza Prasetyo'), findsOneWidget);
    expect(find.text('Aktif'), findsWidgets);
    expect(find.textContaining('XII TKR 1 · TA 2026/2027'), findsOneWidget);
  });

  testWidgets('NIK tersamar default: •••••••• + 4 digit terakhir', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    expect(find.text('••••••••0001'), findsOneWidget);
    expect(find.text('3507124503100001'), findsNothing);
  });

  testWidgets('ADMIN_SEKOLAH: field NIK tidak dirender sama sekali', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    // Ganti peran lewat menu.
    await tester.tap(find.byTooltip('Ganti peran (uji)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADMIN_SEKOLAH'));
    await tester.pumpAndSettle();

    expect(find.text('NIK'), findsNothing);
    expect(find.text('••••••••0001'), findsNothing);
  });

  testWidgets('reveal dua langkah: konfirmasi menyebut aktor, waktu, audit', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tampilkan NIK'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('tercatat satu kali pada jejak audit'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tampilkan dan catat audit'));
    await tester.pump();
    // Sengaja < 45s: menegaskan auto-mask belum sempat memicu.
    await tester.pump(const Duration(seconds: 40));
    expect(find.text('3507124503100001'), findsOneWidget);
    expect(find.text('Sembunyikan NIK'), findsOneWidget);
    expect(repo.auditBacaSensitif, hasLength(1));
  });

  testWidgets('keadaan empty: siswa tidak ditemukan', (tester) async {
    await tester.pumpWidget(
      bungkus(const DetailSiswaScreen(siswaId: 's-TIDAK-ADA')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Siswa tidak ditemukan'), findsOneWidget);
    expect(find.text('Kembali ke pencarian'), findsOneWidget);
  });

  testWidgets('keadaan loading: rangka geometri, tanpa spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keadaan uji'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loading'));
    // `pump`, bukan `pumpAndSettle`: rangka ditahan tanpa timer dan memang
    // tidak boleh ada yang menunggu selesai.
    await tester.pump();

    expect(find.byType(KlapperSkeleton), findsWidgets);
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: 'DESIGN.md §6: loading memakai skeleton, bukan spinner',
    );
  });

  testWidgets('keadaan error: sebab + tombol coba ulang', (tester) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    // Keadaan error dipilih lewat menu keadaan (sama seperti dev/QA).
    await tester.tap(find.byTooltip('Keadaan uji'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();

    expect(find.text('Data siswa gagal dimuat'), findsOneWidget);
    expect(find.text('Coba ulang'), findsOneWidget);
  });

  testWidgets('riwayat: event SUPERSEDED tetap tampil dengan penunjuk', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.putusDenganKoreksi.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat Status'));
    await tester.pumpAndSettle();

    expect(find.textContaining('diperbaiki oleh event #4100'), findsOneWidget);
    expect(find.text('Diperbaiki'), findsOneWidget);
  });

  testWidgets('riwayat kosong → empty state, bukan daftar kosong bisu', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.lulusTanpaRiwayat.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat Status'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat status'), findsOneWidget);
  });

  testWidgets('nomor klapper belum terbit → keterangan eksplisit', (
    tester,
  ) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.calonTanpaKlapper.id)),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Belum terbit — terbit saat klapper'),
      findsOneWidget,
    );
    expect(find.text('Calon'), findsWidgets);
  });

  testWidgets('alasan menolak pola NIK (AC-38)', (tester) async {
    await tester.pumpWidget(
      bungkus(DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajukan perubahan status'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cuti'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '3507124503100001');
    await tester.tap(find.text('Ajukan perubahan status').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Kolom ini tidak menerima data sensitif.'),
      findsOneWidget,
    );
  });
}

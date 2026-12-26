import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/app/sesi.dart';
import 'package:klapper_mobile/core/peran.dart';
import 'package:klapper_mobile/design_system/components/klapper_button.dart';
import 'package:klapper_mobile/design_system/components/klapper_choices.dart';
import 'package:klapper_mobile/design_system/components/klapper_controls.dart';
import 'package:klapper_mobile/design_system/components/klapper_date_field.dart';
import 'package:klapper_mobile/design_system/components/klapper_list_row.dart';
import 'package:klapper_mobile/design_system/components/klapper_metric.dart';
import 'package:klapper_mobile/design_system/components/klapper_pagination.dart';
import 'package:klapper_mobile/design_system/components/klapper_select.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_bottom_nav.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_tabs.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/login/screens/login_screen.dart';
import 'package:klapper_mobile/features/persetujuan/screens/antrean_persetujuan_screen.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/screens/cari_siswa_screen.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';
import 'package:klapper_mobile/gallery/klapper_gallery_cases.dart';

/// TEKS 1,3× & 2,0× — DESIGN.md §11 (Edisi III.1), Minggu 3 QA.
///
/// §11 memberi dua aturan untuk dua tingkat pembesaran, dan keduanya diuji
/// sebagai pengukuran di layar, bukan sebagai niat di kode:
///
/// - **1,0–1,3×: kontrol tumbuh tanpa ellipsis baru.** Yang dites relasi
///   himpunan, bukan angka nol: teks yang sudah terpotong di 100% boleh tetap
///   terpotong di 130% (itu keputusan contoh galeri), tetapi yang utuh di 100%
///   tidak boleh jadi terpotong di 130%. Invarian ini yang menangkap komponen
///   yang tumbuh lebih lambat daripada teksnya.
/// - **2,0×: label wrap dua baris tidak pernah dipangkas, tombol tetap
///   min-48, sheet scroll penuh, layout tidak pecah.**
///
/// "Terpangkas" diukur ulang dengan `TextPainter` di atas `RichText` yang
/// benar-benar dilayout, dengan lebar yang sama yang diberikan leluhur, lalu
/// dibaca `didExceedMaxLines`; teks satu-baris-paksa dinilai dari lebar kotak
/// paragraph terhadap jatahnya. Bukan ditebak dari tinggi kotak, karena
/// paragraph yang di-clip dan yang wrap bisa tingginya sama.
///
/// Layar wajib uji §11 adalah layar aplikasi (Login, Beranda, Daftar siswa,
/// ...) yang belum ada; yang tersedia sekarang galeri komponen + layar pilot.
/// Galeri dipakai sebagai oracle karena daftar kasusnya satu sumber dengan
/// golden dan audit a11y — tidak ada daftar keempat yang bisa tertinggal.
///
/// Font: test ini memuat Inter/DMSans/JetBrainsMono dari bundel (lihat
/// `setUpAll`) karena invarian ini adalah invarian lebar teks. Golden masih
/// dirender font box-test — keputusan terpisah, tercatat di plan.md.
import 'support/penyedia_uji.dart';

void main() {
  /// Font asli aplikasi, bukan font box-test.
  ///
  /// Invarian §11 adalah invarian **lebar teks**: "kontrol tumbuh tanpa
  /// ellipsis baru". Mengukurnya dengan glyph kotak default (satu glyph = satu
  /// em, jauh lebih lebar dari DMSans) melaporkan pemangkasan yang tidak pernah
  /// terjadi di ponsel — 13 kasus palsu pada percobaan pertama, semuanya
  /// artifact font. Jadi font bundel dimuat dulu.
  setUpAll(() async {
    for (final (keluarga, berkas) in [
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      ('DMSans', 'assets/fonts/DMSans-Regular.ttf'),
      ('JetBrainsMono', 'assets/fonts/JetBrainsMono-Regular.ttf'),
    ]) {
      final data = await File(berkas).readAsBytes();
      final loader = FontLoader(keluarga)
        ..addFont(Future.value(ByteData.view(data.buffer)));
      await loader.load();
    }
  });

  /// Kontrol yang tingginya tidak boleh turun di bawah 48dp saat teks membesar
  /// (§11 "tombol tetap min-48").
  const kontrolTinggi = [
    KlapperButton,
    KlapperCheckbox,
    KlapperRadio,
    KlapperSwitch,
    KlapperSlider,
    KlapperSegmented,
    KlapperSelect,
    KlapperDateField,
    KlapperSearch,
    KlapperListRow,
    KlapperPagination,
    KlapperMetric,
    KlapperTabs,
    KlapperBottomNav,
  ];

  for (final (namaMode, tema) in [
    ('light', ThemeMode.light),
    ('dark', ThemeMode.dark),
  ]) {
    testWidgets(
      '1,3× tidak menambah pemangkasan yang tidak ada di 1,0× · $namaMode',
      (tester) async {
        final baru = <String>[];
        final terpakai = <String>{};
        for (final section in klapperGallerySections) {
          for (final item in section.cases) {
            final di = '${section.title} · ${item.caption}';
            final acuan = await _pangkas(tester, item, tema, 1.0);
            // Bentuk terkuat invarian: pada ukuran teks normal tidak boleh ada
            // satu pun teks terpotong di galeri. Ellipsis yang muncul di 1,3×
            // selalu berawal dari kotak yang sudah sempit di 1,0×.
            expect(acuan, isEmpty, reason: 'terpotong pada 1,0× [$di]');
            final besar = await _pangkas(tester, item, tema, 1.3);
            for (final teks in besar.difference(acuan)) {
              if (_diIzinkan(di, teks, terpakai) == null) {
                baru.add('$di → "$teks"');
              }
            }
          }
        }

        expect(
          baru,
          isEmpty,
          reason:
              '§11: 1,0–1,3× tumbuh tanpa ellipsis baru:\n${baru.join('\n')}',
        );
      },
    );

    testWidgets(
      '2,0× layout tidak pecah, label tidak dipangkas, kontrol min-48 · $namaMode',
      (tester) async {
        final masalah = <String>[];
        final terpakai = <String>{};

        for (final section in klapperGallerySections) {
          for (final item in section.cases) {
            final di = '${section.title} · ${item.caption}';
            final acuan = await _pangkas(tester, item, tema, 1.0);

            await _pasang(tester, item, tema, 2.0);
            final error = tester.takeException();
            if (error != null) {
              masalah.add('$di → layout pecah: $error');
            }

            for (final teks in _pangkasTerpasang().difference(acuan)) {
              final penanda = _diIzinkan(di, teks, terpakai);
              if (penanda == null) {
                masalah.add('$di → "$teks" dipangkas di 2,0×');
              }
            }

            for (final tipe in kontrolTinggi) {
              for (final element in find.byType(tipe).evaluate()) {
                final tinggi = (element.renderObject! as RenderBox).size.height;
                if (tinggi < KlapperSpacing.touchTarget) {
                  masalah.add(
                    '$di → ${element.widget.runtimeType} tinggi '
                    '${tinggi.toStringAsFixed(1)}dp < 48dp',
                  );
                }
              }
            }
          }
        }

        expect(masalah, isEmpty, reason: '§11 200%:\n${masalah.join('\n')}');

        // Daftar darurat yang sudah tidak terpakai = aturannya sudah bisa
        // dipenuhi → entri harus dihapus, kalau tidak ia menua diam-diam.
        final takTerpakai = [
          for (final entri in _pangkasDarurat)
            if (!terpakai.contains('${entri.penanda}|${entri.teks}'))
              '${entri.penanda} → "${entri.teks}"',
        ];
        expect(
          takTerpakai,
          isEmpty,
          reason:
              'entri §11 tidak lagi terpakai, hapus dari daftar:\n'
              '${takTerpakai.join('\n')}',
        );
      },
    );

    testWidgets(
      'tiga breakpoint §11 (390 / 700 / 1000dp) tidak memecah layout · $namaMode',
      (tester) async {
        final masalah = <String>[];

        for (final lebar in [390.0, 700.0, 1000.0]) {
          for (final section in klapperGallerySections) {
            for (final item in section.cases) {
              final di =
                  '${section.title} · ${item.caption} @${lebar.toInt()}dp';
              await _pasang(tester, item, tema, 1.0, lebar: lebar);
              final error = tester.takeException();
              if (error != null) {
                masalah.add('$di → $error');
              }
            }
          }
        }

        expect(
          masalah,
          isEmpty,
          reason: '§11 breakpoint:\n${masalah.join('\n')}',
        );
      },
    );
  }

  /// §11 menguji LAYAR, bukan komponen: "Layar wajib uji — Login, Beranda,
  /// Daftar siswa, Profil siswa, Import, Klapper, Persetujuan — semuanya
  /// dengan 4 states." Yang sudah dibangun dua (Profil siswa = pilot, Daftar
  /// siswa = Fase 4a). Entri baru di daftar ini adalah pekerjaan Minggu 4+;
  /// test-nya sudah di sini, jadi layar yang lahir tanpa uji 200% langsung
  /// ketahuan.
  ///
  /// Yang terukur adalah viewport — teks di bawah lipatan belum dilayout.
  /// Itu batasan yang sama dengan mata manusia, dan sengaja: §11 menguji apa
  /// yang dilihat pengguna, bukan apa yang ada di widget tree.
  testWidgets('layar pilot (Profil siswa): 1,3× dan 2,0× tanpa potongan baru', (
    tester,
  ) async {
    Widget pilot() =>
        scopeUji(child: DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id));

    final acuan = await _pangkasLayar(tester, pilot, 1.0);
    expect(acuan, isEmpty, reason: 'terpotong pada 1,0× di layar pilot');

    final besar = await _pangkasLayar(tester, pilot, 1.3);
    expect(
      besar.difference(acuan),
      isEmpty,
      reason: 'ellipsis baru di 1,3× di layar pilot',
    );

    await _pasangLayar(tester, pilot, 2.0);
    expect(
      _pangkasTerpasang().difference(acuan),
      isEmpty,
      reason: 'dipangkas di 2,0× di layar pilot',
    );
  });

  // §11 daftar wajib: "Daftar siswa". Barisnya adalah transformasi
  // tabel→daftar DESIGN.md §11 — baris 1 NIS mono + Nama (+ alias), dan
  // keduanya harus tetap utuh saat teks sistem diperbesar 200%.
  testWidgets('daftar siswa: 1,3× dan 2,0× tanpa potongan baru', (
    tester,
  ) async {
    Widget daftar() => scopeUji(child: const CariSiswaScreen());

    final acuan = await _pangkasLayar(tester, daftar, 1.0);
    expect(acuan, isEmpty, reason: 'terpotong pada 1,0× di daftar siswa');

    final besar = await _pangkasLayar(tester, daftar, 1.3);
    expect(
      besar.difference(acuan),
      isEmpty,
      reason: 'ellipsis baru di 1,3× di daftar siswa',
    );

    await _pasangLayar(tester, daftar, 2.0);
    expect(
      _pangkasTerpasang().difference(acuan),
      isEmpty,
      reason: 'dipangkas di 2,0× di daftar siswa',
    );
  });

  // §11 daftar wajib: "Login". Form dua field + tombol; tidak ada yang boleh
  // terpotong ketika teks sistem 200% (placeholder copy sengaja panjang — ia
  // mewakili kalimat produk yang nanti mengisi ux.md §10, B22).
  testWidgets('login: 1,3× dan 2,0× tanpa potongan baru', (tester) async {
    Widget login() => scopeUji(child: const LoginScreen());

    final acuan = await _pangkasLayar(tester, login, 1.0);
    expect(acuan, isEmpty, reason: 'terpotong pada 1,0× di layar login');

    final besar = await _pangkasLayar(tester, login, 1.3);
    expect(
      besar.difference(acuan),
      isEmpty,
      reason: 'ellipsis baru di 1,3× di layar login',
    );

    await _pasangLayar(tester, login, 2.0);
    expect(
      _pangkasTerpasang().difference(acuan),
      isEmpty,
      reason: 'dipangkas di 2,0× di layar login',
    );
  });

  // §11 daftar wajib: "Persetujuan". Kartunya berisi nomor SK, tanggal, alasan
  // bebas, dan badge transisi — semuanya teks yang bisa tumbuh; tidak ada yang
  // boleh dipangkas ketika teks sistem 200% (§12 menuntut keputusan diambil di
  // kartu yang sama, jadi isi kartu bukan ornamen yang boleh hilang).
  testWidgets('antrean persetujuan: 1,3× dan 2,0× tanpa potongan baru', (
    tester,
  ) async {
    final container = wadahUji();
    container.read(sesiProvider.notifier).gantiPeran(Peran.superAdmin);
    addTearDown(container.dispose);
    Widget antrean() => UncontrolledProviderScope(
      container: container,
      child: const AntreanPersetujuanScreen(),
    );

    final acuan = await _pangkasLayar(tester, antrean, 1.0);
    expect(acuan, isEmpty, reason: 'terpotong pada 1,0× di antrean persetujuan');

    final besar = await _pangkasLayar(tester, antrean, 1.3);
    expect(
      besar.difference(acuan),
      isEmpty,
      reason: 'ellipsis baru di 1,3× di antrean persetujuan',
    );

    await _pasangLayar(tester, antrean, 2.0);
    expect(
      _pangkasTerpasang().difference(acuan),
      isEmpty,
      reason: 'dipangkas di 2,0× di antrean persetujuan',
    );
  });
}

/// Pemangkasan yang tidak bisa diselesaikan kode — yang dilanggar dokumen lain
/// yang lebih keras, dan keduanya punya angka.
///
/// §11: "1,0–1,3× kontrol tumbuh tanpa ellipsis baru; 2,0× label wrap dua
/// baris (tidak pernah dipangkas)". Dua tempat tidak bisa menurunya:
///
/// - **label bottom nav.** §7 mengunci lima tujuan dan §11 mengunci ponsel di
///   bawah 600dp → 78dp per butir, bahkan sebelum padding layar 16dp dihitung.
///   "Persetujuan" butuh 89,4dp pada 1,3× dan 134,8dp pada 2,0×. Satu kata
///   tidak punya tempat untuk wrap, dan 12px sudah lantai §1.8 sehingga tidak
///   boleh dikecilkan — yang tersisa hanya ellipsis. Ini konflik dokumen,
///   bukan bug layout, dan ia keputusan terbuka di plan.md.
/// - **hint field pencarian.** Baris input adalah satu baris: tidak ada baris
///   kedua untuk wrap, dan copy "Ketik nama, NIS, atau NISN" milik ux.md §10,
///   bukan keputusan kode.
///
/// Sisanya tetap dituntut nol, dan test tetap gagal kalau sebuah entri tidak
/// lagi terpakai — supaya daftarnya tidak menua diam-diam.
const _pangkasDarurat = <({String penanda, String teks})>[
  (penanda: 'bottom nav', teks: 'Beranda'),
  (penanda: 'bottom nav', teks: 'Persetujuan'),
  (penanda: 'bottom nav', teks: 'Klapper'),
  (penanda: 'pencarian', teks: 'Ketik nama, NIS, atau NISN'),
];

/// Penanda kalau pemangkasan ini ada di daftar darurat; entri yang terpakai
/// dicatat agar bisa diperiksa di akhir.
String? _diIzinkan(String di, String teks, Set<String> terpakai) {
  for (final entri in _pangkasDarurat) {
    if (entri.teks == teks && di.contains(entri.penanda)) {
      terpakai.add('${entri.penanda}|${entri.teks}');
      return entri.penanda;
    }
  }
  return null;
}

Future<void> _pasang(
  WidgetTester tester,
  KlapperGalleryCase item,
  ThemeMode mode,
  double skala, {
  double lebar = 390,
}) async {
  tester.view.physicalSize = Size(lebar, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: KlapperTheme.light(),
      darkTheme: KlapperTheme.dark(),
      themeMode: mode,
      // `builder` + `copyWith`: hanya scaler teks yang diubah. Mengganti
      // seluruh MediaQueryData akan menghapus padding/viewInsets yang dipakai
      // komponen untuk menaruh dirinya, dan yang terukur bukan komponen lagi.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(skala)),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          // 16dp, bukan 24dp milik galeri: §11 menetapkan padding layar ponsel
          // 16dp, dan pola full-bleed (bottom nav) membagi 390-32=358dp untuk
          // lima tujuan. Dengan inset 24dp label "Persetujuan" terpotong karena
          // bingkai testnya, bukan karena komponennya.
          child: Padding(
            padding: const EdgeInsets.all(KlapperSpacing.s16),
            child: item.child,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Himpunan teks yang terpangkas pada layar yang sedang terpasang.
///
/// Dua cara teks bisa hilang, dan keduanya harus diukur dengan layout yang
/// SAMA dengan yang dipakai `RenderParagraph`:
/// - `maxLines`/`ellipsis` → `TextPainter.didExceedMaxLines`. `TextPainter`
///   tidak punya `softWrap`; satu baris paksa dibuat dengan melebarkan
///   `maxWidth` ke tak hingga, jadi itulah yang dikirim ke `layout()` di sini.
/// - satu baris paksa (`softWrap: false`) yang lebih lebar dari jatahnya →
///   kotak paragraph sudah lebih lebar dari ruang yang diberikan, dan sisa
///   glyphnya dipotong saat paint. `didExceedMaxLines` buta terhadap ini.
Set<String> _pangkasTerpasang() {
  final hasil = <String>{};
  for (final element in find.byType(RichText).evaluate()) {
    final rich = element.widget as RichText;
    final box = element.renderObject;
    if (box is! RenderParagraph) {
      continue;
    }
    final tersedia = box.constraints.maxWidth.isFinite
        ? box.constraints.maxWidth
        : box.size.width;
    final pelukis = TextPainter(
      text: rich.text,
      textAlign: rich.textAlign,
      textDirection: rich.textDirection ?? TextDirection.ltr,
      locale: rich.locale,
      maxLines: rich.maxLines,
      textWidthBasis: rich.textWidthBasis,
      textScaler: rich.textScaler,
      ellipsis: rich.overflow == TextOverflow.ellipsis ? '…' : null,
    )..layout(maxWidth: rich.softWrap ? tersedia : double.infinity);

    final melebar =
        !rich.softWrap &&
        box.size.width > tersedia + 0.5 &&
        rich.overflow != TextOverflow.visible;

    if (pelukis.didExceedMaxLines || melebar) {
      final teks = rich.text.toPlainText().trim();
      if (teks.isNotEmpty) {
        hasil.add(teks);
      }
    }
    pelukis.dispose();
  }
  return hasil;
}

Future<Set<String>> _pangkas(
  WidgetTester tester,
  KlapperGalleryCase item,
  ThemeMode mode,
  double skala,
) async {
  await _pasang(tester, item, mode, skala);
  final error = tester.takeException();
  expect(error, isNull, reason: 'layout pecah pada $skala×: $error');
  return _pangkasTerpasang();
}

/// Bingkai layar penuh: tidak ada Padding tambahan, karena layar membawa
/// paddingnya sendiri (§11: 16dp di ponsel).
Future<void> _pasangLayar(
  WidgetTester tester,
  Widget Function() layar,
  double skala,
) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: KlapperTheme.light(),
      darkTheme: KlapperTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(skala)),
        child: child!,
      ),
      home: layar(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<Set<String>> _pangkasLayar(
  WidgetTester tester,
  Widget Function() layar,
  double skala,
) async {
  await _pasangLayar(tester, layar, skala);
  final error = tester.takeException();
  expect(error, isNull, reason: 'layout pecah pada $skala×: $error');
  return _pangkasTerpasang();
}

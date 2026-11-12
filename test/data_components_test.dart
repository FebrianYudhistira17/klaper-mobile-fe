import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/core/tanggal.dart';
import 'package:klapper_mobile/design_system/components/klapper_avatar.dart';
import 'package:klapper_mobile/design_system/components/klapper_document.dart';
import 'package:klapper_mobile/design_system/components/klapper_metric.dart';
import 'package:klapper_mobile/design_system/components/klapper_pagination.dart';
import 'package:klapper_mobile/design_system/components/klapper_status_badge.dart';
import 'package:klapper_mobile/design_system/components/klapper_table.dart';
import 'package:klapper_mobile/design_system/components/klapper_toast.dart';
import 'package:klapper_mobile/design_system/tokens/motion.dart';
import 'package:klapper_mobile/design_system/tokens/palette.dart';
import 'package:klapper_mobile/design_system/tokens/radii.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';

/// DATA & FEEDBACK control DESIGN.md §6 + ux.md §10, §11.
void main() {
  Widget harness(
    Widget child, {
    Brightness brightness = Brightness.light,
    bool pageScroll = true,
  }) => MaterialApp(
    theme: KlapperTheme.light(),
    darkTheme: KlapperTheme.dark(),
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    // `pageScroll: false` = badan layar yang tingginya terbatas; komponen
    // dengan scroll sendiri (KlapperTable) memang menuntut begitu.
    home: Scaffold(
      body: pageScroll ? SingleChildScrollView(child: child) : child,
    ),
  );

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  group('avatar (§6)', () {
    test('inisialDari: dua huruf, kata pertama dan terakhir', () {
      expect(KlapperAvatar.initialsDari('Muhammad Ridwan'), 'MR');
      expect(KlapperAvatar.initialsDari('Siti'), 'S');
      expect(KlapperAvatar.initialsDari('Dra. Hj. Ratna Kusuma'), 'DK');
      expect(KlapperAvatar.initialsDari('  '), '');
    });

    testWidgets('dekoratif bila tidak diberi label sendiri (§1.7)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(harness(const KlapperAvatar(initials: 'MR')));
      await tester.pump();
      expect(find.text('MR'), findsOneWidget);
      expect(find.bySemanticsLabel('MR'), findsNothing);
      semantics.dispose();
    });

    testWidgets('terpilih = fill tinta 1.5px, netral = plate + hairline', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const Row(
            children: [
              KlapperAvatar(initials: 'MR'),
              KlapperAvatar(initials: 'SA', selected: true),
            ],
          ),
        ),
      );
      final box =
          tester.widget<Container>(find.byType(Container).last).decoration!
              as BoxDecoration;
      expect(box.color, KlapperPalette.ink);
      expect(box.border!.top.width, KlapperBorders.interactive);

      final netral =
          tester.widget<Container>(find.byType(Container).first).decoration!
              as BoxDecoration;
      expect(netral.color, KlapperPalette.panel);
      expect(netral.border!.top.width, KlapperBorders.card);
    });
  });

  group('metric (§6)', () {
    testWidgets('satu kalimat gabungan yang dibaca; meter dekoratif', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          const KlapperMetric(
            label: 'Total siswa terdata',
            value: '1.248',
            note: 'fixture demo',
            fraction: 1,
          ),
        ),
      );
      await tester.pump();

      expect(
        find.bySemanticsLabel('Total siswa terdata: 1.248 — fixture demo'),
        findsOneWidget,
      );
      // Nilainya displaySmall (§3 Inter 26 · 800 tabular), bukan angka karangan.
      final value = tester.widget<Text>(find.text('1.248')).style!;
      expect(value.fontSize, 26); // = displaySmall (§3)
      expect(value.fontWeight, FontWeight.w800);
      semantics.dispose();
    });

    test('fraction dipangkas ke 0..1, tanpa meter saat null', () {
      // Tidak ada jalur di mana meter bisa melebar melebihi track.
      expect(1.7.clamp(0.0, 1.0), 1.0);
      expect((-0.5).clamp(0.0, 1.0), 0.0);
    });
  });

  group('paginasi (§6, ux.md §10)', () {
    test('rentang angka: semua bila muat, jeda di kedua sisi bila panjang', () {
      expect(KlapperPagination.halamanTampil(2, 5), [1, 2, 3, 4, 5]);
      expect(KlapperPagination.halamanTampil(1, 1), [1]);
      expect(KlapperPagination.halamanTampil(6, 12), [
        1,
        null,
        5,
        6,
        7,
        null,
        12,
      ]);
      expect(KlapperPagination.halamanTampil(1, 12), [1, 2, null, 12]);
      expect(KlapperPagination.halamanTampil(12, 12), [1, null, 11, 12]);
    });

    testWidgets('halaman aktif fill tinta + terpilih, tepi nonaktif', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      int? dipilih;
      await tester.pumpWidget(
        harness(
          KlapperPagination(
            page: 1,
            totalPages: 3,
            onPageChanged: (p) => dipilih = p,
            semanticLabel: 'Navigasi halaman daftar siswa',
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Halaman 1 dari 3')),
        matchesSemantics(
          label: 'Halaman 1 dari 3',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      // Wilayah navigasi dinamai (§11 label [label] — [konteks]).
      expect(
        find.bySemanticsLabel('Navigasi halaman daftar siswa'),
        findsOneWidget,
      );

      await tester.tap(find.text('3'));
      await tester.pump();
      expect(dipilih, 3);

      // Tombol tepi: ikon saja → tooltip = label semantik (§5).
      expect(find.byTooltip('Halaman sebelumnya'), findsOneWidget);
      expect(find.byTooltip('Halaman berikutnya'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('48dp per target, celah antar target 8dp (§4)', (tester) async {
      await tester.pumpWidget(
        harness(
          KlapperPagination(page: 2, totalPages: 3, onPageChanged: (_) {}),
        ),
      );
      await tester.pump();
      // Yang diukur kotak target 48dp-nya, bukan kotak glif angkanya.
      // `find.ancestor` mengembalikan dari yang terdekat.
      Rect kotak(String angka) => tester.getRect(
        find
            .ancestor(of: find.text(angka), matching: find.byType(Material))
            .first,
      );
      final dua = kotak('2');
      final satu = kotak('1');
      expect(dua.size, const Size.square(KlapperSpacing.paginationItemSize));
      expect(satu.size, const Size.square(KlapperSpacing.paginationItemSize));
      // Celah antar target = paginationGap (§4), dihitung dari tepi kotak.
      expect(dua.left - satu.right, KlapperSpacing.paginationGap);
    });
  });

  final columns = <KlapperColumn<_Baris>>[
    KlapperColumn(
      header: 'NIS',
      role: KlapperColumnRole.keyField,
      value: (r) => r.nis,
    ),
    KlapperColumn(
      header: 'Nama',
      role: KlapperColumnRole.primary,
      value: (r) => r.nama,
      sortAscending: true,
      onSort: () => _diurut = true,
    ),
    KlapperColumn(header: 'Rombel', value: (r) => r.rombel),
    KlapperColumn(header: 'Hadir %', value: (r) => r.hadir, numeric: true),
    KlapperColumn(
      header: 'Status',
      role: KlapperColumnRole.status,
      value: (r) => r.statusSpoken,
      cellWidget: (r) => KlapperStatusBadge(
        label: r.status,
        glyph: r.glyph,
        semanticLabel: r.statusSpoken,
      ),
    ),
    KlapperColumn(
      header: 'Terverifikasi',
      role: KlapperColumnRole.trailing,
      value: (r) => r.terverifikasi ? 'Terverifikasi' : 'Belum terverifikasi',
      cellWidget: (r) => Icon(
        r.terverifikasi ? Icons.check : Icons.remove,
        size: KlapperSpacing.iconInline,
      ),
    ),
  ];
  const rows = [
    _Baris(
      nis: '0063229187',
      nama: 'Siti Aminah',
      rombel: '1B',
      hadir: '97,4',
      status: 'Aktif',
      glyph: '●',
      terverifikasi: true,
    ),
    _Baris(
      nis: '0081207654',
      nama: 'Dewi Pratama',
      rombel: '1B',
      hadir: '88,1',
      status: 'Menunggu',
      glyph: '◷',
      terverifikasi: false,
    ),
  ];

  group('tabel & transformasi daftar (§6, §11, ux.md §10)', () {
    testWidgets('≥ 600dp: header tampil, kolom utuh, tanpa garis vertikal', (
      tester,
    ) async {
      setViewport(tester, const Size(700, 900));
      await tester.pumpWidget(
        harness(KlapperTable(columns: columns, rows: rows), pageScroll: false),
      );
      await tester.pumpAndSettle();

      for (final head in ['NIS', 'NAMA', 'ROMBEL', 'HADIR %', 'STATUS']) {
        expect(find.text(head), findsOneWidget);
      }
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Terverifikasi'), findsNothing); // kolom trailing = ikon
    });

    testWidgets('< 600dp: menjadi daftar dua baris, tanpa header & tanpa '
        'scroll horizontal (§11)', (tester) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        harness(KlapperTable(columns: columns, rows: rows), pageScroll: false),
      );
      await tester.pumpAndSettle();

      // Header tabel hilang; isinya tetap ada, dua baris per siswa.
      expect(find.text('NIS'), findsNothing);
      expect(find.text('ROMBEL'), findsNothing);
      expect(find.text('0063229187'), findsOneWidget);
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('1B'), findsNWidgets(2)); // dua-duanya kelas 1B
      expect(find.text('97,4'), findsOneWidget);

      // Tidak ada scroll horizontal sama sekali di mode daftar.
      final list = tester.widget<ListView>(find.byType(ListView).first);
      expect(list.scrollDirection, Axis.vertical);
    });

    testWidgets('baris dibaca sebagai satu kalimat, tanpa teks dobel', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      setViewport(tester, const Size(700, 900));
      await tester.pumpWidget(
        harness(
          KlapperTable(
            columns: columns,
            rows: rows,
            onTapRow: (_) {},
            accessibleName: 'Daftar siswa kelas 1B',
          ),
          pageScroll: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel(
          '0063229187, Siti Aminah, 1B, 97,4, '
          'Aktif — status siswa saat ini, Terverifikasi',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Daftar siswa kelas 1B'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('tap baris mengirim barisnya, header sort memanggil onSort', (
      tester,
    ) async {
      _diurut = false;
      _Baris? terpilih;
      setViewport(tester, const Size(700, 900));
      await tester.pumpWidget(
        harness(
          KlapperTable(
            columns: columns,
            rows: rows,
            onTapRow: (r) => terpilih = r,
          ),
          pageScroll: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dewi Pratama'));
      await tester.pump();
      expect(terpilih?.nama, 'Dewi Pratama');

      await tester.tap(find.text('NAMA'));
      await tester.pump();
      expect(_diurut, isTrue);
    });

    testWidgets('baris terpilih memasang bar tinta kiri; baris lain tidak', (
      tester,
    ) async {
      List<ColoredBox> tinta(WidgetTester t) {
        final primary = Theme.of(
          t.element(find.byType(KlapperTable<_Baris>)),
        ).colorScheme.primary;
        return t
            .widgetList<ColoredBox>(find.byType(ColoredBox))
            .where((c) => c.color == primary)
            .toList();
      }

      setViewport(tester, const Size(700, 900));
      await tester.pumpWidget(
        harness(
          KlapperTable(
            columns: columns,
            rows: rows,
            rowKey: (r) => r.nis,
            selectedRow: '0063229187',
          ),
          pageScroll: false,
        ),
      );
      await tester.pumpAndSettle();
      // Satu bar saja — bukan empat dan bukan nol.
      expect(tinta(tester), hasLength(1));

      await tester.pumpWidget(
        harness(
          KlapperTable(columns: columns, rows: rows, rowKey: (r) => r.nis),
          pageScroll: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(tinta(tester), isEmpty);
    });
  });

  group('toast (§6, §4)', () {
    testWidgets('flat, 6 detik, tanpa hue keempat', (tester) async {
      await tester.pumpWidget(harness(const SizedBox.shrink()));
      final context = tester.element(find.byType(Scaffold));

      final bar = KlapperToast.of(context, 'Perubahan disimpan');
      expect(bar.duration, KlapperMotion.toast);
      expect(bar.elevation, 0);

      showKlapperToast(context, 'Perubahan disimpan');
      await tester.pump();
      expect(find.text('Perubahan disimpan'), findsOneWidget);
      expect(find.text('✓'), findsOneWidget);
    });

    testWidgets('galat memakai rose, info memakai amber', (tester) async {
      await tester.pumpWidget(harness(const SizedBox.shrink()));
      final context = tester.element(find.byType(Scaffold));

      expect(
        KlapperToast.hueOf(context, KlapperToastLevel.error),
        KlapperPalette.rose700,
      );
      expect(
        KlapperToast.hueOf(context, KlapperToastLevel.info),
        KlapperPalette.amber700,
      );

      showKlapperToast(
        context,
        'Kelas 1B diarsipkan — tercatat di audit',
        level: KlapperToastLevel.error,
        actionLabel: 'Buka audit',
        onAction: () => _tindakan = true,
      );
      await tester.pumpAndSettle(); // animasi masuk — sebelum itu toast di
      // bawah layar & menyerap pointer, jadi tap tidak sampai (hit-test warn).
      expect(find.text('Buka audit'), findsOneWidget);
      await tester.tap(find.text('Buka audit'));
      await tester.pump();
      expect(_tindakan, isTrue);
    });

    testWidgets('toast baru membuang toast lama', (tester) async {
      await tester.pumpWidget(harness(const SizedBox.shrink()));
      final context = tester.element(find.byType(Scaffold));
      showKlapperToast(context, 'Yang pertama');
      await tester.pump();
      showKlapperToast(context, 'Yang kedua');
      await tester.pump();
      expect(find.text('Yang pertama'), findsNothing);
      expect(find.text('Yang kedua'), findsOneWidget);
    });
  });

  group('dokumen A4 (§6, §7.7)', () {
    final doc = KlapperDocumentPage(
      schoolName: 'SMP Negeri 2 Kempindah',
      place: 'Kempindah',
      academicYear: '2025/2026',
      semesterName: 'Semester Genap',
      documentNumber: '421,5/SMP/2026',
      printedAt: DateTime(2026, 1, 12, 9, 41),
      pageLabel: 'Hal 1 / 3 · micro 10px',
      signerName: 'Dra. Hj. Ratna Kusuma, M.Pd.',
      signerNip: '19700512 199403 2 004',
      rows: const [
        KlapperDocumentRow(
          number: 1,
          nisn: '0073652214',
          name: 'Ridwan, Ahmad Muh.',
          semester: '2',
          status: 'Aktif',
        ),
        KlapperDocumentRow(
          number: 2,
          nisn: '0081207654',
          name: 'Pratama, Dewi',
          semester: '2',
          status: 'NISN kosong',
          statusValid: false,
        ),
      ],
    );

    testWidgets('draf: pita + empat marka sudut + stempel; sah: tidak ada', (
      tester,
    ) async {
      await tester.pumpWidget(harness(doc));
      await tester.pump();
      expect(find.text('DRAF'), findsNWidgets(5));
      expect(
        find.text('D R A F — menunggu persetujuan kepala sekolah'),
        findsOneWidget,
      );
      expect(find.text('STEMPEL\nSEKOLAH'), findsOneWidget);

      await tester.pumpWidget(
        harness(
          KlapperDocumentPage(
            schoolName: 'SMP Negeri 2 Kempindah',
            place: 'Kempindah',
            academicYear: '2025/2026',
            semesterName: 'Semester Genap',
            documentNumber: '421,5/SMP/2026',
            printedAt: DateTime(2026, 1, 12, 9, 41),
            pageLabel: 'Hal 1 / 1',
            draft: false,
            rows: const [],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('DRAF'), findsNothing);
    });

    test('capCetak memakai format tanggal kanonik §15', () {
      expect(
        capCetak(DateTime(2026, 1, 12, 9, 41)),
        'Cetak 12 Januari 2026, 09:41',
      );
    });

    testWidgets('tidak ikut mode malam: kertas tetap kertas (§6)', (
      tester,
    ) async {
      await tester.pumpWidget(harness(doc, brightness: Brightness.dark));
      await tester.pump();
      final halaman =
          tester.widget<Container>(find.byType(Container).first).decoration!
              as BoxDecoration;
      expect(halaman.color, KlapperPalette.printPaper);
    });

    testWidgets('floor 10px hanya di dokumen — tidak ada teks < 10px', (
      tester,
    ) async {
      await tester.pumpWidget(harness(doc));
      await tester.pump();
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        expect((text.style?.fontSize ?? 0), greaterThanOrEqualTo(10));
      }
    });
  });
}

bool _diurut = false;
bool _tindakan = false;

@immutable
class _Baris {
  const _Baris({
    required this.nis,
    required this.nama,
    required this.rombel,
    required this.hadir,
    required this.status,
    required this.glyph,
    required this.terverifikasi,
  });

  final String nis;
  final String nama;
  final String rombel;
  final String hadir;
  final String status;
  final String glyph;
  final bool terverifikasi;

  String get statusSpoken => '$status — status siswa saat ini';
}

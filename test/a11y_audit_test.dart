import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/components/klapper_button.dart';
import 'package:klapper_mobile/design_system/components/klapper_choices.dart';
import 'package:klapper_mobile/design_system/components/klapper_controls.dart';
import 'package:klapper_mobile/design_system/components/klapper_date_field.dart';
import 'package:klapper_mobile/design_system/components/klapper_list_row.dart';
import 'package:klapper_mobile/design_system/components/klapper_metric.dart';
import 'package:klapper_mobile/design_system/components/klapper_pagination.dart';
import 'package:klapper_mobile/design_system/components/klapper_select.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_app_bar.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_bottom_nav.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_headings.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_tabs.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/gallery/klapper_gallery.dart';
import 'support/semantik.dart';

/// AUDIT AKSESIBILITAS — Minggu 3 QA.
///
/// Yang diuji bukan "komponen punya parameter label", tapi **yang terukur di
/// layar**: ukuran kotak sentuh yang benar-benar dilayout dan label yang
/// benar-benar sampai ke pohon semantik. Test per-komponen bisa lolos sambil
/// membawa target 32dp, selama angkanya tertulis di token — audit ini menutup
/// celah itu.
///
/// Aturan yang ditegakkan (DESIGN.md §4/§5, ux.md §5):
/// - target sentuh 48dp; satu pengecualian ber-justifikasi: chip 40dp, dan ia
///   hanya sah bila berjarak ≥8dp dari target lain (SC 2.5.8);
/// - ikon-tombol = [kata kerja] + [objek], dan tooltip = label semantik;
/// - tidak ada node yang bisa diketuk tanpa label — pembaca layar tidak boleh
///   bertemu "tombol" tanpa nama.
///
/// Semua jalan di atas `klapperGallerySections`, daftar contoh yang sama
/// dengan galeri dan golden: tidak ada daftar kedua yang bisa tertinggal.
void main() {
  /// Kontrol yang sisi luarnya bukan `InkWell`/`IconButton` (tombol Material,
  /// field, baris daftar) — yang dihitung tinggi kotak yang dilayout.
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
    testWidgets('target sentuh terukur ≥48dp · $namaMode', (tester) async {
      final masalah = <String>[];

      for (final section in klapperGallerySections) {
        for (final item in section.cases) {
          await _pasang(tester, item, tema);
          final di = '${section.title} · ${item.caption}';

          // (a) yang benar-benar bisa diketuk.
          for (final finder in [
            find.byType(InkWell),
            find.byType(IconButton),
          ]) {
            for (final element in finder.evaluate()) {
              final widget = element.widget;
              final aktif = widget is InkWell
                  ? widget.onTap != null || widget.onLongPress != null
                  : widget is IconButton && widget.onPressed != null;
              if (!aktif) continue;

              final ukuran = _ukuran(element);
              final chip = _berleluasa(element, KlapperFilterChip);
              final batas = chip
                  ? KlapperSpacing.chipHeight
                  : KlapperSpacing.touchTarget;
              if (ukuran.width < batas || ukuran.height < batas) {
                masalah.add(
                  '${widget.runtimeType} ${_format(ukuran)} < ${batas}dp [$di]'
                  '${chip ? ' (chip)' : ''}',
                );
              }
              if (chip && !_berjarakCukup(tester, element)) {
                masalah.add(
                  'chip 40dp menempel <8dp ke tetangga — pengecualian '
                  'SC 2.5.8 gugur [$di]',
                );
              }
            }
          }

          // (b) kontrol tanpa InkWell/IconButton di sisi luar.
          for (final tipe in kontrolTinggi) {
            for (final element in find.byType(tipe).evaluate()) {
              final ukuran = _ukuran(element);
              if (ukuran.height < KlapperSpacing.touchTarget) {
                masalah.add(
                  '${element.widget.runtimeType} tinggi '
                  '${ukuran.height.toStringAsFixed(1)}dp < 48dp [$di]',
                );
              }
            }
          }
        }
      }

      expect(
        masalah,
        isEmpty,
        reason: 'target sentuh di bawah §4:\n${masalah.join('\n')}',
      );
    });

    testWidgets('ikon-tombol punya tooltip = label semantik · $namaMode', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final masalah = <String>[];

      for (final section in klapperGallerySections) {
        for (final item in section.cases) {
          await _pasang(tester, item, tema);
          final di = '${section.title} · ${item.caption}';
          final pohon = pohonSemantik();

          for (final element in find.byType(IconButton).evaluate()) {
            final tombol = element.widget as IconButton;
            final tooltip = tombol.tooltip;
            if (tooltip == null || tooltip.trim().isEmpty) {
              masalah.add('IconButton tanpa tooltip [$di]');
              continue;
            }
            // ux.md §5: kata kerja + objek. Satu kata bukan nama aksi.
            if (tooltip.trim().split(RegExp(r'\s+')).length < 2) {
              masalah.add(
                'tooltip "$tooltip" bukan [kata kerja]+[objek] [$di]',
              );
            }
            // Pembaca layar membacakan `label` ATAU `tooltip` node — `IconButton`
            // Material menaruh tooltipnya di `tooltip`, bukan di `label`, jadi
            // mencari lewat `find.bySemanticsLabel` saja akan selalu gagal.
            if (!pohon.any(
              (d) => d.label.contains(tooltip) || d.tooltip.contains(tooltip),
            )) {
              masalah.add('tooltip "$tooltip" tidak sampai ke semantik [$di]');
            }
          }

          for (final element in find.byType(KlapperAppBarAction).evaluate()) {
            final aksi = element.widget as KlapperAppBarAction;
            if (aksi.tooltip.trim().isEmpty) {
              masalah.add('KlapperAppBarAction tanpa tooltip [$di]');
            }
          }
        }
      }

      handle.dispose();
      expect(
        masalah,
        isEmpty,
        reason: 'label ikon melanggar §5:\n${masalah.join('\n')}',
      );
    });

    testWidgets('tidak ada target diketuk tanpa label · $namaMode', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final masalah = <String>[];

      for (final section in klapperGallerySections) {
        for (final item in section.cases) {
          await _pasang(tester, item, tema);

          for (final data in pohonSemantik()) {
            final bisaDiketuk =
                data.hasAction(SemanticsAction.tap) ||
                data.hasAction(SemanticsAction.longPress);
            final bernama =
                data.label.trim().isNotEmpty || data.tooltip.trim().isNotEmpty;
            if (bisaDiketuk && !bernama) {
              masalah.add(
                'node ${data.label.isEmpty ? '(kosong)' : data.label} bisa '
                'diketuk tanpa label [${section.title} · ${item.caption}]',
              );
            }
          }
        }
      }

      handle.dispose();
      expect(
        masalah,
        isEmpty,
        reason: 'pohon semantik buta:\n${masalah.join('\n')}',
      );
    });
  }

  testWidgets(
    'tepat satu h1 di layar galeri; seksi adalah heading (DESIGN.md §3)',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: KlapperTheme.light(),
          home: const Scaffold(body: KlapperGallery()),
        ),
      );
      await tester.pump();

      // Heading pertama dibangun sebelum gulir; h1 hanya satu dan ia tinggal di
      // badan layar, bukan di app bar (yang sudah excludeHeaderSemantics).
      expect(find.byType(KlapperPageHeading), findsOneWidget);
      expect(find.byType(KlapperSectionHeading), findsWidgets);
    },
  );
}

Future<void> _pasang(
  WidgetTester tester,
  KlapperGalleryCase item,
  ThemeMode mode,
) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: KlapperTheme.light(),
      darkTheme: KlapperTheme.dark(),
      themeMode: mode,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(KlapperSpacing.s24),
            child: item.child,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Size _ukuran(Element element) => (element.renderObject! as RenderBox).size;

String _format(Size size) =>
    '${size.width.toStringAsFixed(0)}×${size.height.toStringAsFixed(0)}';

bool _berleluasa(Element element, Type leluhur) {
  var ada = false;
  element.visitAncestorElements((a) {
    if (a.widget.runtimeType == leluhur) {
      ada = true;
      return false;
    }
    return true;
  });
  return ada;
}

/// Jarak ≥8dp ke target lain — syarat pengecualian chip di §4 / SC 2.5.8.
/// Kotak chip diperluas 8dp ke segala arah; kalau hasil perluasannya masih
/// menyentuh target lain, jaraknya sebenarnya kurang dari 8dp.
bool _berjarakCukup(WidgetTester tester, Element chip) {
  final k = _rect(tester, chip);
  final rawan = Rect.fromLTRB(
    k.left - KlapperSpacing.targetGap,
    k.top - KlapperSpacing.targetGap,
    k.right + KlapperSpacing.targetGap,
    k.bottom + KlapperSpacing.targetGap,
  );
  for (final tetangga in find.byType(InkWell).evaluate()) {
    if (tetangga == chip) continue;
    if (rawan.overlaps(_rect(tester, tetangga))) return false;
  }
  return true;
}

Rect _rect(WidgetTester tester, Element element) {
  final box = element.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

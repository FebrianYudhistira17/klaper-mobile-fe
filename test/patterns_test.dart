import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/patterns/klapper_app_bar.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_bottom_nav.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_form_section.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_headings.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_tabs.dart';
import 'package:klapper_mobile/design_system/tokens/palette.dart';
import 'package:klapper_mobile/design_system/tokens/radii.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/design_system/tokens/typography.dart';

/// POLA navigasi DESIGN.md §7 + ux.md §12.
void main() {
  Widget harness(Widget child, {Brightness brightness = Brightness.light}) =>
      MaterialApp(
        theme: KlapperTheme.light(),
        darkTheme: KlapperTheme.dark(),
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        home: child,
      );

  group('app bar (§7)', () {
    testWidgets('64dp; judul di atas, meta 12px di bawahnya', (tester) async {
      await tester.pumpWidget(
        harness(
          const Scaffold(
            appBar: KlapperAppBar(
              title: 'Klapper Kelas 1',
              subtitle: '32 siswa · TA 2025/2026',
            ),
            body: SizedBox(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(AppBar)).height,
        greaterThanOrEqualTo(KlapperSpacing.appBarHeight),
      );
      expect(find.text('Klapper Kelas 1'), findsOneWidget);

      // Meta tidak boleh turun di bawah floor §1.8.
      final meta = tester
          .widget<Text>(find.text('32 siswa · TA 2025/2026'))
          .style!;
      expect(meta.fontSize, KlapperTypography.floor);
    });

    testWidgets('judul app bar bukan h1 — h1 tetap satu, di badan (§3)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          const Scaffold(
            appBar: KlapperAppBar(title: 'Siswa'),
            body: KlapperPageHeading(label: 'Siti Aminah'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Siswa')),
        matchesSemantics(label: 'Siswa', isHeader: false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Siti Aminah')),
        matchesSemantics(label: 'Siti Aminah', isHeader: true),
      );
      expect(find.byType(KlapperPageHeading), findsOneWidget);
      semantics.dispose();
    });

    test('tab di bawah app bar ikut dihitung dalam tinggi', () {
      const tabs = KlapperTabs(controller: null, labels: ['A', 'B']);
      const bar = KlapperAppBar(title: 'Klapper', bottom: tabs);
      expect(
        bar.preferredSize.height,
        KlapperSpacing.appBarHeight + tabs.preferredSize.height,
      );
    });
  });

  group('bottom nav (§7, ux.md §12)', () {
    test('lima tujuan, nama dan urutan persis dokumen', () {
      expect(KlapperNavGoals.semua.map((d) => d.label), [
        'Beranda',
        'Cari',
        'Persetujuan',
        'Klapper',
        'Akun',
      ]);
    });

    testWidgets('64dp per item, penanda aktif bar tinta 18×2', (tester) async {
      int? dipilih;
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: const SizedBox(),
            bottomNavigationBar: KlapperBottomNav(
              destinations: KlapperNavGoals.semua,
              index: 3,
              onSelect: (i) => dipilih = i,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<KlapperBottomNav>(find.byType(KlapperBottomNav))
            .preferredSize
            .height,
        KlapperSpacing.navBarHeight,
      );
      expect(
        tester.getSize(find.byType(KlapperBottomNav)).height,
        KlapperSpacing.navBarHeight,
      );

      // Label floor §1.8 menang atas spesimen 11px.
      expect(
        tester.widget<Text>(find.text('Klapper')).style!.fontSize,
        KlapperTypography.floor,
      );

      // Satu penanda saja, dan ukurannya token §7 (18×2).
      final penanda = find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.width == KlapperSpacing.navIndicatorWidth &&
            w.height == KlapperSpacing.navIndicatorHeight,
      );
      expect(penanda, findsOneWidget);

      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();
      expect(dipilih, 1);
    });

    testWidgets('tujuan dibaca dengan keadaan terpilih, wilayah bernama', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: const SizedBox(),
            bottomNavigationBar: KlapperBottomNav(
              destinations: KlapperNavGoals.semua,
              index: 2,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Persetujuan')),
        matchesSemantics(
          label: 'Persetujuan',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          // InkWell memasang fokus selain tap (Flutter 3.38, temuan Batch 1 #5).
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      // Nama tujuan tidak diucapkan dua kali: satu node untuk item ini.
      expect(find.bySemanticsLabel('Persetujuan'), findsOneWidget);
      // Nama wilayah boleh membawa isi yang terserap, asalkan diawali namanya.
      expect(find.bySemanticsLabel(RegExp('^Navigasi bawah')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('mode malam: aktif = bone, bukan hue keempat (§2.2)', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: const SizedBox(),
            bottomNavigationBar: KlapperBottomNav(
              destinations: KlapperNavGoals.semua,
              index: 0,
              onSelect: (_) {},
            ),
          ),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
        KlapperPalette.nightBone,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.person_outline)).color,
        KlapperPalette.mist200,
      );
    });
  });

  group('tabs (§7)', () {
    Widget ber(PreferredSizeWidget child) => DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Klapper'), bottom: child),
        body: const TabBarView(children: [SizedBox(), SizedBox()]),
      ),
    );

    testWidgets('garis bawah tinta 2px, tab 48dp, tanpa warna', (tester) async {
      await tester.pumpWidget(
        harness(
          ber(
            const KlapperTabs(
              controller: null,
              labels: ['Ringkasan', 'Mutasi'],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bar = tester.widget<TabBar>(find.byType(TabBar));
      expect(bar.indicatorWeight, KlapperBorders.tabIndicator);
      expect(
        tester.widget<Tab>(find.byType(Tab).first).height,
        KlapperSpacing.tabBarHeight,
      );
      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Mutasi'), findsOneWidget);
    });

    testWidgets('tiap tab berdiri sendiri di pembaca layar', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          ber(
            const KlapperTabs(
              controller: null,
              labels: ['Ringkasan', 'Mutasi'],
              accessibleName: 'Konten klapper',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Material menempelkan petunjuk posisi ("Tab 2 of 2") setelah label tab,
      // jadi pencariannya memakai RegExp berjangkar depan.
      expect(find.bySemanticsLabel(RegExp('^Mutasi')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Konten klapper')), findsOneWidget);
      semantics.dispose();
    });
  });

  group('form section (§6, §11)', () {
    testWidgets('label di atas isi dengan jarak 8dp; heading = h2', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(KlapperSpacing.s16),
              child: KlapperFormSection(
                label: 'Identitas',
                children: [KlapperPageHeading(label: 'Siti Aminah')],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Teks heading = label yang sama, di node yang sama.
      final judul = tester.getRect(find.text('Identitas'));
      final isi = tester.getRect(find.text('Siti Aminah'));
      expect(isi.top - judul.bottom, KlapperSpacing.s8);

      expect(
        tester.getSemantics(find.byType(KlapperSectionHeading)),
        matchesSemantics(label: 'Identitas', isHeader: true),
      );
      semantics.dispose();
    });
  });
}

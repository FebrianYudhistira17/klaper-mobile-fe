import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/core/tanggal.dart';
import 'package:klapper_mobile/design_system/components/klapper_focus_ring.dart';
import 'package:klapper_mobile/design_system/components/klapper_status_map.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_headings.dart';
import 'package:klapper_mobile/design_system/tokens/focus.dart';
import 'package:klapper_mobile/design_system/tokens/palette.dart';
import 'package:klapper_mobile/design_system/tokens/radii.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/design_system/tokens/typography.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/screens/detail_siswa_screen.dart';

import 'support/contrast.dart';
import 'support/penyedia_uji.dart';

/// Guard Edisi III.1 — angka yang dokumen kunci dan tidak boleh meluruh ke
/// default Material saat komponen berikutnya dibangun (minggu 2).
void main() {
  group('pemetaan 10 status (ux.md §9.1 + DESIGN.md §5)', () {
    // Tabel salinan dokumen — kalau baris ini berubah, dokumen harus berubah
    // lebih dulu.
    const expected = <SiswaStatus, (String, BadgeLevel, String)>{
      SiswaStatus.calon: ('Calon', BadgeLevel.quiet, '○'),
      SiswaStatus.aktif: ('Aktif', BadgeLevel.inverse, '●'),
      SiswaStatus.cuti: ('Cuti', BadgeLevel.outline, '◷'),
      SiswaStatus.skorsing: ('Skorsing', BadgeLevel.struck, '!'),
      SiswaStatus.lulus: ('Lulus', BadgeLevel.solid, '✓'),
      SiswaStatus.pindahKeluar: ('Pindah keluar', BadgeLevel.solid, '→'),
      SiswaStatus.mengundurkanDiri: (
        'Mengundurkan diri',
        BadgeLevel.solid,
        '→',
      ),
      SiswaStatus.dikeluarkan: ('Dikeluarkan', BadgeLevel.struck, '⊘'),
      SiswaStatus.putusSekolah: ('Putus sekolah', BadgeLevel.solid, '⏸'),
      SiswaStatus.meninggalDunia: ('Meninggal dunia', BadgeLevel.solid, '✝'),
    };

    test('sepuluh nilai, tidak ada status tanpa pemetaan', () {
      expect(SiswaStatus.values, hasLength(10));
      expect(expected.keys, hasLength(10));
    });

    test('label · level · glyph = tabel dokumen', () {
      for (final status in SiswaStatus.values) {
        final want = expected[status]!;
        expect(status.label, want.$1, reason: '$status label');
        expect(status.level, want.$2, reason: '$status level');
        expect(status.glyph, want.$3, reason: '$status glyph');
      }
    });

    test('PUTUS_SEKOLAH satu-satunya solid amber (§9.1)', () {
      expect(SiswaStatus.putusSekolah.hue, KlapperPalette.amber700);
    });

    test('label semantik dibaca "[label] — [konteks]" (§5)', () {
      expect(SiswaStatus.aktif.spokenLabel, 'Aktif — status siswa saat ini');
      expect(
        SiswaStatus.calon.spokenLabel,
        'Calon — data lengkap, menunggu aktivasi',
      );
      for (final status in SiswaStatus.values) {
        expect(status.spokenLabel, startsWith(status.label));
        expect(
          status.spokenLabel.contains('—'),
          isTrue,
          reason: '$status tanpa konteks',
        );
      }
    });

    testWidgets('setiap badge terrender di dua mode tanpa pengecualian', (
      tester,
    ) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: KlapperTheme.light(),
            darkTheme: KlapperTheme.dark(),
            themeMode: mode,
            home: Scaffold(
              body: Column(
                children: [for (final s in SiswaStatus.values) s.badge()],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$mode');
        expect(find.byType(KlapperStatusBadge), findsNWidgets(10));
      }
    });

    test('glyph tidak pernah sendirian: triple + label (§1.7)', () {
      // Masing-masing status punya level (fill/border) dan label Indonesia.
      for (final status in SiswaStatus.values) {
        final badge = status.badge();
        expect(badge.label, isNotEmpty);
        expect(badge.glyph, isNotEmpty);
      }
    });
  });

  group('indikator fokus (DESIGN.md §4, SC 2.4.7 & 1.4.11)', () {
    test('cincin 2px dengan offset 2px', () {
      expect(KlapperFocus.ringWidth, 2.0);
      expect(KlapperFocus.ringOffset, 2.0);
    });

    test('border fokus ≥ 3:1 terhadap latar di kedua mode', () {
      expect(
        contrastRatio(
          KlapperFocus.border(Brightness.light).color,
          KlapperPalette.paper,
        ),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        contrastRatio(
          KlapperFocus.border(Brightness.dark).color,
          KlapperPalette.night,
        ),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('border fokus 1.5px tinta / bone, bukan hairline', () {
      expect(KlapperFocus.border(Brightness.light).color, KlapperPalette.ink);
      expect(
        KlapperFocus.border(Brightness.light).width,
        KlapperBorders.interactive,
      );
      expect(
        KlapperFocus.border(Brightness.dark).color,
        KlapperPalette.nightBone,
      );
    });

    testWidgets('ThemeData memasang border fokus di input & menu', (
      tester,
    ) async {
      late ThemeData theme;
      await tester.pumpWidget(
        MaterialApp(
          theme: KlapperTheme.light(),
          home: Builder(
            builder: (context) {
              theme = Theme.of(context);
              return const Scaffold(body: TextField());
            },
          ),
        ),
      );

      final focused =
          theme.inputDecorationTheme.focusedBorder as OutlineInputBorder?;
      expect(focused, isNotNull, reason: 'input tanpa border fokus eksplisit');
      expect(focused!.borderSide.width, KlapperBorders.interactive);
      expect(focused.borderSide.color, KlapperPalette.ink);
      expect(
        focused.borderRadius,
        KlapperRadii.borderRadiusControl,
        reason: 'input radius 8 (§4), bukan pil',
      );
      final idle =
          theme.inputDecorationTheme.enabledBorder as OutlineInputBorder?;
      expect(idle, isNotNull, reason: 'input tanpa border idle eksplisit');
      expect(idle!.borderSide.width, KlapperBorders.card);
    });

    testWidgets('KlapperFocusRing hanya melingkar saat terfokus', (
      tester,
    ) async {
      const ringKey = Key('ring-under-test');
      Widget harness({required bool isFocused}) => MaterialApp(
        theme: KlapperTheme.light(),
        home: Scaffold(
          body: Center(
            child: KlapperFocusRing(
              key: ringKey,
              focused: isFocused,
              child: const SizedBox(width: 48, height: 48),
            ),
          ),
        ),
      );

      final ringBox = find.descendant(
        of: find.byKey(ringKey),
        matching: find.byType(DecoratedBox),
      );

      await tester.pumpWidget(harness(isFocused: false));
      expect(ringBox, findsNothing);

      await tester.pumpWidget(harness(isFocused: true));
      final ring = tester.widget<DecoratedBox>(ringBox);
      final decoration = ring.decoration as BoxDecoration;
      expect(decoration.border!.bottom.width, KlapperFocus.ringWidth);
      expect(
        decoration.borderRadius,
        KlapperFocus.radiusFor(KlapperRadii.borderRadiusControl),
      );
    });
  });

  group('tipografi & spasi (§1.8, §3, §4, §7)', () {
    test('tidak ada gaya teks di bawah floor 12px', () {
      for (final mode in [Brightness.light, Brightness.dark]) {
        final theme = KlapperTypography.textTheme(mode);
        final styles = <String, TextStyle?>{
          'displayLarge': theme.displayLarge,
          'displaySmall': theme.displaySmall,
          'headlineSmall': theme.headlineSmall,
          'titleMedium': theme.titleMedium,
          'titleSmall': theme.titleSmall,
          'bodyLarge': theme.bodyLarge,
          'bodyMedium': theme.bodyMedium,
          'bodySmall': theme.bodySmall,
          'labelLarge': theme.labelLarge,
          'labelMedium': theme.labelMedium,
          'labelSmall': theme.labelSmall,
        };
        for (final entry in styles.entries) {
          expect(
            entry.value!.fontSize,
            greaterThanOrEqualTo(KlapperTypography.floor),
            reason: '${entry.key} di bawah floor §1.8',
          );
        }
      }

      const extras = <String, TextStyle>{
        'badgeLabel': KlapperTypography.badgeLabel,
        'badgeGlyph': KlapperTypography.badgeGlyph,
        'tabLabelActive': KlapperTypography.tabLabelActive,
        'tabLabelRest': KlapperTypography.tabLabelRest,
        'controlLabel': KlapperTypography.controlLabel,
        'navLabelActive': KlapperTypography.navLabelActive,
        'navLabelRest': KlapperTypography.navLabelRest,
        'avatarInitial': KlapperTypography.avatarInitial,
        'paginationNumber': KlapperTypography.paginationNumber,
        'tableCell': KlapperTypography.tableCell,
        'tableCellNumeric': KlapperTypography.tableCellNumeric,
        'tableHeader': KlapperTypography.tableHeader,
      };
      for (final entry in extras.entries) {
        expect(
          entry.value.fontSize,
          greaterThanOrEqualTo(KlapperTypography.floor),
          reason: '${entry.key} di bawah floor §1.8',
        );
      }
    });

    test('kontrol tinggi minimal 48dp; chip & avatar 40dp (§4)', () {
      expect(KlapperSpacing.touchTarget, 48.0);
      expect(KlapperSpacing.inputHeight, 48.0);
      expect(KlapperSpacing.listRowHeight, 48.0);
      expect(KlapperSpacing.menuItemHeight, 48.0);
      expect(KlapperSpacing.tabBarHeight, 48.0);
      expect(KlapperSpacing.chipHeight, 40.0);
      expect(KlapperSpacing.avatarSize, 40.0);
      expect(KlapperSpacing.appBarHeight, 64.0);
      expect(KlapperSpacing.navBarHeight, 64.0);
    });

    test('celah antar target ≥ 8dp — syarat pengecualian SC 2.5.8 (§4)', () {
      expect(KlapperSpacing.targetGap, 8.0);
    });

    test('radius hanya 6/8/10/12 (§4)', () {
      expect(KlapperRadii.dense, 6.0);
      expect(KlapperRadii.control, 8.0);
      expect(KlapperRadii.card, 10.0);
      expect(KlapperRadii.overlay, 12.0);
    });
  });

  group('struktur heading & tanggal (§3, ux.md §15)', () {
    testWidgets('tepat satu h1 per layar kerja', (tester) async {
      await tester.pumpWidget(
        scopeUji(
          child: MaterialApp(
            theme: KlapperTheme.light(),
            home: DetailSiswaScreen(siswaId: FixtureSiswa.aktif.id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(KlapperPageHeading), findsOneWidget);
      expect(find.byType(KlapperSectionHeading), findsWidgets);
    });

    test('dd MMMM yyyy Indonesia, tanpa pengisian nol', () {
      expect(tanggalIndonesia(DateTime(2025, 8, 17)), '17 Agustus 2025');
      expect(tanggalIndonesia(DateTime(2026, 3, 9)), '9 Maret 2026');
      expect(tanggalIndonesia(DateTime(2026, 12, 1)), '1 Desember 2026');
    });

    test('dua belas nama bulan, tanpa loanword', () {
      expect(bulanPenuh, hasLength(12));
      expect(bulanPenuh[1], 'Februari');
      expect(bulanPenuh[5], 'Juni');
      expect(bulanPenuh[6], 'Juli');
    });
  });
}

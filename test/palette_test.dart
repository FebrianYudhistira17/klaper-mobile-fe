import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/tokens/palette.dart';

import 'support/contrast.dart';

void main() {
  const floor = 4.89;

  group('audit kontras WCAG (DESIGN.md §2.4)', () {
    test('ink/bone ≥ 15:1', () {
      expect(
        contrastRatio(KlapperPalette.ink, KlapperPalette.bone),
        greaterThanOrEqualTo(15.0),
      );
    });
    test('ink/paper', () {
      expect(
        contrastRatio(KlapperPalette.ink, KlapperPalette.paper),
        greaterThanOrEqualTo(floor),
      );
    });
    test('bone/night', () {
      expect(
        contrastRatio(KlapperPalette.nightBone, KlapperPalette.night),
        greaterThanOrEqualTo(15.0),
      );
    });
    test('navy-600/paper (metadata)', () {
      expect(
        contrastRatio(KlapperPalette.navy600, KlapperPalette.paper),
        greaterThanOrEqualTo(4.5),
      );
    });
    test('mist-200/night (teks sekunder mode malam)', () {
      expect(
        contrastRatio(KlapperPalette.mist200, KlapperPalette.night),
        greaterThanOrEqualTo(floor),
      );
    });
    test('teks status 700 di atas paper (mode terang)', () {
      for (final status in [
        KlapperPalette.emerald700,
        KlapperPalette.amber700,
        KlapperPalette.rose700,
      ]) {
        expect(
          contrastRatio(status, KlapperPalette.paper),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
    test('teks status 300 di atas night/kartu (mode malam)', () {
      for (final status in [
        KlapperPalette.emerald300,
        KlapperPalette.amber300,
        KlapperPalette.rose300,
      ]) {
        expect(
          contrastRatio(status, KlapperPalette.nightCard),
          greaterThanOrEqualTo(floor),
        );
      }
    });
    test('putih di atas fill solid status', () {
      for (final fill in [
        KlapperPalette.emerald700,
        KlapperPalette.amber700,
        KlapperPalette.rose700,
      ]) {
        expect(
          contrastRatio(KlapperPalette.onStatusFill, fill),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
    test('bone/night/panel (teks di atas panel)', () {
      expect(
        contrastRatio(KlapperPalette.nightBone, KlapperPalette.nightPanel),
        greaterThanOrEqualTo(floor),
      );
    });
    test('navy-700/bone (teks sekunder mode terang)', () {
      expect(
        contrastRatio(KlapperPalette.navy700, KlapperPalette.bone),
        greaterThanOrEqualTo(floor),
      );
    });
    test('nightBone/nightCard (teks di atas kartu mode malam)', () {
      expect(
        contrastRatio(KlapperPalette.nightBone, KlapperPalette.nightCard),
        greaterThanOrEqualTo(floor),
      );
    });
    test('mist-200/nightPanel (teks sekunder di panel malam)', () {
      expect(
        contrastRatio(KlapperPalette.mist200, KlapperPalette.nightPanel),
        greaterThanOrEqualTo(floor),
      );
    });
    test('ink/panel (teks di atas panel terang)', () {
      expect(
        contrastRatio(KlapperPalette.ink, KlapperPalette.panel),
        greaterThanOrEqualTo(floor),
      );
    });
    test('navy-600/bone (metadata di latar tulang)', () {
      expect(
        contrastRatio(KlapperPalette.navy600, KlapperPalette.bone),
        greaterThanOrEqualTo(4.5),
      );
    });
    test('hairline sengaja dekoratif — di bawah 3:1 (§2.4)', () {
      // Bukan kegagalan: garis rambut memang tidak boleh dibaca sebagai teks.
      // Test ini menjaga agar tidak ada yang "mengoreksi" hairline jadi gelap.
      final onPaper = Color.lerp(
        KlapperPalette.paper,
        KlapperPalette.ink,
        0.16,
      )!;
      expect(contrastRatio(onPaper, KlapperPalette.paper), lessThan(3.0));
    });
    test('border identifikasi kontrol selalu tinta, bukan hairline (§2.4)', () {
      expect(
        contrastRatio(KlapperPalette.ink, KlapperPalette.paper),
        greaterThanOrEqualTo(15.0),
      );
    });
  });

  group('hex §2 tidak berubah (guard drift)', () {
    const expected = <String, (int, int, int)>{
      'bone': (0xF7, 0xF4, 0xEC),
      'panel': (0xFB, 0xF9, 0xF4),
      'paper': (0xFD, 0xFC, 0xF8),
      'ink': (0x0B, 0x1E, 0x33),
      'navy800': (0x1E, 0x3A, 0x5F),
      'navy700': (0x33, 0x4E, 0x68),
      'navy600': (0x48, 0x65, 0x81),
      'navy500': (0x62, 0x7D, 0x98),
      'navy400': (0x82, 0x9A, 0xB1),
      'night': (0x0A, 0x1A, 0x2C),
      'nightPanel': (0x0F, 0x20, 0x36),
      'nightCard': (0x10, 0x23, 0x3A),
      'nightBone': (0xF2, 0xEF, 0xE6),
      'mist200': (0xBC, 0xCC, 0xDC),
      'emerald700': (0x04, 0x78, 0x57),
      'emerald300': (0x6E, 0xE7, 0xB7),
      'amber700': (0xB4, 0x53, 0x09),
      'amber300': (0xFC, 0xD3, 0x4D),
      'rose700': (0xBE, 0x12, 0x3C),
      'rose300': (0xFD, 0xA4, 0xAF),
    };

    final tokens = <String, Color>{
      'bone': KlapperPalette.bone,
      'panel': KlapperPalette.panel,
      'paper': KlapperPalette.paper,
      'ink': KlapperPalette.ink,
      'navy800': KlapperPalette.navy800,
      'navy700': KlapperPalette.navy700,
      'navy600': KlapperPalette.navy600,
      'navy500': KlapperPalette.navy500,
      'navy400': KlapperPalette.navy400,
      'night': KlapperPalette.night,
      'nightPanel': KlapperPalette.nightPanel,
      'nightCard': KlapperPalette.nightCard,
      'nightBone': KlapperPalette.nightBone,
      'mist200': KlapperPalette.mist200,
      'emerald700': KlapperPalette.emerald700,
      'emerald300': KlapperPalette.emerald300,
      'amber700': KlapperPalette.amber700,
      'amber300': KlapperPalette.amber300,
      'rose700': KlapperPalette.rose700,
      'rose300': KlapperPalette.rose300,
    };

    test('setiap token warna = hex yang tertulis di DESIGN.md §2', () {
      for (final entry in tokens.entries) {
        final want = expected[entry.key]!;
        final got = entry.value;
        expect(
          ((got.r * 255).round(), (got.g * 255).round(), (got.b * 255).round()),
          want,
          reason: '${entry.key} menyimpang dari hex §2',
        );
      }
    });
  });
}

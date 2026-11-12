import 'package:flutter/material.dart';

import 'palette.dart';
import 'radii.dart';

/// Indikator fokus terlihat — DESIGN.md §4 (SC 2.4.7 & 1.4.11, Edisi III.1).
///
/// Kontrol terfokus = **border tinta 1.5px + ring 12% ink, tebal 2px, offset
/// 2px**. Kriteria 3:1 terhadap warna sekitar dipikul border tinta (15,3:1
/// terhadap paper); ring hanya penebalan dan tidak pernah sendirian jadi
/// penanda. Di mode malam border fokus = bone.
///
/// Catatan divergensi: specimen web memakai `shadow 0 0 0 3px rgba(ink,0.12)`
/// (tanpa offset). DESIGN.md §4 edisi III.1 menyebut tebal 2px + offset 2px,
/// dan dokumen menentukan penampilan — angka dokumen yang dipakai.
abstract final class KlapperFocus {
  static const double ringWidth = 2.0;
  static const double ringOffset = 2.0;

  /// Border kontrol terfokus: tinta 1.5px (§4 — bukan hairline).
  static BorderSide border(Brightness brightness) => BorderSide(
    color: brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink,
    width: KlapperBorders.interactive,
  );

  static Color ringColor(Brightness brightness) => brightness == Brightness.dark
      ? KlapperPalette.nightBone.withValues(alpha: 0.15)
      : KlapperPalette.ink.withValues(alpha: 0.12);

  /// Garis cincin fokus — pemanggil memasangnya di
  /// `BoxDecoration(border: Border.fromBorderSide(KlapperFocus.ring(b)),
  /// borderRadius: KlapperFocus.radiusFor(radius))`.
  static BorderSide ring(Brightness brightness) =>
      BorderSide(color: ringColor(brightness), width: ringWidth);

  /// Radius cincin = radius kontrol + offset + tebal cincin.
  static BorderRadiusGeometry radiusFor(BorderRadiusGeometry radius) =>
      radius.add(BorderRadius.circular(ringOffset + ringWidth));
}

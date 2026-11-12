import 'package:flutter/widgets.dart';

import 'palette.dart';

/// Elevasi DESIGN.md §4.
///
/// Spec menuliskan bayangan sebagai nilai CSS (`0 16px 40px -16px rgba(11,30,51,.45)`).
/// `elevation` Flutter tidak bisa menyatakan spread negatif dan offset itu, jadi
/// satu-satunya bayangan aplikasi dinyatakan lewat `BoxShadow`, bukan angka
/// elevation. Ini temuan pilot A8 (`docs/pilot-audit.md`).
abstract final class KlapperElevation {
  /// Angka yang dipakai `ThemeData` untuk lapisan Material (0 = tidak ada).
  static const double flat = 0.0;
  static const double overlay = 8.0;

  /// Kartu inline, badge, input, tombol: tidak pernah berbayangan (§4).
  static const List<BoxShadow> inline = <BoxShadow>[];

  /// Satu-satunya bayangan yang diizinkan: sheet dan modal.
  static List<BoxShadow> overlayShadow(Brightness brightness) =>
      KlapperPalette.sheetShadow(brightness);
}

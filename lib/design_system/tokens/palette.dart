import 'package:flutter/material.dart';

/// Token warna DESIGN.md edisi III "Kertas".
/// Satu-satunya sumber nilai warna di aplikasi.
abstract final class KlapperPalette {
  // Mode terang — "Kertas" (§2.1)
  static const bone = Color(0xFFF7F4EC);
  static const panel = Color(0xFFFBF9F4);
  static const paper = Color(0xFFFDFCF8);
  static const ink = Color(0xFF0B1E33); // navy-900
  static const navy800 = Color(0xFF1E3A5F);
  static const navy700 = Color(0xFF334E68);
  static const navy600 = Color(0xFF486581);
  static const navy500 = Color(0xFF627D98);
  static const navy400 = Color(0xFF829AB1);

  // Mode malam — "Navy pekat" (§2.2)
  static const night = Color(0xFF0A1A2C);
  static const nightPanel = Color(0xFF0F2036);
  static const nightCard = Color(0xFF10233A);
  static const nightBone = Color(0xFFF2EFE6);
  static const mist200 = Color(0xFFBCCCDC);

  // Status — tiga hue (§2.3)
  static const emerald700 = Color(0xFF047857);
  static const emerald300 = Color(0xFF6EE7B7);
  static const amber700 = Color(0xFFB45309);
  static const amber300 = Color(0xFFFCD34D);
  static const rose700 = Color(0xFFBE123C);
  static const rose300 = Color(0xFFFDA4AF);

  static const onStatusFill = Colors.white;

  /// Garis rambut — dekoratif, bukan identifikasi (§2.1).
  static Color hairline(Brightness brightness) =>
      (brightness == Brightness.dark ? nightBone : ink).withValues(alpha: 0.16);

  /// Pemisah memakai hairline/60 (§4).
  static Color divider(Brightness brightness) =>
      hairline(brightness).withValues(alpha: 0.6);

  /// Bayangan satu-satunya: sheet & modal (§4).
  static List<BoxShadow> sheetShadow(Brightness brightness) => [
    BoxShadow(
      color: ink.withValues(alpha: 0.45),
      blurRadius: 40,
      spreadRadius: -16,
      offset: const Offset(0, 16),
    ),
  ];

  static Color scrim(Brightness brightness) => night.withValues(alpha: 0.60);

  /// Lapisan press/hover di atas hairline — untuk overlay kontrol (§4).
  static Color press(Brightness brightness) =>
      hairline(brightness).withValues(alpha: 0.35);

  /// Tingkat nonaktif (§9 "pressed = perubahan warna"): kontrol dibaca
  /// luma, bukan opacity 100%.
  static const double disabledOpacity = 0.5;

  /// Badge level `soft` (§5): isi hue@10, garis hue@45.
  static Color softFill(Color hue) => hue.withValues(alpha: 0.10);
  static Color softBorder(Color hue) => hue.withValues(alpha: 0.45);

  /// Badge level `struck` (§5): garis hue@55 — event yang diperbaiki.
  static Color struckBorder(Color hue) => hue.withValues(alpha: 0.55);

  /// Landasan meter (§6 "meter tinta") — non-teks, jadi boleh navy-100.
  /// Spesimen: `bg-navy-100` terang / `bg-white/10` malam.
  static const navy100 = Color(0xFFD9E2EC);

  static Color meterTrack(Brightness brightness) =>
      brightness == Brightness.dark
      ? nightBone.withValues(alpha: 0.10)
      : navy100;

  /// Wash saat hover/fokus pada baris daftar & item menu — perubahan warna,
  /// bukan angkat (§9).
  static Color rowWash(Brightness brightness, {bool focused = false}) =>
      (brightness == Brightness.dark ? nightBone : ink).withValues(
        alpha: focused ? 0.06 : 0.04,
      );

  /// Pita skeleton pada fase animasi t (0..1): denyut 35–70% ke arah hairline.
  static Color skeletonTint(Color base, Color highlight, double t) =>
      Color.lerp(base, highlight, 0.35 + 0.35 * t)!;

  /// Grab handle sheet (§7) — hairline yang dinaikkan agar terlihat di atas kartu.
  static Color grabHandle(Brightness brightness) =>
      (brightness == Brightness.dark ? mist200 : navy600).withValues(
        alpha: 0.4,
      );

  /// Cetak — dokumen A4 (§6 "tidak ikut mode malam"). Nilai-nilai ini adalah
  /// warna kertas dan tinta sebagaimana dokumen dicetak, bukan warna
  /// antarmuka: karena itu ia permanen (tidak punya padanan `Brightness`) dan
  /// hanya boleh dibaca `KlapperDocumentPage`.
  static const printPaper = Color(0xFFFDFCF9);
  static const printInk = Color(0xFF060F1C);
  static const printMeta = navy600;
  static const printStampText = navy700;

  /// Wash tinta pada baris tabel dokumen (spesimen `bg-[#060F1C]/[0.04]`).
  static Color printWash(double alpha) => printInk.withValues(alpha: alpha);

  /// Garis tabel dokumen: `border-[#060F1C]/15` body, `/70` kepala.
  static Color printRuleBody() => printInk.withValues(alpha: 0.15);
  static Color printRuleHead() => printInk.withValues(alpha: 0.70);

  /// Halaman (ring tepi), kaki tabel, dan lingkaran stempel — tiga tingkat
  /// wash tinta yang sama, dipakai agar `alpha` tidak jadi literal di
  /// komponen.
  static Color printPageEdge() => printInk.withValues(alpha: 0.12);
  static Color printRuleFoot() => printInk.withValues(alpha: 0.20);
  static Color printStampRing() => printInk.withValues(alpha: 0.50);

  /// Marka "DRAF" — amber@70 di sudut, amber penuh di pita. Spesimen
  /// memakainya rose; ux.md §7.7 ("satu-satunya amber di dokumen selain
  /// status menunggu") yang menang, dan rose tidak pernah dipakai untuk
  /// draf di antarmuka mana pun.
  static Color printDraftMark() => amber700.withValues(alpha: 0.7);
}

import 'package:flutter/material.dart';

import 'palette.dart';

/// Token tipografi DESIGN.md §3. Tiga keluarga: Inter, DM Sans, JetBrains Mono.
abstract final class KlapperTypography {
  static const inter = 'Inter';
  static const body = 'DMSans';
  static const mono = 'JetBrainsMono';

  static const floor = 12.0; // §1.8: tidak ada teks di bawah 12px.

  /// §3 memakai berat 650. `FontWeight` hanya menyediakan kelipatan 100,
  /// jadi 650 dinyatakan lewat sumbu variabel font; `w700` tinggal sebagai
  /// fallback untuk font non-variabel.
  static const _w650 = [FontVariation('wght', 650)];

  static TextTheme textTheme(Brightness brightness) {
    final primary = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final secondary = brightness == Brightness.dark
        ? KlapperPalette.mist200
        : KlapperPalette.navy700;
    final meta = brightness == Brightness.dark
        ? KlapperPalette.mist200
        : KlapperPalette.navy600;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: inter,
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.1,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontFamily: inter,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        fontVariations: _w650,
        letterSpacing: -0.4,
        height: 1.2,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: inter,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        fontVariations: _w650,
        letterSpacing: -0.25,
        height: 1.25,
        color: primary,
      ),
      // Metric §3: Inter 26 · 800 · tabular.
      displaySmall: TextStyle(
        fontFamily: inter,
        fontSize: 26,
        fontWeight: FontWeight.w800,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: body,
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: body,
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontFamily: body,
        fontSize: floor,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondary,
      ),
      // Section heading §3: DM Sans 14 · 650 — padanan semantik `h2`.
      // Komponen pemakai wajib menempelkan Semantics(header: true).
      titleSmall: TextStyle(
        fontFamily: body,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        fontVariations: _w650,
        height: 1.3,
        color: primary,
      ),
      // Metadata 13 · navy-600.
      labelMedium: TextStyle(
        fontFamily: body,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: meta,
      ),
      // Overline: spec 11.5 · 650 · +0.07em · kapital — dinaikkan ke floor 12
      // karena §1.8 melarang 11.5 (temuan pilot, lihat docs/pilot-audit.md).
      // Kapital dilakukan di tempat pemakaian: TextStyle tidak punya textCase.
      labelSmall: TextStyle(
        fontFamily: body,
        fontSize: floor,
        fontWeight: FontWeight.w700,
        fontVariations: _w650,
        letterSpacing: 0.84, // +0.07em pada 12px
        color: secondary,
      ),
      // ID / kode: JetBrains Mono 13 · tabular.
      labelLarge: TextStyle(
        fontFamily: mono,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: primary,
      ),
    );
  }

  /// Label badge status (§5). §3 tidak menyebut ukuran; spesimen memakai
  /// DM Sans 12.5 · 600 (`text-[12.5px] font-semibold`) — di atas floor §1.8.
  static const badgeLabel = TextStyle(
    fontFamily: body,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  /// Glyph badge (§5/§9.1). §5 tidak menyebut ukuran; angka di bawah = floor
  /// §1.8, karena glyph tidak boleh lebih kecil dari teks lain di layar yang
  /// sama. Pilot sempat memakainya pada 10px — itu melanggar §1.8.
  static const badgeGlyph = TextStyle(
    fontFamily: inter,
    fontSize: floor,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// Label tab (§7): aktif 650, tidak aktif 400. Ukuran ikut spesimen
  /// (`text-[13.5px] font-semibold`) — §3 tidak menyebut baris khusus tab.
  static const tabLabelActive = TextStyle(
    fontFamily: body,
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const tabLabelRest = TextStyle(
    fontFamily: body,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    height: 1.25,
  );

  /// Label kontrol (§6): chip filter, item menu, trigger select.
  static const controlLabel = TextStyle(
    fontFamily: body,
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  /// Baris meta di bawah judul app bar (§7; spesimen `text-[12px]`).
  static const appBarSubtitle = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  /// Label bottom nav (§7). Spesimen 11px — dilanggar ke floor §1.8 (12px);
  /// dokumen menentukan penampilan, floor §1.8 tidak punya pengecualian
  /// selain mock cetak 10px.
  static const navLabelActive = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static const navLabelRest = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  /// Inisial avatar (§6 "inisial di plate"): Inter 13 · 700.
  static const avatarInitial = TextStyle(
    fontFamily: inter,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  /// Angka paginasi (§6 "angka tabular; aktif fill tinta").
  static const paginationNumber = TextStyle(
    fontFamily: inter,
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.1,
  );

  /// Isi tabel (§6 "teks 13/400, angka tabular").
  static const tableCell = TextStyle(
    fontFamily: body,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static const tableCellNumeric = TextStyle(
    fontFamily: mono,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );

  /// Header tabel: overline kapital (§6 "header terpaku, tanpa garis vertikal").
  static const tableHeader = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.96, // +0.08em pada 12px
    height: 1.2,
  );

  /// Label field (§6). §3 tidak menyebut peran khusus; specimen
  /// `text-[13px] font-semibold` — dipakai, warna navy-600 lewat `meta`.
  static const fieldLabel = TextStyle(
    fontFamily: body,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Pesan galat / teks bantu di bawah field (§6 "pesan inline di bawah
  /// field"). Specimen `text-[12.5px] font-semibold`.
  static const fieldMessage = TextStyle(
    fontFamily: body,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const fieldHelper = TextStyle(
    fontFamily: body,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  /// Isi field yang diketik (§6 input/textarea/search). §3 menempatkan teks
  /// badan pada DM Sans 14.5 — angka dokumen menang atas specimen 15px.
  static const fieldValue = TextStyle(
    fontFamily: body,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Isi field angka/kode: peran §3 "ID / kode — JetBrains Mono 13 · tabular",
  /// dinaikkan ke ukuran isi field agar nilai yang diketik tidak lebih kecil
  /// dari teks di sekitarnya.
  static const fieldValueMono = TextStyle(
    fontFamily: mono,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.4,
  );

  /// Angka pada grid kalender date picker (§6 "grid mono").
  static const calendarDay = TextStyle(
    fontFamily: mono,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.2,
  );

  static const calendarWeekday = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// Label metrik (§6 "metric"): specimen `text-[12.5px] font-semibold`.
  static const metricLabel = TextStyle(
    fontFamily: body,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Catatan kecil di sebelah label metrik — 10.5px pada specimen, dinaikkan
  /// ke floor 12 (§1.8: satu-satunya pengecualian 10px adalah dokumen cetak).
  static const metricNote = TextStyle(
    fontFamily: body,
    fontSize: floor,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  /// Nilai metrik = `displaySmall` (Inter 26 · 800 · tabular, §3) dengan
  /// tracking −0.02em seperti specimen. Jangan mengarang ukuran lain.
  static const metricValueTracking = -0.52; // −0.02em pada 26px

  /* ── Dokumen A4 (§6, §7.7) ────────────────────────────────────────────
     Satu-satunya tempat teks 10px. Spesimen memakai 9,5 / 9 / 8,5 / 7,5px
     untuk marka sudut, caption, dan NIP; semuanya di sini dinaikkan ke
     `docMicro` 10px, karena §6 hanya mengizinkan satu pengecualian floor.
     Semua gaya di bawah membawa warna cetak eksplisit — dokumen tidak ikut
     mode malam, jadi warnanya bukan dari `TextTheme`. */

  static const docMicro = 10.0;

  static const docSchool = TextStyle(
    fontFamily: body,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.98, // +0.18em
    height: 1.3,
  );

  static const docOrg = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static const docWordmark = TextStyle(
    fontFamily: inter,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: 10.92, // +0.42em
    height: 1.2,
  );

  static const docNumber = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );

  static const docDraftBanner = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4, // +0.14em
    height: 1.3,
  );

  static const docCornerMark = TextStyle(
    fontFamily: mono,
    fontSize: docMicro,
    fontWeight: FontWeight.w700,
    letterSpacing: 3.0, // +0.3em
    height: 1.2,
  );

  static const docSectionTitle = TextStyle(
    fontFamily: inter,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const docCaption = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static const docTableHeader = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8, // +0.08em
    height: 1.3,
  );

  static const docTableCell = TextStyle(
    fontFamily: body,
    fontSize: 10.5,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );

  static const docTableCellMono = TextStyle(
    fontFamily: mono,
    fontSize: 10.5,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );

  static const docTableCellStatus = TextStyle(
    fontFamily: body,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const docStamp = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2, // +0.12em
    height: 1.2,
  );

  static const docSignatureName = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Footer halaman: `Cetak …` / `Hal 1 / 3 · micro 10px` — angka tabular.
  static const docFooter = TextStyle(
    fontFamily: body,
    fontSize: docMicro,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );
}

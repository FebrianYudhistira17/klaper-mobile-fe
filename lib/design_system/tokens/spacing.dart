/// Spasi, ukuran baris/kontrol, dan target sentuh — DESIGN.md §4, §7, §11.
abstract final class KlapperSpacing {
  /// Skala basis 4px, 4–48.
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  /// Celah mikro 2px — setengah grid, hanya untuk label↔nilai pada baris padat
  /// (§4 tidak menyebutnya; keputusan pilot, lihat docs/pilot-audit.md).
  static const double micro = 2.0;

  /// Target sentuh 48dp, chip 40, baris daftar 48 (§4).
  static const double touchTarget = 48.0;
  static const double chipHeight = 40.0;
  static const double listRowHeight = 48.0;

  /// Jarak minimum antar target sentuh 8dp — syarat agar pengecualian chip 40dp
  /// dan baris 48dp sah di SC 2.5.8 (§4, Edisi III.1). Dipakai di Wrap chip dan
  /// daftar: dua target yang berdekatan tidak pernah lebih rapat dari ini.
  static const double targetGap = 8.0;

  /// Bottom nav: 64dp per item, 5 tujuan, indikator bar 2×18 (§7).
  static const double navBarHeight = 64.0;
  static const double navIndicatorWidth = 18.0;
  static const double navIndicatorHeight = 2.0;

  /// Input/select/search: tinggi 48dp (§4 target sentuh; specimen `h-12`).
  static const double inputHeight = 48.0;

  /// Label form → field 6dp, field → pesan galat 6dp (spesimen `mb-1.5` /
  /// `mt-1.5`; §4 tidak menyebut angka mikro ini).
  static const double fieldLabelGap = 6.0;

  /// Padding horizontal isi field (spesimen `px-3.5`).
  static const double fieldPaddingHorizontal = 14.0;

  /// Kulit segmented control: celah 3dp antara shell dan isian (spesimen
  /// `p-[3px]`).
  static const double segmentedShellPadding = 3.0;

  /// Border kotak checkbox/radio 2dp (spesimen `border-2`).
  static const double boxBorder = 2.0;

  /// Jarak kotak centang/radio ↔ label (spesimen `gap-3`).
  static const double controlLabelGap = 12.0;

  /// Avatar inisial di plate (§6).
  static const double avatarSize = 40.0;

  /// Meter pada metric: track 6dp, isi penuh (§6 "meter tinta").
  static const double meterTrackHeight = 6.0;

  /// Kartu paginasi 48×48 dengan celah 8 (§6 "angka tabular; aktif fill
  /// tinta"). Spesimen memakai 40dp dengan gap 6 — §4 menaikkan target ke
  /// 48dp dan SC 2.5.8 meminta celah ≥8 bila kontrol berdekatan, jadi angka
  /// dokumen yang dipakai.
  static const double paginationItemSize = 48.0;
  static const double paginationGap = 8.0;

  /// Kotak checkbox/radio 22dp; glyph centang 14, titik radio 10.
  static const double checkBoxSize = 22.0;
  static const double checkGlyphSize = 14.0;
  static const double radioDotSize = 10.0;

  /// Tebal glyph centang. Spesimen memakai `strokeWidth={3}` (skala lucide
  /// 1–4); padanan bobot font Material untuk setebal itu = 700.
  static const double checkGlyphWeight = 700.0;

  /// Switch 32×18 dengan thumb 16 (spesimen `w-8 h-1.15rem`).
  static const double switchWidth = 32.0;
  static const double switchHeight = 18.4;
  static const double switchThumb = 16.0;

  /// Slider: track 6dp, thumb 16dp — sama dengan meter (§6).
  static const double sliderTrackHeight = 6.0;
  static const double sliderThumb = 16.0;

  /// Piringan ikon pada empty/error state (48 plate, ikon 20).
  static const double iconPlateSize = 48.0;

  /// Isian item menu (§6 "menu bawah").
  static const double menuItemHeight = 48.0;

  /// App bar 64dp, tabs 48dp (§7).
  static const double appBarHeight = 64.0;
  static const double tabBarHeight = 48.0;

  /// Jarak tombol leading ↔ judul app bar (spesimen `gap-3`).
  static const double appBarTitleGap = 12.0;

  /// Ikon inline di dalam kontrol (spinner tombol, glyphLeading).
  static const double iconInline = 16.0;
  static const double iconRow = 20.0;
  static const double iconControl = 18.0;

  /// Spinner dalam tombol primary/secondary (§6).
  static const double spinnerStroke = 2.0;

  /// Jarak glyph↔label pada badge (§5 tidak menyebut angka; spesimen `gap-1.5`).
  static const double badgeGap = 6.0;

  /// Isian badge: horizontal 10, vertikal 4 (spesimen `px-2.5 py-1`).
  static const double badgePaddingHorizontal = 10.0;
  static const double badgePaddingVertical = 4.0;

  /// Grab handle sheet: 32×4 (§7).
  static const double grabWidth = 32.0;
  static const double grabHeight = 4.0;

  /// Padding layar ponsel < 600dp (§11).
  static const double screenPadding = s16;

  /// Sheet: maks 86% viewport (§7).
  static const double sheetMaxHeightFactor = 0.86;

  /// Geometri pita skeleton (§6 "meniru geometri baris asli").
  static const double skeletonLineHeight = 12.0;

  /// Baris metadata kedua: 10dp (spesimen `h-2.5`) — dekoratif, bukan teks.
  static const double skeletonLineHeightSecondary = 10.0;
  static const double skeletonTailWidth = 120.0;

  /// Piringan skeleton untuk blok header detail (§6).
  static const double skeletonHeaderHeight = 96.0;

  /* ── Tabel & daftar (§6, ux.md §10, §11) ──────────────────────────── */

  /// Sel tabel: tinggi baris 48 (§10) dengan padding vertikal 10.
  static const double tableCellVertical = 10.0;

  /// Padding horizontal sel — 16 di ponsel, 20 di ≥600dp (spesimen
  /// `px-4 sm:px-5`).
  static const double tableCellHorizontalPhone = 16.0;
  static const double tableCellHorizontalWide = 20.0;

  /// Lebar isi tabel minimum (spesimen `min-w-[560px]`). Di bawah ini tabel
  /// boleh bergulir horizontal — hanya pada ≥600dp; <600dp wajib jadi daftar
  /// (§11), jadi angka ini tidak pernah memicu scroll di ponsel.
  static const double tableMinWidth = 560.0;

  /// Baris daftar: padding vertikal 12 + celah glyph/isi 12 (spesimen
  /// `py-3 gap-3`).
  static const double listRowVertical = 12.0;
  static const double listRowGap = 12.0;

  /// Penanda baris terpilih: bar tinta 2dp di tepi kiri (§8 catatan spesimen).
  static const double selectionBarWidth = 2.0;

  /// Lebar kolom metrik dalam daftar (kanan, angka + label kecil).
  static const double metricValueGap = 10.0;

  /* ── Dokumen A4 (§6, §7.7) ────────────────────────────────────────── */

  /// Bingkai halaman: `px-7 pt-8 pb-6` pada spesimen.
  static const double docPageHorizontal = 28.0;
  static const double docPageTop = 32.0;
  static const double docPageBottom = 24.0;

  /// Lebar kanvas cetak = A4 210mm pada 72dpi.
  static const double docCanvasWidth = 595.0;

  /// Proporsi halaman A4 (210 × 297) — tinggi minimum bila isi belum penuh.
  static const double docRatioHeight = 297.0 / 210.0;

  /// Masthead bergaris ganda: padding vertikal 10, celah baris ganda 2.
  static const double docMastheadVertical = 10.0;
  static const double docDoubleRuleGap = 2.0;

  /// Marka sudut DRAF: inset 12 dari tepi halaman.
  static const double docCornerInset = 12.0;

  /// Isi pita "DRAF" di kepala masthead (spesimen `px-1.5 py-0.5`).
  static const double docChipHorizontal = 6.0;
  static const double docChipVertical = 2.0;

  /// Sel tabel dokumen: `py-1.5` dan indent tepi 8.
  static const double docCellVertical = 6.0;
  static const double docCellEdge = 8.0;

  /// Bulatan tempat stempel sekolah (spesimen `h-16 w-16`).
  static const double docStampDiameter = 64.0;

  /// Ruang tanda tangan: `mt-8`.
  static const double docSignatureGap = 32.0;

  /// Jarak blok (§7.7): banner draf → tabel, tabel → kaki.
  static const double docBlockGap = 16.0;
  static const double docSectionGap = 12.0;
}

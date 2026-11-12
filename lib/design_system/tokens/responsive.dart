import 'package:flutter/widgets.dart';

/// Breakpoint DESIGN.md §11 (Edisi III.1 — mobile-only).
///
/// Produk dibangun khusus ponsel. `beyondSupported` bukan tata letak desktop:
/// ia hanya meneruskan layout 600–839dp dengan kolom konten terpusat.
enum KlapperBreakpoint { phone, tablet, beyondSupported }

abstract final class KlapperResponsive {
  /// Batas atas ponsel: < 600dp — bottom nav, sheet, tabel menjadi daftar.
  static const double phoneMax = 600.0;

  /// Batas atas rentang yang masih didukung penuh: 600–839dp.
  static const double tabletMax = 840.0;

  /// ≥ 840dp: kolom konten maks 560dp terpusat, bukan tata letak desktop (§11).
  static const double contentMaxWidth = 560.0;

  /// Sheet maks 560dp di atas 600dp (§11).
  static const double sheetMaxWidth = 560.0;

  /// Dialog tengah ≤ 420dp, hanya pada 600–839dp (§6, §11).
  static const double dialogMaxWidth = 420.0;

  static KlapperBreakpoint breakpointOf(double width) {
    if (width < phoneMax) return KlapperBreakpoint.phone;
    if (width < tabletMax) return KlapperBreakpoint.tablet;
    return KlapperBreakpoint.beyondSupported;
  }

  static KlapperBreakpoint of(BuildContext context) =>
      breakpointOf(MediaQuery.sizeOf(context).width);

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isPhone(BuildContext context) =>
      of(context) == KlapperBreakpoint.phone;

  /// Layout 600–839dp — juga yang dipakai di atas 839dp, hanya dibatasi 560dp.
  static bool usesTabletLayout(BuildContext context) => !isPhone(context);

  /// Jumlah kolom grid (§11). ≥ 840dp tidak menambah kolom.
  static int columnsFor(BuildContext context) => isPhone(context) ? 1 : 2;

  /// Batas lebar konten: penuh di bawah 840dp, 560dp terpusat di atasnya.
  static double contentMaxWidthFor(BuildContext context) =>
      breakpointOf(widthOf(context)) == KlapperBreakpoint.beyondSupported
      ? contentMaxWidth
      : double.infinity;

  /// Lebar sheet: penuh di ponsel, maks 560dp di atasnya (§11).
  static double sheetMaxWidthFor(BuildContext context) =>
      isPhone(context) ? double.infinity : sheetMaxWidth;

  /// Permukaan konfirmasi: sheet di ponsel, dialog tengah di 600dp ke atas (§6).
  static bool useDialogInsteadOfSheet(BuildContext context) =>
      !isPhone(context);

  /// Di bawah 600dp tabel wajib menjadi daftar, tanpa scroll horizontal (§11).
  static bool useListInsteadOfTable(BuildContext context) => isPhone(context);
}

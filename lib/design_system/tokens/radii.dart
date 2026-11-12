import 'package:flutter/widgets.dart';

/// Radius DESIGN.md §4: 6 · 8 · 10 · 12.
///
/// `full` hanya dipakai untuk dot/meter; kartu, kontrol, dan overlay tidak
/// pernah memakai pill penuh.
abstract final class KlapperRadii {
  static const double dense = 6.0; // segmented control
  static const double control = 8.0; // tombol, input, chip
  static const double card = 10.0; // kartu inline
  static const double overlay = 12.0; // sheet, modal, dialog

  static const borderRadiusDense = BorderRadius.all(Radius.circular(dense));
  static const borderRadiusControl = BorderRadius.all(Radius.circular(control));
  static const borderRadiusCard = BorderRadius.all(Radius.circular(card));
  static const borderRadiusOverlay = BorderRadius.all(Radius.circular(overlay));

  /// Atas saja — untuk sheet dan modal yang menempel di tepi bawah.
  static const borderRadiusOverlayTop = BorderRadius.vertical(
    top: Radius.circular(overlay),
  );

  /// `pill` hanya untuk dot, meter, dan grab handle (§4).
  static const pill = BorderRadius.all(Radius.circular(999));

  /// Radius halaman cetak 2px (spesimen `rounded-sm`). Bukan radius
  /// antarmuka — §4 hanya mengatur 6/8/10/12 untuk kontrol, kartu, dan
  /// overlay; dokumen A4 memakai radius kertas sendiri.
  static const double print = 2.0;
  static const borderRadiusPrint = BorderRadius.all(Radius.circular(print));
}

/// Lebar garis DESIGN.md §4: interaktif 1.5px tinta, kartu 1px hairline.
abstract final class KlapperBorders {
  static const double interactive = 1.5;
  static const double card = 1.0;
  static const double message = 1.5; // pesan status (rose)

  static const double dividerThickness = 1.0;

  /// Underline tab aktif — tinta 2px (§7).
  static const double tabIndicator = 2.0;

  /// Garis masthead & lingkaran stempel dokumen: `border-y-2` pada spesimen.
  /// Bukan lebar antarmuka (§4 hanya mengatur 1/1.5 untuk kontrol & kartu).
  static const double print = 2.0;
}

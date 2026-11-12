import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

/// Tabs — DESIGN.md §7: tinggi 48dp dengan underline tinta 2px, dan satu
/// hairline sebagai batas baris (§6 "garis rambut = dekorasi").
///
/// Dipakai sebagai `AppBar.bottom`; tinggi [preferredSize] sudah termasuk
/// hairline agar app bar tidak perlu menghitungnya ulang.
///
/// §11: pada teks 200% label boleh naik dua baris, tidak pernah dipangkas —
/// karena itu `Tab` di sini membawa `Text` sendiri, bukan `Tab(text:)` yang
/// satu baris dengan ellipsis.
class KlapperTabs extends StatelessWidget implements PreferredSizeWidget {
  const KlapperTabs({
    super.key,
    required this.controller,
    required this.labels,
    this.isScrollable = false,
    this.accessibleName,
  });

  final TabController? controller;
  final List<String> labels;

  /// `true` hanya bila jumlah label tidak muat pada lebar layar.
  final bool isScrollable;

  /// Nama kumpulan tab, mis. `Konten klapper` — dipasang di sekitar TabBar
  /// saja (wilayah ber-label menyerap anak non-scrollable, lihat
  /// `klapper_table.dart`).
  final String? accessibleName;

  @override
  Size get preferredSize => const Size.fromHeight(
    KlapperSpacing.tabBarHeight + KlapperBorders.dividerThickness,
  );

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    Widget bar = TabBar(
      controller: controller,
      isScrollable: isScrollable,
      // ThemeData.tabBarTheme tidak menyediakan tebal indikator.
      indicatorWeight: KlapperBorders.tabIndicator,
      dividerColor: Colors.transparent,
      tabs: [
        for (final label in labels)
          Tab(
            height: KlapperSpacing.tabBarHeight,
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );

    if (accessibleName != null) {
      bar = Semantics(container: true, label: accessibleName!, child: bar);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        Divider(
          height: KlapperBorders.dividerThickness,
          thickness: KlapperBorders.dividerThickness,
          color: KlapperPalette.hairline(brightness),
        ),
      ],
    );
  }
}

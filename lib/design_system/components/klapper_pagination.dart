import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

/// Paginasi — DESIGN.md §6 "angka tabular; aktif fill tinta"; ux.md §10
/// "sort & paginasi server-side".
///
/// Komponen ini murni presentasi: ia tidak pernah memotong data. Pemanggil
/// yang menyimpan `page` dan fetch halaman berikutnya (server-side), lalu
/// memanggil ulang dengan `page` baru.
class KlapperPagination extends StatelessWidget {
  const KlapperPagination({
    super.key,
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
    this.semanticLabel = 'Navigasi halaman',
  });

  /// Halaman aktif, 1-based.
  final int page;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  /// Nama wilayah navigasi — di layar daftar siswa menjadi
  /// `Navigasi halaman daftar siswa` (spesimen memakai `aria-label` begitu).
  final String semanticLabel;

  /// Deretan tombol: angka halaman, dengan `null` sebagai tanda jeda ("…")
  /// ketika rentangnya dipotong. Fungsi murni — diuji langsung.
  static List<int?> halamanTampil(int page, int totalPages) {
    if (totalPages <= 1) return [1];
    if (totalPages <= 7) {
      return List<int?>.generate(totalPages, (i) => i + 1);
    }
    final tampil = <int>{
      1,
      totalPages,
      page - 1,
      page,
      page + 1,
    }.where((p) => p >= 1 && p <= totalPages).toSet().toList()..sort();
    final hasil = <int?>[];
    for (var i = 0; i < tampil.length; i++) {
      if (i > 0 && tampil[i] - tampil[i - 1] > 1) hasil.add(null);
      hasil.add(tampil[i]);
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final entries = halamanTampil(page, totalPages);

    return Semantics(
      container: true,
      label: semanticLabel,
      // Rentang penuh bisa 9 butir (2 tepi + 5 angka + 2 jeda). Dengan butir
      // 48dp dan celah 8dp (§6, §5) lebarnya 488dp — lebih lebar dari konten
      // di ponsel 390dp. §11 melarang pemotongan, dan butir tidak boleh
      // dikecilkan di bawah target sentuh, jadi sisanya digulir mendatar.
      // Isinya tidak bounce: yang di luar layar tetap satu tarikan jauh.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Edge(
              icon: Icons.chevron_left,
              tooltip: 'Halaman sebelumnya',
              onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
            ),
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KlapperSpacing.paginationGap / 2,
                ),
                child: entry == null
                    ? const _Gap()
                    : _PageButton(
                        page: entry,
                        current: entry == page,
                        totalPages: totalPages,
                        onPressed: () => onPageChanged(entry),
                      ),
              ),
            _Edge(
              icon: Icons.chevron_right,
              tooltip: 'Halaman berikutnya',
              onPressed: page < totalPages
                  ? () => onPageChanged(page + 1)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Jeda rentang — visual saja; "…" tidak menambah informasi yang dibaca.
class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        width: KlapperSpacing.paginationItemSize,
        child: Text(
          '…',
          textAlign: TextAlign.center,
          style: KlapperTypography.paginationNumber.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.page,
    required this.current,
    required this.totalPages,
    required this.onPressed,
  });

  final int page;
  final bool current;
  final int totalPages;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final ink = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final onInk = brightness == Brightness.dark
        ? KlapperPalette.night
        : KlapperPalette.paper;

    return KlapperFocusBuilder(
      builder: (context, node, {focused = false}) => KlapperFocusRing(
        focused: focused,
        child: Semantics(
          button: true,
          selected: current,
          label: 'Halaman $page dari $totalPages',
          child: Material(
            color: current ? ink : KlapperPalette.panel,
            shape: RoundedRectangleBorder(
              borderRadius: KlapperRadii.borderRadiusControl,
              side: BorderSide(
                color: current ? ink : KlapperPalette.hairline(brightness),
                width: current
                    ? KlapperBorders.interactive
                    : KlapperBorders.card,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: node,
              onTap: onPressed,
              // Angka halaman sudah dibawa label di atas; teks visual
              // dikecualikan agar tidak diucapkan dua kali.
              child: ExcludeSemantics(
                child: SizedBox(
                  width: KlapperSpacing.paginationItemSize,
                  height: KlapperSpacing.paginationItemSize,
                  child: Center(
                    child: Text(
                      '$page',
                      style: KlapperTypography.paginationNumber.copyWith(
                        color: current ? onInk : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol mundur/maju — ikon saja, jadi tooltip dan label semantik wajib
/// identik (§5). `IconButton` sudah menyatukan keduanya.
class _Edge extends StatelessWidget {
  const _Edge({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = scheme.brightness;

    return KlapperFocusBuilder(
      builder: (context, node, {focused = false}) => KlapperFocusRing(
        focused: focused,
        child: Material(
          color: KlapperPalette.panel,
          shape: RoundedRectangleBorder(
            borderRadius: KlapperRadii.borderRadiusControl,
            side: BorderSide(
              color: KlapperPalette.hairline(brightness),
              width: KlapperBorders.card,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            focusNode: node,
            onPressed: onPressed,
            iconSize: KlapperSpacing.iconInline,
            icon: Icon(icon),
            color: scheme.onSurface,
            disabledColor: scheme.onSurfaceVariant,
            tooltip: tooltip,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: KlapperSpacing.paginationItemSize,
              minHeight: KlapperSpacing.paginationItemSize,
            ),
          ),
        ),
      ),
    );
  }
}

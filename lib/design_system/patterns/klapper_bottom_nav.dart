import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Satu tujuan pada [KlapperBottomNav].
@immutable
class KlapperNavDestination {
  const KlapperNavDestination({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Lima tujuan navigasi global — ux.md §12 menyebut namanya berurutan dan
/// §15 melarang sinonim, jadi daftarnya hidup di satu tempat, bukan di layar.
///
/// Nama menang atas spesimen; ikonnya pilihan sendiri, karena spesimen
/// memperlihatkan lima item dengan NAMA yang berbeda (Klapper · Siswa ·
/// Arsip · Pesan · Setelan) tanpa mengikat ikon ke dokumen.
abstract final class KlapperNavGoals {
  static const beranda = KlapperNavDestination(
    label: 'Beranda',
    icon: Icons.home_outlined,
  );
  static const cari = KlapperNavDestination(label: 'Cari', icon: Icons.search);
  static const persetujuan = KlapperNavDestination(
    label: 'Persetujuan',
    icon: Icons.fact_check_outlined,
  );
  static const klapper = KlapperNavDestination(
    label: 'Klapper',
    icon: Icons.menu_book_outlined,
  );
  static const akun = KlapperNavDestination(
    label: 'Akun',
    icon: Icons.person_outline,
  );

  static const semua = [beranda, cari, persetujuan, klapper, akun];
}

/// Bottom nav — DESIGN.md §7: 64dp per item, 5 tujuan sampai 599dp, penanda
/// aktif = ikon + label tinta dan bar tinta 2×18dp di tepi atas (tanpa warna,
/// tanpa glow). 600–839dp boleh navigation rail; tidak ada side rail desktop.
class KlapperBottomNav extends StatelessWidget implements PreferredSizeWidget {
  const KlapperBottomNav({
    super.key,
    required this.destinations,
    required this.index,
    required this.onSelect,
  });

  final List<KlapperNavDestination> destinations;

  /// Indeks tujuan aktif.
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Size get preferredSize => const Size.fromHeight(KlapperSpacing.navBarHeight);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Material(
      color: KlapperPalette.panel,
      child: SafeArea(
        top: false,
        child: Semantics(
          container: true,
          label: 'Navigasi bawah',
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: KlapperPalette.hairline(brightness),
                  width: KlapperBorders.card,
                ),
              ),
            ),
            child: Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavButton(
                      destination: destinations[i],
                      selected: i == index,
                      onPressed: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.destination,
    required this.selected,
    required this.onPressed,
  });

  final KlapperNavDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final tinta = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final meta = brightness == Brightness.dark
        ? KlapperPalette.mist200
        : KlapperPalette.navy700;
    final warna = selected ? tinta : meta;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KlapperSpacing.navBarHeight,
          ),
          child: Stack(
            children: [
              // `Align(heightFactor: 1)` bukan `Center`: Center mengambil
              // seluruh tinggi yang diberikan, dan Scaffold melonggarkan
              // `bottomNavigationBar` sampai setinggi layar — barisnya jadi
              // 600dp, bukan 64dp.
              Align(
                alignment: Alignment.center,
                heightFactor: 1.0,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        destination.icon,
                        size: KlapperSpacing.iconRow,
                        color: warna,
                      ),
                      const SizedBox(height: KlapperSpacing.s4),
                      Text(
                        destination.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (selected
                                    ? KlapperTypography.navLabelActive
                                    : KlapperTypography.navLabelRest)
                                .copyWith(color: warna),
                      ),
                    ],
                  ),
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ColoredBox(
                      color: tinta,
                      child: const SizedBox(
                        width: KlapperSpacing.navIndicatorWidth,
                        height: KlapperSpacing.navIndicatorHeight,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

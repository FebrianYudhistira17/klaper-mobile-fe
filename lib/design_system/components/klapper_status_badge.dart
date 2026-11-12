import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Enam level badge DESIGN.md §5.
enum BadgeLevel { solid, outline, inverse, struck, quiet, soft }

/// KlapperStatusBadge — triple (fill + border + glyph) + label Indonesia.
/// Maksimal satu badge per baris; glyph dibacakan lewat label semantik.
class KlapperStatusBadge extends StatelessWidget {
  const KlapperStatusBadge({
    super.key,
    required this.label,
    required this.glyph,
    this.level = BadgeLevel.quiet,
    this.hue,
    this.semanticLabel,
  });

  final String label;

  /// Karakter glyph: ● ○ ✓ ⊘ → ⏸ ✝ ! ◷
  final String glyph;
  final BadgeLevel level;

  /// null = tinta. Isi untuk badge amber/rose/emerald.
  final Color? hue;

  /// Label untuk screen reader. §5 mewajibkan pola
  /// `[label Indonesia] — [konteks]`; pemanggil dari `SiswaStatus` mengirim
  /// `spokenLabel` yang sudah berbentuk begitu. Default = label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = hue ?? scheme.primary;
    final isNight = scheme.brightness == Brightness.dark;
    // Tinta badge = kontras-tinggi sesuai mode (mode malam: bone).
    final inkBadge = isNight ? KlapperPalette.nightBone : KlapperPalette.ink;
    final onBadge = isNight ? KlapperPalette.night : KlapperPalette.paper;
    final effectiveHue = (hue == null) ? inkBadge : base;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? inkBadge;

    late final Color bg;
    late final Color fg;
    late final Border border;
    switch (level) {
      case BadgeLevel.solid:
        bg = effectiveHue;
        fg = onBadge;
        border = Border.all(
          color: effectiveHue,
          width: KlapperBorders.interactive,
        );
      case BadgeLevel.outline:
        bg = Colors.transparent;
        fg = effectiveHue;
        border = Border.all(
          color: effectiveHue,
          width: KlapperBorders.interactive,
        );
      case BadgeLevel.inverse:
        bg = inkBadge;
        fg = onBadge;
        border = Border.all(color: inkBadge, width: KlapperBorders.interactive);
      case BadgeLevel.struck:
        bg = Colors.transparent;
        fg = effectiveHue;
        border = Border.all(
          color: KlapperPalette.struckBorder(effectiveHue),
          width: KlapperBorders.card,
        );
      case BadgeLevel.quiet:
        bg = Colors.transparent;
        fg = textColor;
        border = Border.all(
          color: textColor,
          width: KlapperBorders.interactive,
        );
      case BadgeLevel.soft:
        bg = KlapperPalette.softFill(effectiveHue);
        fg = effectiveHue;
        border = Border.all(color: KlapperPalette.softBorder(effectiveHue));
    }

    final struck = level == BadgeLevel.struck
        ? TextDecoration.lineThrough
        : null;

    return Semantics(
      label: semanticLabel ?? label,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: border,
          // §4: radius 8 untuk chip/badge — 6 hanya untuk segmented & dense.
          borderRadius: KlapperRadii.borderRadiusControl,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.badgePaddingHorizontal,
          vertical: KlapperSpacing.badgePaddingVertical,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              // Glyph HANYA dekoratif — makna dibawa label + Semantics,
              // agar screen reader tidak membacakan "●" dan "Aktif" dua kali.
              child: Text(
                glyph,
                style: KlapperTypography.badgeGlyph.copyWith(
                  color: fg,
                  decoration: struck,
                ),
              ),
            ),
            const SizedBox(width: KlapperSpacing.badgeGap),
            Flexible(
              // Badge hidup di sel tabel yang sempit dan di baris daftar —
              // labelnya boleh dipotong, bentuk badge tidak boleh meluap.
              // Makna utuh tetap dibawa label semantik di atas.
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KlapperTypography.badgeLabel.copyWith(
                  color: fg,
                  decoration: struck,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Metric — DESIGN.md §6 "Inter 800 tabular; meter tinta".
///
/// Hierarki lewat tipografi, bukan warna: nilainya `displaySmall` (Inter 26 ·
/// 800 · tabular, §3), bukan teks gradien (§12). Meter hanya mengulang
/// perbandingan yang sudah ada di angka, jadi ia dekoratif; yang dibaca satu
/// kalimat gabungan (`Total siswa terdata: 1.248 — fixture demo`).
class KlapperMetric extends StatelessWidget {
  const KlapperMetric({
    super.key,
    required this.label,
    required this.value,
    this.note,
    this.fraction,
    this.onTap,
  });

  final String label;

  /// Angka tercetak apa adanya — pemanggil yang memutuskan pemisah ribuan
  /// Indonesia ("1.248"), komponen tidak menebak format.
  final String value;
  final String? note;

  /// 0..1 untuk meter tinta. null = tanpa meter.
  final double? fraction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final ink = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final card = theme.cardTheme.color ?? KlapperPalette.paper;
    final spoken = note == null ? '$label: $value' : '$label: $value — $note';

    return Material(
      color: card,
      shape: RoundedRectangleBorder(
        borderRadius: KlapperRadii.borderRadiusCard,
        side: BorderSide(
          color: KlapperPalette.hairline(brightness),
          width: KlapperBorders.card,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          container: true,
          button: onTap != null,
          label: spoken,
          // Isi metrik tidak menambah apa pun di luar kalimat di atas.
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(KlapperSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    // Spesimen: `justify-between` — label di kiri, catatan di
                    // ujung kanan. `Expanded` + `Flexible` memberi efek yang
                    // sama sekaligus menjamin tidak ada yang meluap: catatan
                    // panjang naik baris, bukan terpotong.
                    Expanded(
                      child: Text(
                        label,
                        style: KlapperTypography.metricLabel.copyWith(
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(width: KlapperSpacing.metricValueGap),
                      Flexible(
                        child: Text(
                          note!,
                          textAlign: TextAlign.end,
                          style: KlapperTypography.metricNote.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: KlapperSpacing.micro),
                Text(
                  value,
                  style: theme.textTheme.displaySmall?.copyWith(
                    letterSpacing: KlapperTypography.metricValueTracking,
                  ),
                ),
                if (fraction != null) ...[
                  const SizedBox(height: KlapperSpacing.s12),
                  _Meter(
                    fraction: fraction!.clamp(0.0, 1.0),
                    ink: ink,
                    track: KlapperPalette.meterTrack(brightness),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Meter tinta: track 6dp, isi tinta, radius penuh. Perubahan nilai tampil
/// langsung — §9 melarang koreografi, dan meter bukan permukaan berbayangan.
class _Meter extends StatelessWidget {
  const _Meter({
    required this.fraction,
    required this.ink,
    required this.track,
  });

  final double fraction;
  final Color ink;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: KlapperRadii.pill,
      child: SizedBox(
        height: KlapperSpacing.meterTrackHeight,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: track)),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                child: ColoredBox(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

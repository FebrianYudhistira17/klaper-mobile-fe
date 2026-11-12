import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

/// Empty state — DESIGN.md §6: judul + deskripsi + aksi berikutnya, tanpa
/// ilustrasi dekoratif. Copy wajib dari tabel kanonik ux.md §10; komponen ini
/// sengaja tidak punya default agar copy tidak bisa dikarang di tempat pakai.
class KlapperEmptyState extends StatelessWidget {
  const KlapperEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.action,
    required this.icon,
  });

  final String title;
  final String description;
  final Widget? action;

  /// Ikon plate — bukan ilustrasi (§6 "tanpa ilustrasi dekoratif").
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hairline = theme.colorScheme.outlineVariant;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KlapperSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Plate ikon 48 dengan garis rambut — spesimen `h-12 w-12
            // rounded-lg border border-hairline bg-panel`.
            Container(
              width: KlapperSpacing.iconPlateSize,
              height: KlapperSpacing.iconPlateSize,
              decoration: BoxDecoration(
                color: KlapperPalette.panel,
                borderRadius: KlapperRadii.borderRadiusControl,
                border: Border.all(color: hairline, width: KlapperBorders.card),
              ),
              child: Icon(
                icon,
                size: KlapperSpacing.iconRow,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: KlapperSpacing.s12),
            Text(
              title,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: KlapperSpacing.s4),
            Text(
              description,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: KlapperSpacing.s16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

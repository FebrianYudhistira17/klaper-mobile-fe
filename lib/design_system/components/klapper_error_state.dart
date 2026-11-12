import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'klapper_button.dart';

/// Error state — DESIGN.md §6 + ux.md §8.2: selalu **apa yang salah · dengan
/// apa · jalan keluar**. Kode teknis boleh tampil sebagai detail sekunder,
/// tidak pernah sebagai kalimat utama (§7.5).
class KlapperErrorState extends StatelessWidget {
  const KlapperErrorState({
    super.key,
    required this.headline,
    required this.detail,
    this.onRetry,
    this.retryLabel = 'Coba ulang',
    this.statusCode,
  });

  final String headline;
  final String detail;
  final VoidCallback? onRetry;
  final String retryLabel;
  final String? statusCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KlapperSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Plate rose — border 1.5px + isi rose@10 (§2.3 "border 1.5px pada
            // input error" adalah satu-satunya tempat rose dipakai sebagai garis).
            Container(
              width: KlapperSpacing.iconPlateSize,
              height: KlapperSpacing.iconPlateSize,
              decoration: BoxDecoration(
                color: KlapperPalette.softFill(KlapperPalette.rose700),
                borderRadius: KlapperRadii.borderRadiusControl,
                border: Border.all(
                  color: KlapperPalette.softBorder(KlapperPalette.rose700),
                  width: KlapperBorders.interactive,
                ),
              ),
              child: const Icon(
                Icons.error_outline,
                size: KlapperSpacing.iconRow,
                color: KlapperPalette.rose700,
              ),
            ),
            const SizedBox(height: KlapperSpacing.s12),
            Text(
              headline,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: KlapperSpacing.s4),
            Text(
              detail,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (statusCode != null) ...[
              const SizedBox(height: KlapperSpacing.s4),
              Text(
                statusCode!,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: KlapperSpacing.s16),
              KlapperButton(
                label: retryLabel,
                variant: KlapperButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

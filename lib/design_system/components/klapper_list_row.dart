import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

/// Baris daftar — DESIGN.md §6 "Daftar baris, bukan kartu"; UX.md §10.
/// Baris 48dp, pemisah hairline, tanpa garis vertikal.
class KlapperListRow extends StatelessWidget {
  const KlapperListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.overline,
    this.leading,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final Widget title;
  final Widget? subtitle;
  final String? overline;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: KlapperSpacing.listRowHeight,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KlapperSpacing.s16,
            vertical: KlapperSpacing.s8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: KlapperSpacing.s12),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overline != null) ...[
                      Text(overline!, style: theme.textTheme.labelSmall),
                      const SizedBox(height: KlapperSpacing.micro),
                    ],
                    DefaultTextStyle.merge(
                      style: theme.textTheme.bodyMedium,
                      child: title,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: KlapperSpacing.micro),
                      DefaultTextStyle.merge(
                        style: theme.textTheme.labelMedium!,
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: KlapperSpacing.s12),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );

    if (!showDivider) return row;
    return Column(
      children: [
        row,
        Divider(
          height: KlapperBorders.dividerThickness,
          thickness: KlapperBorders.dividerThickness,
          color: KlapperPalette.divider(theme.brightness),
        ),
      ],
    );
  }
}

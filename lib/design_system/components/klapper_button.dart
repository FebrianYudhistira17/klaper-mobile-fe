import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

enum KlapperButtonVariant { primary, secondary, ghost, danger }

/// KlapperButton — DESIGN.md §6.
/// Satu primary per layar; destruktif memakai kata kerja eksplisit
/// (label adalah tanggung jawab pemanggil).
class KlapperButton extends StatelessWidget {
  const KlapperButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = KlapperButtonVariant.primary,
    this.icon,
    this.expanded = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final KlapperButtonVariant variant;
  final IconData? icon;
  final bool expanded;

  /// Mencegah double-submit; pressed = perubahan warna, bukan angkat (§9).
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onPressed != null && !busy;

    const shape = RoundedRectangleBorder(
      borderRadius: KlapperRadii.borderRadiusControl,
    );

    Widget child;
    switch (variant) {
      case KlapperButtonVariant.primary:
        child = FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            shape: shape,
            minimumSize: Size(
              expanded ? double.infinity : 0,
              KlapperSpacing.touchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: KlapperSpacing.s20),
          ),
          child: _content(context),
        );
      case KlapperButtonVariant.secondary:
        child = OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.onSurface,
            side: BorderSide(
              color: theme.colorScheme.onSurface,
              width: KlapperBorders.interactive,
            ),
            shape: shape,
            minimumSize: Size(
              expanded ? double.infinity : 0,
              KlapperSpacing.touchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: KlapperSpacing.s20),
          ),
          child: _content(context),
        );
      case KlapperButtonVariant.ghost:
        child = TextButton(
          onPressed: enabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.onSurface,
            minimumSize: Size(
              expanded ? double.infinity : 0,
              KlapperSpacing.touchTarget,
            ),
          ),
          child: _content(context),
        );
      case KlapperButtonVariant.danger:
        child = OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: KlapperPalette.rose700,
            side: const BorderSide(
              color: KlapperPalette.rose700,
              width: KlapperBorders.interactive,
            ),
            shape: shape,
            minimumSize: Size(
              expanded ? double.infinity : 0,
              KlapperSpacing.touchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: KlapperSpacing.s20),
          ),
          child: _content(context),
        );
    }

    return Opacity(
      opacity: enabled ? 1 : KlapperPalette.disabledOpacity,
      child: child,
    );
  }

  Widget _content(BuildContext context) {
    // §3: label tombol memakai bodyMedium (DM Sans 14.5 · 600).
    final labelStyle = Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          const SizedBox(
            width: KlapperSpacing.iconInline,
            height: KlapperSpacing.iconInline,
            child: CircularProgressIndicator(
              strokeWidth: KlapperSpacing.spinnerStroke,
            ),
          )
        else if (icon != null)
          Icon(icon, size: KlapperSpacing.iconControl),
        if (busy || icon != null) const SizedBox(width: KlapperSpacing.s8),
        Flexible(
          child: Text(label, style: labelStyle, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

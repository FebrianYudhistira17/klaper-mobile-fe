import 'package:flutter/material.dart';

import '../tokens/motion.dart';
import '../tokens/spacing.dart';
import '../tokens/theme.dart';
import '../tokens/typography.dart';

/// Tingkat toast — hanya tiga, mengikuti hue status §2.3. Tidak ada hue
/// keempat (§13 butir 12): "info" memakai amber, bukan biru Material.
enum KlapperToastLevel { success, info, error }

/// Toast — DESIGN.md §6; §4 edisi III.1: BUKAN permukaan modal, jadi flat
/// (elevasi 0 + border hairline, sudah dipasang `snackBarTheme`).
///
/// ux.md §15: kalimat yang bisa diucapkan lantang, tanpa kode teknis.
/// §7.5: setiap 409 punya tombol jalan keluar yang spesifik — karena itu
/// `action` ikut dispesifikasi di sini, bukan dilupakan.
abstract final class KlapperToast {
  /// Glyph dalam himpunan §5 (● ○ ✓ ⊘ → ⏸ ✝ ! ◷). Informasi = amber + ◷.
  static const glyph = {
    KlapperToastLevel.success: '✓',
    KlapperToastLevel.info: '◷',
    KlapperToastLevel.error: '⊘',
  };

  static Color hueOf(BuildContext context, KlapperToastLevel level) {
    final status =
        Theme.of(context).extension<KlapperStatusColors>() ??
        KlapperStatusColors.light;
    return switch (level) {
      KlapperToastLevel.success => status.validText,
      KlapperToastLevel.info => status.waitingText,
      KlapperToastLevel.error => status.rejectText,
    };
  }

  static SnackBar of(
    BuildContext context,
    String message, {
    KlapperToastLevel level = KlapperToastLevel.success,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final theme = Theme.of(context);
    final hue = hueOf(context, level);
    final action = onAction;

    return SnackBar(
      duration: KlapperMotion.toast,
      // §4: bayangan hanya untuk sheet & modal.
      elevation: 0,
      margin: const EdgeInsets.all(KlapperSpacing.s16),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Bukan satu-satunya penanda tingkat — hue dan kalimat sudah
          // menjelaskannya, jadi glyph dekoratif (§1.7).
          ExcludeSemantics(
            child: Text(
              glyph[level]!,
              style: KlapperTypography.badgeGlyph.copyWith(color: hue),
            ),
          ),
          const SizedBox(width: KlapperSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.snackBarTheme.contentTextStyle?.color,
              ),
            ),
          ),
          if (action != null && actionLabel != null) ...[
            const SizedBox(width: KlapperSpacing.s12),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
                action();
              },
              style: TextButton.styleFrom(
                foregroundColor: theme.snackBarTheme.actionTextColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: KlapperSpacing.s12,
                ),
                minimumSize: const Size(0, KlapperSpacing.chipHeight),
              ),
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tampilkan toast. ScaffoldMessenger wajib ada di ancestry layar.
void showKlapperToast(
  BuildContext context,
  String message, {
  KlapperToastLevel level = KlapperToastLevel.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  // Dua toast bertumpuk = yang lama menutupi yang baru.
  messenger.clearSnackBars();
  messenger.showSnackBar(
    KlapperToast.of(
      context,
      message,
      level: level,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

import 'package:flutter/material.dart';

import '../tokens/motion.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

/// Satu masalah pada form, menaut ke field-nya.
class KlapperFormError {
  const KlapperFormError({
    required this.label,
    required this.message,
    this.focusNode,
  });

  /// Label field — dibaca pengguna, bukan nama properti.
  final String label;

  /// Apa yang salah · dengan apa · jalan keluar (ux.md §8.2).
  final String message;

  /// Bila diisi, daftar tautan akan memindahkan fokus ke field ini.
  final FocusNode? focusNode;
}

/// Ringkasan galat form — ux.md §8.1.
///
/// Muncul HANYA saat submit dengan ≥ [threshold] field bermasalah, di atas
/// form, dan tidak pernah menggantikan pesan inline: pemanggil tetap wajib
/// meneruskan setiap [KlapperFormError.message] ke field masing-masing.
class KlapperFormErrorSummary extends StatelessWidget {
  const KlapperFormErrorSummary({super.key, required this.errors});

  /// Ambang dokumen: "submit dengan ≥3 field bermasalah".
  static const int threshold = 3;

  static bool shouldShow(int jumlahFieldBermasalah) =>
      jumlahFieldBermasalah >= threshold;

  final List<KlapperFormError> errors;

  void _goTo(BuildContext context, KlapperFormError error) {
    final node = error.focusNode;
    if (node == null) return;
    node.requestFocus();
    final target = node.context;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: KlapperMotion.quick);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hue = KlapperFieldBorders.messageHue(context);

    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Ringkasan galat: ${errors.length} field perlu diperbaiki',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: KlapperBorders.message, color: hue),
            const SizedBox(width: KlapperSpacing.s12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: KlapperSpacing.s4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periksa ${errors.length} bagian yang belum bisa disimpan',
                      style: KlapperTypography.fieldMessage.copyWith(
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(height: KlapperSpacing.s8),
                    for (final error in errors)
                      _ErrorLink(
                        error: error,
                        hue: hue,
                        onTap: () => _goTo(context, error),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorLink extends StatelessWidget {
  const _ErrorLink({
    required this.error,
    required this.hue,
    required this.onTap,
  });

  final KlapperFormError error;
  final Color hue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return KlapperFocusBuilder(
      builder: (context, node, {focused = false}) => KlapperFocusRing(
        focused: focused,
        child: Material(
          color: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: KlapperRadii.borderRadiusDense,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            focusNode: node,
            onTap: onTap,
            // §4: tautan lompat adalah target sentuh, bukan teks biasa —
            // kotaknya minimal 48dp meski isinya dua baris kecil.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: KlapperSpacing.touchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: KlapperSpacing.s4,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error.label,
                      style: KlapperTypography.fieldMessage.copyWith(
                        color: hue,
                      ),
                    ),
                    Text(
                      error.message,
                      style: KlapperTypography.fieldHelper.copyWith(
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/responsive.dart';
import '../tokens/spacing.dart';

/// Sheet bawah — DESIGN.md §7: radius atas 12, maks 86% viewport,
/// scrim tanpa blur, Esc menutup, fokus kembali ke pemicu.
Future<T?> showKlapperSheet<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext) content,
  Widget? footer,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  barrierColor: Theme.of(context).colorScheme.scrim,
  builder: (ctx) =>
      KlapperSheet(title: title, contentBuilder: content, footer: footer),
);

class KlapperSheet extends StatelessWidget {
  const KlapperSheet({
    super.key,
    required this.title,
    required this.contentBuilder,
    this.footer,
  });

  final String title;
  final Widget Function(BuildContext) contentBuilder;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final maxHeight = size.height * KlapperSpacing.sheetMaxHeightFactor;
    // §11: di atas 600dp sheet maks 560dp; di ponsel melebar penuh.
    final maxSheetWidth = KlapperResponsive.sheetMaxWidthFor(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: maxHeight,
        maxWidth: maxSheetWidth,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KlapperSpacing.s8),
            Center(
              child: Container(
                width: KlapperSpacing.grabWidth,
                height: KlapperSpacing.grabHeight,
                decoration: BoxDecoration(
                  color: KlapperPalette.grabHandle(theme.brightness),
                  borderRadius: KlapperRadii.pill,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KlapperSpacing.s16,
                KlapperSpacing.s12,
                KlapperSpacing.s8,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    // §3: Sheet title = `h3` dalam hierarki semantik.
                    child: Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.titleMedium),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    // §5: ikon-tombol = kata kerja + objek, dan tooltip wajib
                    // identik dengan label semantik.
                    tooltip: 'Tutup sheet',
                  ),
                ],
              ),
            ),
            const Divider(height: KlapperBorders.dividerThickness),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  KlapperSpacing.s16,
                  0,
                  KlapperSpacing.s16,
                  KlapperSpacing.s16,
                ),
                child: Builder(builder: contentBuilder),
              ),
            ),
            if (footer != null) ...[
              const Divider(height: KlapperBorders.dividerThickness),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KlapperSpacing.s16,
                  0,
                  KlapperSpacing.s16,
                  KlapperSpacing.s16,
                ),
                child: footer!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

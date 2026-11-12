import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/responsive.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

/// Satu baris menu bawah (§6).
class KlapperMenuItem {
  const KlapperMenuItem({
    required this.label,
    this.icon,
    this.selected = false,
    this.destructive = false,
  });

  final String label;
  final IconData? icon;

  /// Ditandai dengan ✓ tinta — bukan warna (§1.7).
  final bool selected;

  /// Aksi merusak dipisahkan pemisah dari aksi biasa (§6).
  final bool destructive;
}

/// Menu bawah — DESIGN.md §6 "menu bawah; aksi destruktif terpisah pemisah".
///
/// Mengembalikan indeks baris yang dipilih, atau null bila ditutup.
Future<int?> showKlapperMenu(
  BuildContext context, {
  String? title,
  required List<KlapperMenuItem> items,
}) {
  final destructiveAt = items.indexWhere((i) => i.destructive);
  final hasSplit = destructiveAt > 0;

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: KlapperPalette.scrim(
      Theme.of(context).colorScheme.brightness,
    ),
    backgroundColor: KlapperPalette.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: KlapperRadii.borderRadiusOverlayTop,
    ),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: KlapperResponsive.sheetMaxWidthFor(sheetContext),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KlapperSpacing.s16,
                  KlapperSpacing.s12,
                  KlapperSpacing.s16,
                  KlapperSpacing.s8,
                ),
                child: KlapperMenuLabel(text: title, emphasis: true),
              ),
            const Divider(height: KlapperBorders.dividerThickness),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (hasSplit && i == destructiveAt)
                        const Divider(height: KlapperBorders.dividerThickness),
                      _MenuRow(
                        item: items[i],
                        onTap: () => Navigator.of(sheetContext).pop(i),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Label baris menu — dipisah supaya judul sheet dan isi memakai gaya yang
/// sama tanpa menyalin token.
class KlapperMenuLabel extends StatelessWidget {
  const KlapperMenuLabel({
    super.key,
    required this.text,
    this.emphasis = false,
  });

  final String text;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: emphasis
          ? KlapperTypography.fieldLabel.copyWith(
              color: theme.textTheme.bodyMedium?.color,
            )
          : KlapperTypography.controlLabel.copyWith(
              color: theme.textTheme.bodyMedium?.color,
            ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item, required this.onTap});

  final KlapperMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hue = item.destructive
        ? KlapperPalette.rose700
        : theme.textTheme.bodyMedium?.color;

    return KlapperFocusBuilder(
      builder: (context, node, {focused = false}) => KlapperFocusRing(
        focused: focused,
        child: Material(
          color: item.selected
              ? KlapperPalette.rowWash(theme.colorScheme.brightness)
              : Colors.transparent,
          child: InkWell(
            focusNode: node,
            onTap: onTap,
            child: SizedBox(
              height: KlapperSpacing.menuItemHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KlapperSpacing.s16,
                ),
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      ExcludeSemantics(
                        child: Icon(
                          item.icon,
                          size: KlapperSpacing.iconRow,
                          color: hue,
                        ),
                      ),
                      const SizedBox(width: KlapperSpacing.s12),
                    ],
                    Expanded(child: KlapperMenuLabel(text: item.label)),
                    if (item.selected)
                      ExcludeSemantics(
                        child: Icon(
                          Icons.check,
                          size: KlapperSpacing.iconRow,
                          color: hue,
                          weight: KlapperSpacing.checkGlyphWeight,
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

/// Isi satu opsi [KlapperSelect].
class KlapperSelectItem<T> {
  const KlapperSelectItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// Select — §6. pemicunya adalah field 48dp; daftarnya menu bawah, bukan
/// dropdown Mengambang (mobile-only, §7).
class KlapperSelect<T> extends StatefulWidget {
  const KlapperSelect({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Pilih salah satu',
    this.helper,
    this.error,
    this.enabled = true,
  });

  final String label;
  final List<KlapperSelectItem<T>> items;
  final T? value;
  final ValueChanged<T> onChanged;
  final String placeholder;
  final String? helper;
  final String? error;
  final bool enabled;

  @override
  State<KlapperSelect<T>> createState() => _KlapperSelectState<T>();
}

class _KlapperSelectState<T> extends State<KlapperSelect<T>>
    with KlapperFocusTracking<KlapperSelect<T>> {
  @override
  FocusNode? get providedFocusNode => null;

  Future<void> _open() async {
    final index = await showKlapperMenu(
      context,
      title: widget.label,
      items: [
        for (final item in widget.items)
          KlapperMenuItem(
            label: item.label,
            selected: item.value == widget.value,
          ),
      ],
    );
    if (index != null) widget.onChanged(widget.items[index].value);
    // Fokus kembali ke pemicu setelah permukaan modal menutup (§7).
    if (mounted) focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String? selectedLabel;
    for (final item in widget.items) {
      if (item.value == widget.value) selectedLabel = item.label;
    }

    return KlapperFieldShell(
      label: widget.label,
      focused: focused,
      error: widget.error,
      helper: widget.helper,
      enabled: widget.enabled,
      child: SizedBox(
        height: KlapperSpacing.inputHeight,
        child: Material(
          color: KlapperPalette.panel,
          shape: KlapperFieldBorders.of(
            context,
            focused: focused,
            hasError: widget.error != null,
            enabled: widget.enabled,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            focusNode: focusNode,
            onTap: widget.enabled ? _open : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KlapperSpacing.fieldPaddingHorizontal,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedLabel ?? widget.placeholder,
                      style:
                          (selectedLabel == null
                                  ? KlapperTypography.fieldValue
                                  : KlapperTypography.fieldValue.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ))
                              .copyWith(
                                color: selectedLabel == null
                                    ? theme.textTheme.bodySmall?.color
                                    : theme.textTheme.bodyLarge?.color,
                              ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Dekoratif — pilihan terbaca dari label field + isi.
                  ExcludeSemantics(
                    child: Icon(
                      Icons.expand_more,
                      size: KlapperSpacing.iconRow,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

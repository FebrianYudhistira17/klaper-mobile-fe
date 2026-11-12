import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

/// Search — DESIGN.md §6 "Input / Textarea / Search".
///
/// Field pencarian memakai geometri input (48dp) dengan ikon cari di depan dan
/// tombol hapus di belakang. `focusNode` eksplisit disediakan karena ux.md §14
/// menuntut `/` memindahkan fokus ke pencarian: layar memegang node-nya dan
/// memanggil `requestFocus()`.
class KlapperSearch extends StatefulWidget {
  const KlapperSearch({
    super.key,
    required this.label,
    this.controller,
    this.hint = 'Ketik nama, NIS, atau NISN',
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final String hint;
  final String? error;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<KlapperSearch> createState() => _KlapperSearchState();
}

class _KlapperSearchState extends State<KlapperSearch>
    with KlapperFocusTracking<KlapperSearch> {
  @override
  FocusNode? get providedFocusNode => widget.focusNode;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(KlapperSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.removeListener(_onTextChanged);
      widget.controller?.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    super.dispose();
  }

  void _clear() {
    widget.controller?.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = theme.textTheme.bodySmall?.color;
    final hasText = (widget.controller?.text ?? '').isNotEmpty;

    return KlapperFieldShell(
      label: widget.label,
      focused: focused,
      error: widget.error,
      enabled: widget.enabled,
      child: SizedBox(
        height: KlapperSpacing.inputHeight,
        child: TextField(
          controller: widget.controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          textAlignVertical: TextAlignVertical.center,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          maxLines: 1,
          style: KlapperTypography.fieldValue.copyWith(
            color: theme.textTheme.bodyLarge?.color,
          ),
          cursorColor: theme.colorScheme.primary,
          decoration: klapperFieldDecoration(
            context,
            hint: widget.hint,
            focused: focused,
            hasError: widget.error != null,
            enabled: widget.enabled,
            prefix: Padding(
              padding: const EdgeInsets.only(
                left: KlapperSpacing.fieldPaddingHorizontal,
                right: KlapperSpacing.s8,
              ),
              // Dekoratif: makna dibawa label field.
              child: ExcludeSemantics(
                child: Icon(
                  Icons.search,
                  size: KlapperSpacing.iconRow,
                  color: meta,
                ),
              ),
            ),
            suffix: hasText
                ? IconButton(
                    onPressed: widget.enabled ? _clear : null,
                    icon: Icon(
                      Icons.close,
                      size: KlapperSpacing.iconControl,
                      color: meta,
                    ),
                    // Tooltip = label semantik (§5), kata kerja + objek (§14).
                    tooltip: 'Hapus kata kunci',
                    // Tanpa `compact`: visualDensity memangkas target jadi
                    // 40dp, dan §4 menuntut 48dp untuk yang bisa diketuk.
                    visualDensity: VisualDensity.standard,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Chip filter — §6 "aktif = fill tinta + affordance ×", §4 "chip 40dp …
/// wajib berjarak ≥ 8dp" (SC 2.5.8).
///
/// Chip tanpa × saat aktif adalah jebakan yang dilarang dokumen: affordance
/// penghapusan wajib ada.
class KlapperFilterChip extends StatelessWidget {
  const KlapperFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  /// Jumlah hasil untuk filter ini; angka tabular (§1.6).
  final String? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.colorScheme.brightness;
    final ink = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final onInk = brightness == Brightness.dark
        ? KlapperPalette.night
        : KlapperPalette.paper;
    final fg = selected ? onInk : theme.textTheme.bodyMedium?.color;

    // Kontrak baca adalah `label` ini — teks visual di bawah dikecualikan dari
    // semantik agar tidak diucapkan dua kali ("Filter Aktif, Aktif, 995").
    // × tidak menambah kata; status diucapkan lewat `toggled`.
    final spoken = count == null
        ? 'Filter $label'
        : 'Filter $label, $count hasil';

    return Semantics(
      button: true,
      toggled: selected,
      label: spoken,
      child: KlapperFocusBuilder(
        builder: (context, node, {focused = false}) => KlapperFocusRing(
          focused: focused,
          child: Material(
            color: selected ? ink : KlapperPalette.panel,
            shape: RoundedRectangleBorder(
              borderRadius: KlapperRadii.borderRadiusControl,
              side: selected
                  ? BorderSide(color: ink, width: KlapperBorders.interactive)
                  : BorderSide(
                      color: KlapperPalette.hairline(brightness),
                      width: KlapperBorders.card,
                    ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: node,
              onTap: () => onSelected(!selected),
              child: ExcludeSemantics(
                child: SizedBox(
                  height: KlapperSpacing.chipHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KlapperSpacing.fieldPaddingHorizontal,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: KlapperTypography.controlLabel.copyWith(
                            color: fg,
                          ),
                        ),
                        if (count != null) ...[
                          const SizedBox(width: KlapperSpacing.s8),
                          Text(
                            count!,
                            style: KlapperTypography.controlLabel.copyWith(
                              color: fg,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                        if (selected) ...[
                          const SizedBox(width: KlapperSpacing.s8),
                          Icon(
                            Icons.close,
                            size: KlapperSpacing.checkGlyphSize,
                            color: fg,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wrap bawaan untuk kumpulan chip — celah antar target 8dp (SC 2.5.8 §4).
class KlapperChipWrap extends StatelessWidget {
  const KlapperChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: KlapperSpacing.targetGap,
    runSpacing: KlapperSpacing.targetGap,
    children: children,
  );
}

/// Segmented control — §6 "aktif = panel + hairline, tanpa warna".
///
/// Spesimen memakai baris 44dp; §4 mengunci target sentuh 48dp tanpa
/// pengecualian untuk segmented, jadi angka dokumen yang dipakai.
class KlapperSegmented<T> extends StatelessWidget {
  const KlapperSegmented({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Nama grup untuk pembaca layar (padanan `aria-label` specimen).
  final String label;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.colorScheme.brightness;

    return Semantics(
      container: true,
      label: label,
      child: Container(
        decoration: BoxDecoration(
          color: KlapperPalette.meterTrack(brightness),
          borderRadius: KlapperRadii.borderRadiusControl,
          border: Border.all(
            color: KlapperPalette.hairline(brightness),
            width: KlapperBorders.card,
          ),
        ),
        // Inset cangkang hanya mendatar. Dengan inset vertikal, target di
        // dalamnya jadi 42dp dan §4 gugur — yang 48dp harus kotak yang
        // benar-benar diketuk, bukan tinggi cangkangnya saja.
        padding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.segmentedShellPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in options.entries)
              _SegmentItem(
                text: entry.value,
                selected: entry.key == value,
                onPressed: () => onChanged(entry.key),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.text,
    required this.selected,
    required this.onPressed,
  });

  final String text;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.colorScheme.brightness;

    return Expanded(
      child: KlapperFocusBuilder(
        builder: (context, node, {focused = false}) => Semantics(
          button: true,
          selected: selected,
          child: KlapperFocusRing(
            focused: focused,
            borderRadius: KlapperRadii.borderRadiusDense,
            child: Material(
              color: selected ? KlapperPalette.panel : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: KlapperRadii.borderRadiusDense,
                side: selected
                    ? BorderSide(
                        color: KlapperPalette.hairline(brightness),
                        width: KlapperBorders.card,
                      )
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                focusNode: node,
                onTap: onPressed,
                child: SizedBox(
                  height: KlapperSpacing.touchTarget,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KlapperSpacing.s16,
                    ),
                    child: Center(
                      child: Text(
                        text,
                        style: selected
                            ? KlapperTypography.tabLabelActive.copyWith(
                                color: theme.textTheme.bodyMedium?.color,
                              )
                            : KlapperTypography.tabLabelRest.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

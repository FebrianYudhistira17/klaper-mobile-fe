import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

Color _inkOf(Brightness b) =>
    b == Brightness.dark ? KlapperPalette.nightBone : KlapperPalette.ink;

Color _onInkOf(Brightness b) =>
    b == Brightness.dark ? KlapperPalette.night : KlapperPalette.paper;

/// Checkbox — DESIGN.md §6 "keadaan di label".
///
/// Baris utuh adalah target sentuh 48dp (§4), kotak 22×22 radius 6 border 2
/// hairline; tercentang = fill tinta + centang 14 (spesimen). Keadaan dibaca
/// lewat `Semantics(checked:)`, bukan lewat warna saja (§1.7).
class KlapperCheckbox extends StatelessWidget {
  const KlapperCheckbox({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.description,
    this.enabled = true,
    this.error = false,
    this.focusNode,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  /// Penjelasan tambahan di bawah label — jangan dipakai untuk pesan galat
  /// field (itu tugas [KlapperCheckbox.error] + pesan di luar komponen ini).
  final String? description;
  final bool enabled;

  /// Menandai kotak bermasalah dengan border rose 1.5px (§2.3).
  final bool error;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => _ControlRow(
    label: label,
    description: description,
    enabled: enabled,
    providedNode: focusNode,
    semanticsChecked: checked,
    onTap: enabled && onChanged != null ? () => onChanged!(!checked) : null,
    builder: (scheme, {focused = false}) => _Box(
      size: KlapperSpacing.checkBoxSize,
      brightness: scheme.brightness,
      filled: checked,
      error: error,
      focused: focused,
      child: checked
          ? ExcludeSemantics(
              child: Icon(
                Icons.check,
                size: KlapperSpacing.checkGlyphSize,
                color: _onInkOf(scheme.brightness),
                weight: KlapperSpacing.checkGlyphWeight,
              ),
            )
          : null,
    ),
  );
}

/// Radio — §6 "keadaan di label". Lingkaran 22 border 2, titik 10 saat terpilih.
class KlapperRadio<T> extends StatelessWidget {
  const KlapperRadio({
    super.key,
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.enabled = true,
    this.focusNode,
  });

  final String label;
  final T value;
  final T? groupValue;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return _ControlRow(
      label: label,
      enabled: enabled,
      providedNode: focusNode,
      semanticsChecked: selected,
      onTap: enabled ? () => onChanged(value) : null,
      builder: (scheme, {focused = false}) => _Box(
        size: KlapperSpacing.checkBoxSize,
        brightness: scheme.brightness,
        filled: false,
        selected: selected,
        round: true,
        focused: focused,
        child: selected
            ? Container(
                width: KlapperSpacing.radioDotSize,
                height: KlapperSpacing.radioDotSize,
                decoration: BoxDecoration(
                  color: _inkOf(scheme.brightness),
                  borderRadius: KlapperRadii.pill,
                ),
              )
            : null,
      ),
    );
  }
}

/// Switch — §6 "switch fill tinta". Track 32×18, thumb 16.
class KlapperSwitch extends StatelessWidget {
  const KlapperSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.enabled = true,
    this.focusNode,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => _ControlRow(
    label: label,
    description: description,
    enabled: enabled,
    providedNode: focusNode,
    semanticsChecked: value,
    onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
    builder: (scheme, {focused = false}) {
      final track = value
          ? _inkOf(scheme.brightness)
          : KlapperPalette.meterTrack(scheme.brightness);
      return KlapperFocusRing(
        focused: focused,
        borderRadius: KlapperRadii.borderRadiusDense,
        child: Container(
          width: KlapperSpacing.switchWidth,
          height: KlapperSpacing.switchHeight,
          decoration: BoxDecoration(
            color: track,
            borderRadius: KlapperRadii.pill,
            border: value
                ? null
                : Border.all(
                    color: KlapperPalette.hairline(scheme.brightness),
                    width: KlapperBorders.card,
                  ),
          ),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(KlapperSpacing.micro),
            child: Container(
              width: KlapperSpacing.switchThumb - KlapperSpacing.micro * 2,
              height: KlapperSpacing.switchThumb - KlapperSpacing.micro * 2,
              decoration: BoxDecoration(
                color: value
                    ? _onInkOf(scheme.brightness)
                    : _inkOf(scheme.brightness),
                borderRadius: KlapperRadii.pill,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Slider — §6 "nilai selalu tampil di label".
///
/// Nilai ditulis di sebelah label (bukan gelembung Material, yang tidak
/// dikenal §4) dan angka mono tabular agar tidak melompat-lompat saat digeser.
class KlapperSlider extends StatelessWidget {
  const KlapperSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
    this.divisions,
    this.valueLabel,
    this.enabled = true,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final int? divisions;

  /// Format tampilan nilai; default pembulatan ke bawah.
  final String Function(double value)? valueLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = valueLabel?.call(value) ?? value.round().toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: KlapperTypography.fieldLabel.copyWith(
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ),
            Text(
              shown,
              style: KlapperTypography.fieldValueMono.copyWith(
                color: _inkOf(scheme.brightness),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: KlapperSpacing.sliderTrackHeight,
            activeTrackColor: _inkOf(scheme.brightness),
            inactiveTrackColor: KlapperPalette.meterTrack(scheme.brightness),
            thumbColor: _inkOf(scheme.brightness),
            overlayColor: Colors.transparent,
            trackShape: const RectangularSliderTrackShape(),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: shown,
            onChanged: enabled ? onChanged : null,
            semanticFormatterCallback: (_) => '$label $shown',
          ),
        ),
      ],
    );
  }
}

/// Baris label + kotak kontrol, target 48dp, celah 12dp (spesimen `gap-3`).
class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.label,
    required this.enabled,
    required this.providedNode,
    required this.semanticsChecked,
    required this.builder,
    this.onTap,
    this.description,
  });

  final String label;
  final String? description;
  final bool enabled;
  final VoidCallback? onTap;
  final FocusNode? providedNode;
  final bool semanticsChecked;
  final Widget Function(ColorScheme scheme, {bool focused}) builder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      checked: semanticsChecked,
      enabled: enabled,
      label: description == null ? label : '$label. $description',
      child: KlapperFocusBuilder(
        focusNode: providedNode,
        builder: (context, node, {focused = false}) => Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: KlapperRadii.borderRadiusControl,
          ),
          child: InkWell(
            focusNode: node,
            onTap: onTap,
            child: Opacity(
              opacity: enabled ? 1 : KlapperPalette.disabledOpacity,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: KlapperSpacing.touchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: KlapperSpacing.s8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      builder(scheme, focused: focused),
                      const SizedBox(width: KlapperSpacing.controlLabelGap),
                      // Node `Semantics` di atas sudah membawa label +
                      // description; teks visual dikecualikan agar tidak
                      // diucapkan dua kali.
                      Expanded(
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: KlapperTypography.fieldValue.copyWith(
                                  color: theme.textTheme.bodyLarge?.color,
                                ),
                              ),
                              if (description != null)
                                Text(
                                  description!,
                                  style: KlapperTypography.fieldHelper.copyWith(
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

/// Kotak centang / lingkaran radio: 22dp, radius 6 (atau lingkaran), border
/// 2px hairline → tinta saat tercentang (§6, spesimen).
class _Box extends StatelessWidget {
  const _Box({
    required this.size,
    required this.brightness,
    required this.filled,
    required this.focused,
    this.child,
    this.error = false,
    this.selected = false,
    this.round = false,
  });

  final double size;
  final Brightness brightness;
  final bool filled;
  final bool selected;
  final bool error;
  final bool focused;
  final bool round;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final hue = error
        ? KlapperFieldBorders.messageHue(context)
        : (filled || selected
              ? _inkOf(brightness)
              : KlapperPalette.hairline(brightness));

    return KlapperFocusRing(
      focused: focused,
      borderRadius: round ? KlapperRadii.pill : KlapperRadii.borderRadiusDense,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? hue : Colors.transparent,
          borderRadius: round
              ? KlapperRadii.pill
              : KlapperRadii.borderRadiusDense,
          border: Border.all(
            color: hue,
            width: error
                ? KlapperBorders.message
                : (filled || selected
                      ? KlapperBorders.interactive
                      : KlapperSpacing.boxBorder),
          ),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

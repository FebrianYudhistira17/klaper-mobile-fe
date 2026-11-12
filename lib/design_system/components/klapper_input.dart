import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';

/// Input satu baris — DESIGN.md §6, ux.md §8.1.
///
/// Label di atas, pesan galat inline di bawah (bukan toast, bukan ringkasan
/// saja), fokus = border tinta 1.5px + cincin 2px, nilai numeric memakai
/// mono tabular (§3).
class KlapperInput extends StatefulWidget {
  const KlapperInput({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.mono = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;

  /// Pesan galat: tiga bagian wajib — apa · dengan apa · jalan keluar (§8.2).
  final String? error;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;

  /// Nilai yang dibandingkan atau dibaca teliti (NIS, NISN, tahun ajaran).
  final bool mono;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Dibatasi lewat formatter, bukan `TextField.maxLength`, agar penghitung
  /// Material tidak muncul di sudut (§4 tidak mengenal counter).
  final int? maxLength;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<KlapperInput> createState() => _KlapperInputState();
}

class _KlapperInputState extends State<KlapperInput>
    with KlapperFocusTracking<KlapperInput> {
  @override
  FocusNode? get providedFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return KlapperFieldShell(
      label: widget.label,
      focused: focused,
      error: widget.error,
      helper: widget.helper,
      enabled: widget.enabled,
      child: SizedBox(
        height: KlapperSpacing.inputHeight,
        child: TextField(
          controller: widget.controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textAlignVertical: TextAlignVertical.center,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          maxLines: 1,
          inputFormatters: widget.maxLength == null
              ? null
              : [LengthLimitingTextInputFormatter(widget.maxLength)],
          style:
              (widget.mono
                      ? KlapperTypography.fieldValueMono
                      : KlapperTypography.fieldValue)
                  .copyWith(color: theme.textTheme.bodyLarge?.color),
          cursorColor: theme.colorScheme.primary,
          cursorRadius: const Radius.circular(KlapperRadii.dense),
          decoration: klapperFieldDecoration(
            context,
            hint: widget.hint,
            focused: focused,
            hasError: widget.error != null,
            enabled: widget.enabled,
            prefix: widget.prefixIcon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      left: KlapperSpacing.fieldPaddingHorizontal,
                      right: KlapperSpacing.s8,
                    ),
                    child: Icon(
                      widget.prefixIcon,
                      size: KlapperSpacing.iconRow,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
            suffix: widget.suffix,
          ),
        ),
      ),
    );
  }
}

/// Textarea — §6. Tinggi tumbuh dari [minLines] sampai [maxLines].
class KlapperTextarea extends StatefulWidget {
  const KlapperTextarea({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.enabled = true,
    this.minLines = 3,
    this.maxLines = 6,
    this.focusNode,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final bool enabled;
  final int minLines;
  final int maxLines;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  @override
  State<KlapperTextarea> createState() => _KlapperTextareaState();
}

class _KlapperTextareaState extends State<KlapperTextarea>
    with KlapperFocusTracking<KlapperTextarea> {
  @override
  FocusNode? get providedFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KlapperFieldShell(
      label: widget.label,
      focused: focused,
      error: widget.error,
      helper: widget.helper,
      enabled: widget.enabled,
      child: TextField(
        controller: widget.controller,
        focusNode: focusNode,
        enabled: widget.enabled,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        onChanged: widget.onChanged,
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
          collapsed: false,
        ),
      ),
    );
  }
}

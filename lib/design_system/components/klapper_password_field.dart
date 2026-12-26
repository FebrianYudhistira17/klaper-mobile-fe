import 'package:flutter/material.dart';

import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_field.dart';

/// Input kata sandi — DESIGN.md §6 (Input) dengan sandi tersamar dan tombol
/// tampil/sembunyikan di belakang.
///
/// Komponen baru karena tidak ada varian obscured di `KlapperInput` (keputusan
/// tercatat di pilot-audit A11). Semua nilai dari token; ikon toggle mengikuti
/// aturan ikon-tombol ux.md §5 (tooltip = [kata kerja] + [objek], target 48dp),
/// sama seperti tombol hapus `KlapperSearch`.
class KlapperPasswordField extends StatefulWidget {
  const KlapperPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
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
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<KlapperPasswordField> createState() => _KlapperPasswordFieldState();
}

class _KlapperPasswordFieldState extends State<KlapperPasswordField>
    with KlapperFocusTracking<KlapperPasswordField> {
  /// Sandi awalnya tersamar: field kredensial tidak pernah menampilkan
  /// nilainya kecuali pengguna memintanya lewat ikon (PRD FR-AUTH).
  bool _terlihat = false;

  @override
  FocusNode? get providedFocusNode => widget.focusNode;

  void _toggle() {
    setState(() => _terlihat = !_terlihat);
    // Fokus kembali ke field: cincin fokus (§4) milik kontrol isi, bukan ikon.
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = theme.textTheme.bodySmall?.color;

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
          obscureText: !_terlihat,
          keyboardType: widget.keyboardType ?? TextInputType.visiblePassword,
          textInputAction: widget.textInputAction,
          textAlignVertical: TextAlignVertical.center,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          maxLines: 1,
          style: KlapperTypography.fieldValue.copyWith(
            color: theme.textTheme.bodyLarge?.color,
          ),
          cursorColor: theme.colorScheme.primary,
          cursorRadius: const Radius.circular(KlapperRadii.dense),
          decoration: klapperFieldDecoration(
            context,
            hint: widget.hint,
            focused: focused,
            hasError: widget.error != null,
            enabled: widget.enabled,
            suffix: IconButton(
              onPressed: widget.enabled ? _toggle : null,
              icon: Icon(
                _terlihat ? Icons.visibility_off : Icons.visibility,
                size: KlapperSpacing.iconControl,
                color: meta,
              ),
              // Tooltip = label semantik (ux.md §5), kata kerja + objek —
              // objeknya label field, pola sama dengan `KlapperMaskedField`.
              tooltip: _terlihat
                  ? 'Sembunyikan ${widget.label}'
                  : 'Tampilkan ${widget.label}',
              // Tanpa `compact`: visualDensity memangkas target ke 40dp, dan
              // §4 menuntut 48dp untuk yang bisa diketuk.
              visualDensity: VisualDensity.standard,
            ),
          ),
        ),
      ),
    );
  }
}
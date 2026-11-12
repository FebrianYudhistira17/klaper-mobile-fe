import 'package:flutter/material.dart';

import '../tokens/focus.dart';
import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/theme.dart';
import '../tokens/typography.dart';
import 'klapper_focus_ring.dart';

/// Border field per keadaan — DESIGN.md §4 + §6.
///
/// Ditentukan di sini, bukan lewat `InputDecoration.errorText`, karena pesan
/// galat dicetak di bawah cincin fokus (§6: "pesan inline di bawah field"):
/// kalau errorText yang dipakai, pesan ikut tertutup cincin.
abstract final class KlapperFieldBorders {
  static OutlineInputBorder of(
    BuildContext context, {
    required bool focused,
    required bool hasError,
    required bool enabled,
  }) {
    final brightness = Theme.of(context).colorScheme.brightness;
    if (hasError) {
      return OutlineInputBorder(
        borderRadius: KlapperRadii.borderRadiusControl,
        borderSide: BorderSide(
          color: messageHue(context),
          width: KlapperBorders.message,
        ),
      );
    }
    if (!enabled) {
      // Field nonaktif tetap hairline: tidak ada border "hidup" pada kontrol
      // yang tidak bisa dipakai (§4: border adalah pesan).
      return OutlineInputBorder(
        borderRadius: KlapperRadii.borderRadiusControl,
        borderSide: BorderSide(
          color: KlapperPalette.hairline(brightness),
          width: KlapperBorders.card,
        ),
      );
    }
    return OutlineInputBorder(
      borderRadius: KlapperRadii.borderRadiusControl,
      borderSide: focused
          ? KlapperFocus.border(brightness)
          : BorderSide(
              color: KlapperPalette.hairline(brightness),
              width: KlapperBorders.card,
            ),
    );
  }

  /// Teks & garis pesan galat. §4 menyebut rose-700; mode malam memakai
  /// rose-300 dari extension status supaya tetap ≥ 4,89:1 (§2.4).
  static Color messageHue(BuildContext context) =>
      Theme.of(context).extension<KlapperStatusColors>()?.rejectText ??
      KlapperPalette.rose700;
}

/// `InputDecoration` untuk kontrol form §6 — dipakai input, textarea, search,
/// dan date picker supaya border per keadaan tidak disalin empat kali.
InputDecoration klapperFieldDecoration(
  BuildContext context, {
  String? hint,
  Widget? prefix,
  Widget? suffix,
  bool focused = false,
  bool hasError = false,
  bool enabled = true,

  /// `true` untuk field satu baris setinggi 48dp (teks dipusatkan lewat
  /// `TextAlignVertical`); `false` untuk textarea yang tingginya tumbuh.
  bool collapsed = true,
}) {
  final theme = Theme.of(context);
  return InputDecoration(
    filled: true,
    isCollapsed: collapsed,
    contentPadding: collapsed
        ? const EdgeInsets.symmetric(
            horizontal: KlapperSpacing.fieldPaddingHorizontal,
          )
        : const EdgeInsets.fromLTRB(
            KlapperSpacing.fieldPaddingHorizontal,
            KlapperSpacing.s12,
            KlapperSpacing.fieldPaddingHorizontal,
            KlapperSpacing.s12,
          ),
    hintText: hint,
    hintStyle: KlapperTypography.fieldValue.copyWith(
      color: theme.textTheme.bodySmall?.color,
    ),
    prefixIcon: prefix,
    prefixIconConstraints: const BoxConstraints(
      minWidth: KlapperSpacing.fieldPaddingHorizontal,
    ),
    suffixIcon: suffix,
    suffixIconConstraints: const BoxConstraints(
      minWidth: KlapperSpacing.fieldPaddingHorizontal,
    ),
    border: KlapperFieldBorders.of(
      context,
      focused: focused,
      hasError: hasError,
      enabled: enabled,
    ),
    enabledBorder: KlapperFieldBorders.of(
      context,
      focused: false,
      hasError: hasError,
      enabled: enabled,
    ),
    focusedBorder: KlapperFieldBorders.of(
      context,
      focused: true,
      hasError: hasError,
      enabled: enabled,
    ),
  );
}

/// Kerangka satu field: label di atas, kontrol di tengah (dengan cincin fokus),
/// pesan inline di bawah. Semua kontrol form §6 memakai kerangka ini agar
/// aturan §6 dan §8.1 tidak ditulis ulang per komponen.
class KlapperFieldShell extends StatelessWidget {
  const KlapperFieldShell({
    super.key,
    required this.label,
    required this.child,
    this.focused = false,
    this.error,
    this.helper,
    this.enabled = true,
  });

  final String label;
  final Widget child;
  final bool focused;

  /// Pesan galat: tampil inline di bawah field, bukan di toast atau ringkasan
  /// saja (ux.md §8.1).
  final String? error;
  final String? helper;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = KlapperTypography.fieldLabel.copyWith(
      color: theme.textTheme.bodyMedium?.color,
    );

    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: KlapperSpacing.fieldLabelGap),
        KlapperFocusRing(
          focused: focused && enabled,
          // Label visual berada di luar kotak; hubungan field↔label tetap
          // dibawa ke tree semantik lewat anotasi ini (SC 3.3.2).
          child: Semantics(label: label, child: child),
        ),
      ],
    );

    final message = switch ((error, helper)) {
      (final String err, _) => Text(
        err,
        style: KlapperTypography.fieldMessage.copyWith(
          color: KlapperFieldBorders.messageHue(context),
        ),
      ),
      (_, final String help?) => Text(
        help,
        style: KlapperTypography.fieldHelper.copyWith(
          color: theme.textTheme.bodySmall?.color,
        ),
      ),
      _ => null,
    };

    if (!enabled) {
      // Specimen meredup label + kotak; pesan tetap terbaca penuh.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: KlapperPalette.disabledOpacity,
            child: KlapperNoInteractive(child: field),
          ),
          if (message != null) ...[
            const SizedBox(height: KlapperSpacing.fieldLabelGap),
            message,
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        if (message != null) ...[
          const SizedBox(height: KlapperSpacing.fieldLabelGap),
          // Live region: galat yang muncul saat blur/submit dibacakan tanpa
          // memaksa pengguna menavigasi ulang field-nya.
          Semantics(liveRegion: true, child: message),
        ],
      ],
    );
  }
}

/// Membungkus subtree non-interaktif agar peredaman disabled tidak menyisakan
/// target sentuh yang masih menerima tap (§4: target 48dp hanya untuk yang
/// bisa dipakai).
class KlapperNoInteractive extends StatelessWidget {
  const KlapperNoInteractive({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(child: child);
}

/// Melacak keadaan fokus sebuah kontrol form.
///
/// Cincin fokus (§4) harus dirender oleh kontrol itu sendiri, bukan oleh
/// `InputDecorator`, jadi setiap field butuh node + listener yang sama.
mixin KlapperFocusTracking<T extends StatefulWidget> on State<T> {
  FocusNode? _internal;
  FocusNode? _listened;

  /// Node dari pemanggil, atau null bila kontrol boleh membuat sendiri.
  FocusNode? get providedFocusNode;

  bool focused = false;

  FocusNode get focusNode => providedFocusNode ?? (_internal ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _trackFocus();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _trackFocus();
  }

  void _trackFocus() {
    final next = focusNode;
    if (identical(_listened, next)) return;
    _listened?.removeListener(_onFocusChanged);
    _listened = next;
    next.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() => focused = focusNode.hasFocus);
  }

  @override
  void dispose() {
    _listened?.removeListener(_onFocusChanged);
    _internal?.dispose();
    super.dispose();
  }
}

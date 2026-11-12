import 'dart:async';

import 'package:flutter/material.dart';

import '../tokens/privacy.dart';
import '../tokens/spacing.dart';
import 'klapper_button.dart';
import 'klapper_dialog.dart';

/// Pola UX.md §7.4 / DESIGN.md §8 — reveal data sensitif.
/// Keadaan diam: `••••••••` + 4 digit terakhir.
/// Reveal = dua langkah (konfirmasi aktor + waktu + konsekuensi audit),
/// auto-mask 45 detik.
class KlapperMaskedField extends StatefulWidget {
  const KlapperMaskedField({
    super.key,
    required this.label,
    required this.value,
    required this.actor,
    this.onRevealLogged,
  });

  final String label;
  final String value;
  final String actor;

  /// Dipanggil tepat sekali per peristiwa reveal (audit, AC-69).
  final VoidCallback? onRevealLogged;

  @override
  State<KlapperMaskedField> createState() => _KlapperMaskedFieldState();
}

class _KlapperMaskedFieldState extends State<KlapperMaskedField> {
  bool _revealed = false;
  Timer? _autoMask;

  String get _muted {
    final tail = widget.value.length > KlapperPrivacy.visibleTailDigits
        ? widget.value.substring(
            widget.value.length - KlapperPrivacy.visibleTailDigits,
          )
        : '';
    return '${KlapperPrivacy.maskedPrefix}$tail';
  }

  @override
  void dispose() {
    _autoMask?.cancel();
    super.dispose();
  }

  Future<void> _reveal() async {
    final now = DateTime.now();
    final confirmed = await confirmDestructive(
      context,
      title: 'Tampilkan ${widget.label}?',
      message:
          'Aktor: ${widget.actor} · Waktu: ${_format(now)} · '
          'Aksi ini tercatat satu kali pada jejak audit dan nilai akan '
          'tersamar kembali otomatis dalam '
          '${KlapperPrivacy.autoMaskAfter.inSeconds} detik.',
      confirmLabel: 'Tampilkan dan catat audit',
    );
    if (!confirmed || !mounted) return;
    widget.onRevealLogged?.call();
    setState(() => _revealed = true);
    _autoMask?.cancel();
    _autoMask = Timer(KlapperPrivacy.autoMaskAfter, () {
      if (mounted) setState(() => _revealed = false);
    });
  }

  static String _format(DateTime d) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${bulan[d.month - 1]} ${d.year}, $hh.$mm WIB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.label, style: theme.textTheme.labelSmall),
              const SizedBox(height: KlapperSpacing.micro),
              Text(
                _revealed ? widget.value : _muted,
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ),
        // Flexible, bukan tombol tak-terkekang: pada textScale 200% label
        // wrap dua baris alih-alih mendesak keluar baris (DESIGN.md §11).
        Flexible(
          flex: 2,
          child: KlapperButton(
            label: _revealed
                ? 'Sembunyikan ${widget.label}'
                : 'Tampilkan ${widget.label}',
            variant: KlapperButtonVariant.ghost,
            onPressed: _revealed
                ? () => setState(() {
                    _revealed = false;
                    _autoMask?.cancel();
                  })
                : _reveal,
          ),
        ),
      ],
    );
  }
}

/// Baris label/nilai standar untuk layar detail.
class KlapperDetailField extends StatelessWidget {
  const KlapperDetailField({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KlapperSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: theme.textTheme.labelSmall),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: mono
                  ? theme.textTheme.labelLarge
                  : theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

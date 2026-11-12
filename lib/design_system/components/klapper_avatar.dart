import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Avatar — DESIGN.md §6 "inisial di plate; bukan foto wajib".
///
/// Default **dekoratif**: di samping nama siswa, inisial tidak boleh dibaca
/// dua kali (spesimen memasang `aria-hidden="true"`). Baru punya label
/// semantik kalau berdiri sendiri, mis. di layar Akun — isi `semanticLabel`.
class KlapperAvatar extends StatelessWidget {
  const KlapperAvatar({
    super.key,
    required this.initials,
    this.selected = false,
    this.size = KlapperSpacing.avatarSize,
    this.semanticLabel,
  });

  final String initials;

  /// Terpilih = fill tinta 1.5px (spesimen kanan), netral = plate + hairline.
  final bool selected;
  final double size;
  final String? semanticLabel;

  /// Inisial dari nama orang — dua huruf, kata pertama dan terakhir.
  /// Nama Indonesia tiga kata ("Dra. Hj. Ratna Kusuma") tetap dua inisial.
  static String initialsDari(String nama) {
    final kata = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((k) => k.isNotEmpty)
        .toList();
    if (kata.isEmpty) return '';
    String ambil(String k) => k.substring(0, 1).toUpperCase();
    if (kata.length == 1) return ambil(kata.first);
    return '${ambil(kata.first)}${ambil(kata.last)}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = scheme.brightness;
    final ink = brightness == Brightness.dark
        ? KlapperPalette.nightBone
        : KlapperPalette.ink;
    final onInk = brightness == Brightness.dark
        ? KlapperPalette.night
        : KlapperPalette.paper;

    final plate = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? ink : KlapperPalette.panel,
        border: Border.all(
          color: selected ? ink : KlapperPalette.hairline(brightness),
          width: selected ? KlapperBorders.interactive : KlapperBorders.card,
        ),
      ),
      child: Text(
        initials,
        style: KlapperTypography.avatarInitial.copyWith(
          color: selected ? onInk : ink,
        ),
      ),
    );

    if (semanticLabel == null) return ExcludeSemantics(child: plate);
    return Semantics(label: semanticLabel, child: plate);
  }
}

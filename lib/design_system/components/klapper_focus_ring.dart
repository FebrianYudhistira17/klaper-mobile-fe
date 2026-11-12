import 'package:flutter/material.dart';

import '../tokens/focus.dart';
import '../tokens/radii.dart';

/// Cincin fokus terlihat — DESIGN.md §4 (Edisi III.1, SC 2.4.7 & 1.4.11).
///
/// Dipakai di sekeliling kontrol yang border-nya tidak bisa mengekspresikan
/// celah (input, chip, switch, tombol paginasi). Border tinta 1.5px tetap
/// menjadi penanda utama; cincin 12% hanya penebalan dan tidak pernah berdiri
/// sendiri. Indikator tidak pernah dihapus: cincin muncul untuk focusKind
/// keyboard (`FocusManager` melaporkan `FocusKind.traversal` saat navigasi
/// keyboard, dan `onPointerDown` untuk sentuh — keduanya ditampilkan, karena
/// §4 melarang menghapus penanda fokus pada salah satu jalur).
class KlapperFocusRing extends StatelessWidget {
  const KlapperFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.borderRadius = KlapperRadii.borderRadiusControl,
  });

  final bool focused;
  final Widget child;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    if (!focused) return child;
    final brightness = Theme.of(context).colorScheme.brightness;

    return Padding(
      padding: const EdgeInsets.all(KlapperFocus.ringOffset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.fromBorderSide(KlapperFocus.ring(brightness)),
          borderRadius: KlapperFocus.radiusFor(borderRadius),
        ),
        child: child,
      ),
    );
  }
}

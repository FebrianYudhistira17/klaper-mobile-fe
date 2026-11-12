import 'package:flutter/widgets.dart';

/// Motion DESIGN.md §9: satu momen per interaksi, 150–220ms, easeOutCubic.
///
/// §9 tidak menyebut angka untuk shimmer skeleton, umur toast, dan delay tooltip;
/// ketiganya dinyatakan di sini sebagai keputusan yang bisa direvisi dokumen,
/// bukan disebar sebagai literal di komponen (temuan pilot A9).
abstract final class KlapperMotion {
  static const Duration quick = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 180);
  static const Duration deliberate = Duration(milliseconds: 220);

  static const Curve curve = Curves.easeOutCubic;

  /// Siklus shimmer skeleton — spesimen `animation: shimmer 1.6s linear`.
  static const Duration skeletonCycle = Duration(milliseconds: 1600);

  /// Umur toast (§6 "Toast").
  static const Duration toast = Duration(seconds: 6);

  /// Delay tooltip pointer — spesimen `delayDuration={200}`; 0 di sentuh.
  static const Duration tooltipWait = Duration(milliseconds: 200);

  /// `prefers-reduced-motion` menghentikan reveal & shimmer (§9).
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Durasi yang menghormati reduced-motion — pakai ini, bukan literal.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduceMotion(context) ? Duration.zero : duration;
}

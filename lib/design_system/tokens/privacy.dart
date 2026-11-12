// Nilai mentah kebijakan privasi DESIGN.md §8 — bukan di widget.

/// Parameter penyamaran data sensitif (§8, ux.md §11).
abstract final class KlapperPrivacy {
  /// Keadaan diam: delapan titik + 4 digit terakhir.
  static const maskedPrefix = '••••••••';

  /// Jumlah digit yang tetap tampil saat tersamar (§8).
  static const int visibleTailDigits = 4;

  /// Auto-mask (§8): 45 detik setelah reveal.
  static const Duration autoMaskAfter = Duration(seconds: 45);
}

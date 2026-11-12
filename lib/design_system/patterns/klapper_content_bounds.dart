import 'package:flutter/material.dart';

import '../tokens/responsive.dart';

/// Batas lebar konten — DESIGN.md §11: ≥ 840dp konten maks 560dp terpusat.
/// Tanpa ini, layar ponsel meregang jadi baris 1280dp yang tak terbaca.
class KlapperContentBounds extends StatelessWidget {
  const KlapperContentBounds({super.key, required this.child, this.maxWidth});

  final Widget child;

  /// Lewatkan hanya untuk penyimpangan yang disengaja dari §11.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final cap = maxWidth ?? KlapperResponsive.contentMaxWidthFor(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: cap),
        child: child,
      ),
    );
  }
}

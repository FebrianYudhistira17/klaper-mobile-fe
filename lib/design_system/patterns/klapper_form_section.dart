import 'package:flutter/material.dart';

import '../tokens/spacing.dart';
import 'klapper_headings.dart';

/// Form section — DESIGN.md §6 "form_section" + §11.
///
/// Side rail desktop dicabut bersama edisi mobile-only: judul bagian selalu di
/// ATAS isinya, satu kolom, dan baru boleh berdiri dua kolom pada 600–839dp
/// (§11 "grid 2 kolom") — itu urusan pemanggil, komponen ini hanya menjamin
/// jarak label↔isi 8dp dan satu `h2` per bagian.
class KlapperFormSection extends StatelessWidget {
  const KlapperFormSection({
    super.key,
    required this.label,
    required this.children,
  });

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      KlapperSectionHeading(label: label),
      const SizedBox(height: KlapperSpacing.s8),
      ...children,
    ],
  );
}

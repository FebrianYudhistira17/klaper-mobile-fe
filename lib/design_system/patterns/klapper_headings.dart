import 'package:flutter/material.dart';

/// Section heading — DESIGN.md §3 (Edisi III.1): DM Sans 14 · 650, padanan
/// semantik `h2`. Struktur mengikuti hierarki visual, tidak pernah sebaliknya
/// (SC 1.3.1), karena itu penanda semantik menempel di komponen, bukan di
/// tempat pakai.
class KlapperSectionHeading extends StatelessWidget {
  const KlapperSectionHeading({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(label, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Judul layar — `h1`. Tepat satu per layar (§3): pakai ini hanya untuk judul
/// halaman kerja; layar verifikasi publik memakai Display.
class KlapperPageHeading extends StatelessWidget {
  const KlapperPageHeading({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(label, style: Theme.of(context).textTheme.headlineSmall),
  );
}

/// Grup label + isi ada di `klapper_form_section.dart` — komponen ini hanya
/// membawa dua tingkat heading (§3).

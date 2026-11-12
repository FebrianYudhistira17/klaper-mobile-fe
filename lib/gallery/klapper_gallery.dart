import 'package:flutter/material.dart';

import '../design_system/patterns/klapper_headings.dart';
import '../design_system/tokens/radii.dart';
import '../design_system/tokens/responsive.dart';
import '../design_system/tokens/spacing.dart';
import '../design_system/tokens/typography.dart';
import 'klapper_gallery_cases.dart';

export 'klapper_gallery_cases.dart'
    show KlapperGalleryCase, KlapperGallerySection, klapperGallerySections;

/// Galeri komponen — setiap komponen di setiap state, dalam satu guliran.
///
/// Bukan bagian aplikasi: dijalankan lewat `flutter run -t
/// lib/main_gallery.dart`. Isinya bukan tulisan file ini: daftarnya hidup di
/// `klapper_gallery_cases.dart` dan dibaca juga oleh golden test, jadi contoh
/// yang masuk galeri otomatis ikut ter-golden.
///
/// Teks kecil di atas tiap contoh adalah **label pengembang**, bukan copy
/// produk — §10 melarang copy dikarang, dan caption seperti ini tidak pernah
/// sampai ke pengguna, karena itu tiap-duanya dibungkus `ExcludeSemantics`.
class KlapperGallery extends StatelessWidget {
  const KlapperGallery({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(KlapperSpacing.s24),
    children: [
      const KlapperPageHeading(label: 'Galeri komponen'),
      const SizedBox(height: KlapperSpacing.s8),
      for (final section in klapperGallerySections)
        _Section(
          title: section.title,
          cases: [
            for (final item in section.cases)
              _Case(
                item.caption,
                KeyedSubtree(key: _caseKey(item), child: item.child),
              ),
          ],
          twoUp: section.twoUp,
        ),
    ],
  );
}

/// Kunci stabil untuk setiap contoh, supaya test bisa menunjuk satu case tanpa
/// menebak posisinya di daftar. Namanya berasal dari caption — caption adalah
/// satu-satunya hal yang membedakan dua contoh, dan ia ditulis orang yang
/// menambah contoh itu.
LocalKey _caseKey(KlapperGalleryCase item) =>
    ValueKey<String>('kas:${item.caption}');

/// Contoh satu kasus: caption label pengembang di atas, komponennya di bawah.
class _Case extends StatelessWidget {
  const _Case(this.caption, this.child);

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(
          caption,
          style: KlapperTypography.fieldMessage.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      const SizedBox(height: KlapperSpacing.s8),
      child,
    ],
  );
}

/// Seksi galeri: judul h2 + kasus. `twoUp` menyusun kasus dua kolom di ≥ 600dp
/// supaya field yang sempit tidak tenggelam di lautan putih.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.cases,
    this.twoUp = false,
  });

  final String title;
  final List<_Case> cases;
  final bool twoUp;

  @override
  Widget build(BuildContext context) {
    final columns = twoUp ? KlapperResponsive.columnsFor(context) : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KlapperSectionHeading(label: title),
        const SizedBox(height: KlapperSpacing.s16),
        if (columns == 1)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in cases) ...[
                item,
                const SizedBox(height: KlapperSpacing.s20),
              ],
            ],
          )
        else
          _Grid(cases: cases, columns: columns),
        const Divider(
          height: KlapperBorders.dividerThickness,
          thickness: KlapperBorders.dividerThickness,
        ),
        const SizedBox(height: KlapperSpacing.s24),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.cases, required this.columns});

  final List<_Case> cases;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cases.length; i += columns) {
      final slice = cases.skip(i).take(columns).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: KlapperSpacing.s20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final cell in slice)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: KlapperSpacing.s16),
                    child: cell,
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

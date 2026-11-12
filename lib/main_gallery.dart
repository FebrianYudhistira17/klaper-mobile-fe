import 'package:flutter/material.dart';

import 'design_system/patterns/klapper_app_bar.dart';
import 'design_system/tokens/spacing.dart';
import 'design_system/tokens/theme.dart';
import 'gallery/klapper_gallery.dart';

/// Cangkang galeri: `flutter run -t lib/main_gallery.dart`.
///
/// Terpisah dari `main.dart` supaya galeri tidak ikut terbawa ke build
/// aplikasi, dan supaya mode terang/gelap bisa dibandingkan tanpa menyentuh
/// setelan sistem.
void main() => runApp(const _GalleryApp());

class _GalleryApp extends StatefulWidget {
  const _GalleryApp();

  @override
  State<_GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<_GalleryApp> {
  bool _gelap = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: KlapperTheme.light(),
      darkTheme: KlapperTheme.dark(),
      themeMode: _gelap ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: KlapperAppBar(
          title: 'Sistem desain Klapper',
          subtitle: 'Edisi III.1 · mobile',
          actions: [
            KlapperAppBarAction(
              icon: _gelap
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              tooltip: 'Ganti mode — terang atau gelap',
              onPressed: () => setState(() => _gelap = !_gelap),
            ),
          ],
        ),
        body: const Padding(
          padding: EdgeInsets.only(top: KlapperSpacing.s8),
          child: KlapperGallery(),
        ),
      ),
    );
  }
}

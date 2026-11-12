import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/kebijakan_ulang.dart';
import 'app/router.dart';
import 'design_system/tokens/theme.dart';

/// Klapper Siswa — klien Mobile. Batas baca + persetujuan PRD §2.4 masih
/// berlaku untuk layar yang dibangun; peta rute penuh ada di
/// `app/router.dart` (ux.md §4.2) dan tujuan navigasi global di §12.
void main() =>
    runApp(const ProviderScope(retry: kebijakanUlang, child: KlapperApp()));

class KlapperApp extends ConsumerWidget {
  const KlapperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Klapper Siswa',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: KlapperTheme.light(),
      darkTheme: KlapperTheme.dark(),
      themeMode: ThemeMode.system,
    );
  }
}

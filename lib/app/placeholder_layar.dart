import 'package:flutter/material.dart';

import '../design_system/components/klapper_empty_state.dart';
import '../design_system/patterns/klapper_bottom_nav.dart';

/// Layar sementara untuk rute yang petanya sudah ada di ux.md §4.2 tetapi
/// layarnya belum dibangun (Fase 4).
///
/// Ini sengaja bukan layar karangan: yang ditampilkan adalah nama rute, rujukan
/// dokumen yang mendefinisikannya, dan pernyataan bahwa kerjanya belum ada.
/// Copy di sini **bukan** copy produk ux.md §10 — §10 tidak mendaftar keadaan
/// "belum dibangun", jadi teksnya ditandai sebagai sementara (pilot-audit B15).
class KlapperPlaceholderScreen extends StatelessWidget {
  const KlapperPlaceholderScreen({
    super.key,
    required this.destinasi,
    required this.rujukan,
    this.dariNav = false,
  });

  final String destinasi;

  /// Bagian dokumen yang mendefinisikan layar ini — supaya yang membaca tahu
  /// ke mana harus mengembalikan jawabannya, bukan menebak dari judul.
  final String rujukan;

  /// Tujuan bottom nav §12: ditandai agar daftar "mana yang sudah ada" bisa
  /// dibaca dari satu tempat.
  final bool dariNav;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(destinasi), automaticallyImplyLeading: true),
      body: KlapperEmptyState(
        icon: Icons.construction_outlined,
        title: 'Layar $destinasi belum dibangun',
        description: dariNav
            ? 'Rute ini adalah tujuan navigasi global ux.md §12 dan belum '
                  'punya layar. Definisinya: $rujukan.'
            : 'Rute ini ada di peta ux.md §4.2 dan belum punya layar. '
                  'Definisinya: $rujukan.',
      ),
    );
  }
}

/// Shell lima tujuan ux.md §12 — bottom nav dipasang di sini, bukan di layar,
/// supaya setiap rute dalam cabang berbagi baris yang sama.
class KlapperShell extends StatelessWidget {
  const KlapperShell({
    super.key,
    required this.currentIndex,
    required this.onPilih,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onPilih;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: KlapperBottomNav(
        destinations: KlapperNavGoals.semua,
        index: currentIndex,
        onSelect: onPilih,
      ),
    );
  }
}

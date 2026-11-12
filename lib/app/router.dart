import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/beranda/screens/beranda_screen.dart';
import '../features/persetujuan/screens/antrean_persetujuan_screen.dart';
import '../features/siswa/screens/cari_siswa_screen.dart';
import '../features/siswa/screens/detail_siswa_screen.dart';
import 'placeholder_layar.dart';

/// Peta rute — persis ux.md §4.2 (Edisi II, mobile-only), tanpa rute tambahan.
///
/// Dua hal yang tidak boleh dibaca sebagai keputusan desain dari file ini:
///
/// - Lima rute pertama adalah tujuan bottom nav ux.md §12; sisanya (/import,
///   /temuan, /laporan, /audit, /verifikasi/:token) ada di peta §4.2 tetapi
///   bukan tujuan global, jadi ia dibuka tanpa baris navigasi.
/// - Layar yang berfungsi penuh baru tiga: `/siswa` (+ `/siswa/:id` pilot) dan
///   `/persetujuan`. Enam rute `/siswa/:id/...` adalah tujuh tab profil ux.md
///   §4.3 yang belum dipindahkan ke rute — jumlah tab mobile masih terbuka
///   sebagai B3.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/siswa',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => KlapperShell(
          currentIndex: navigationShell.currentIndex,
          onPilih: navigationShell.goBranch,
          child: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beranda',
                builder: (context, state) => const BerandaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/siswa',
                builder: (context, state) => const CariSiswaScreen(),
                routes: [
                  GoRoute(
                    path: 'baru',
                    builder: (context, state) => const KlapperPlaceholderScreen(
                      destinasi: 'Siswa baru',
                      rujukan: 'ux.md §5.1 form bertahap, urutan terkunci',
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        DetailSiswaScreen(siswaId: state.pathParameters['id']!),
                    routes: [
                      for (final tab in _tabProfil)
                        GoRoute(
                          path: tab.path,
                          builder: (context, state) => KlapperPlaceholderScreen(
                            destinasi: tab.destinasi,
                            rujukan: tab.rujukan,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/persetujuan',
                builder: (context, state) => const AntreanPersetujuanScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/klapper',
                builder: (context, state) => const KlapperPlaceholderScreen(
                  destinasi: 'Klapper',
                  rujukan: 'ux.md §5.6 pilih angkatan / abjad',
                  dariNav: true,
                ),
                routes: [
                  GoRoute(
                    path: ':angkatan',
                    builder: (context, state) => KlapperPlaceholderScreen(
                      destinasi: 'Klapper ${state.pathParameters['angkatan']}',
                      rujukan: 'ux.md §5.6 versi, snapshot, pengesahan, unduh',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pengaturan',
                builder: (context, state) => const KlapperPlaceholderScreen(
                  destinasi: 'Akun',
                  rujukan:
                      'ux.md §12 tujuan "Akun" · §4.2 /pengaturan '
                      'pengguna · master · sistem · backup',
                  dariNav: true,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) => const KlapperPlaceholderScreen(
          destinasi: 'Impor',
          rujukan: 'ux.md §5.2 wizard lima langkah',
        ),
      ),
      GoRoute(
        path: '/temuan',
        builder: (context, state) => const KlapperPlaceholderScreen(
          destinasi: 'Temuan',
          rujukan: 'ux.md §5.2 daftar perbaikan per filter',
        ),
      ),
      GoRoute(
        path: '/laporan',
        builder: (context, state) => const KlapperPlaceholderScreen(
          destinasi: 'Laporan',
          rujukan: 'ux.md §5 dashboard, rekap mutasi, kelengkapan',
        ),
      ),
      GoRoute(
        path: '/audit',
        builder: (context, state) => const KlapperPlaceholderScreen(
          destinasi: 'Audit',
          rujukan: 'ux.md §7.3 penelusuran append-only',
        ),
      ),
      GoRoute(
        path: '/verifikasi/:token',
        builder: (context, state) => KlapperPlaceholderScreen(
          destinasi: 'Verifikasi ${state.pathParameters['token']}',
          rujukan: 'ux.md §6.8 halaman publik tanpa akun',
        ),
      ),
    ],
  );
});

/// Enam rute `/siswa/:id/...` dari peta §4.2. Tab "Ringkasan" tidak punya rute
/// sendiri karena ia adalah keadaan awal `/siswa/:id`.
const _tabProfil = <({String path, String destinasi, String rujukan})>[
  (
    path: 'wali',
    destinasi: 'Wali',
    rujukan: 'ux.md §4.3 wali & gate NIK · AC-68 wali dipakai siswa lain',
  ),
  (
    path: 'alamat',
    destinasi: 'Alamat',
    rujukan: 'ux.md §4.3 alamat per periode',
  ),
  (
    path: 'riwayat-kelas',
    destinasi: 'Riwayat Kelas',
    rujukan: 'ux.md §4.3 penempatan per tahun ajaran',
  ),
  (
    path: 'riwayat-status',
    destinasi: 'Riwayat Status',
    rujukan: 'ux.md §4.3 timeline event · §9.2 SUPERSEDED tetap tampil',
  ),
  (
    path: 'atribut',
    destinasi: 'Atribut',
    rujukan: 'ux.md §4.3 nilai per definisi, versi aktif',
  ),
  (
    path: 'perubahan',
    destinasi: 'Perubahan',
    rujukan: 'ux.md §4.3 audit per siswa before/after',
  ),
];

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/sesi.dart';
import '../../../core/peran.dart';
import '../../../design_system/components/klapper_empty_state.dart';
import '../../../design_system/components/klapper_error_state.dart';
import '../../../design_system/components/klapper_skeleton.dart';
import '../../../design_system/patterns/klapper_app_bar.dart';
import '../../../design_system/patterns/klapper_content_bounds.dart';
import '../../../design_system/patterns/klapper_headings.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../persetujuan/data/persetujuan_providers.dart';
import '../../temuan/data/temuan_providers.dart';
import '../../temuan/models/temuan.dart';

/// Dasbor per peran (ux.md §6.1): pekerjaan menunggu di atas; rekap menyusul
/// setelah sumber data dan rumusnya ditetapkan.
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peran = ref.watch(sesiProvider).peran;
    return Scaffold(
      appBar: const KlapperAppBar(title: 'Beranda'),
      body: KlapperContentBounds(
        child: Padding(
          padding: const EdgeInsets.all(KlapperSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KlapperPageHeading(label: 'Beranda'),
              const SizedBox(height: KlapperSpacing.s16),
              if (peran == Peran.superAdmin)
                _AntreanPersetujuan()
              else if (peran == Peran.operatorTu)
                _TemuanTinggi()
              else
                const _Ringkasan(
                  judul: 'Daftar siswa',
                  jumlah: 0,
                  rute: '/siswa',
                  kosong: false,
                  kosongTitle: '',
                  kosongDescription: '',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AntreanPersetujuan extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(antreanPersetujuanProvider)
      .when(
        loading: () => const KlapperSkeleton(lines: 3),
        error: (_, _) => KlapperErrorState(
          headline: 'Antrean persetujuan gagal dimuat',
          detail: 'Periksa koneksi lalu coba ulang.',
          onRetry: () => ref.invalidate(antreanPersetujuanProvider),
        ),
        data: (items) => _Ringkasan(
          judul: 'Persetujuan',
          jumlah: items.length,
          rute: '/persetujuan',
          kosong: items.isEmpty,
          kosongTitle: 'Antrean bersih',
          kosongDescription: 'Tidak ada pengajuan menunggu keputusan Anda.',
        ),
      );
}

class _TemuanTinggi extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(
        daftarTemuanProvider(
          const FilterTemuan(prioritas: PrioritasTemuan.tinggi),
        ),
      )
      .when(
        loading: () => const KlapperSkeleton(lines: 3),
        error: (_, _) => KlapperErrorState(
          headline: 'Daftar temuan gagal dimuat',
          detail: 'Periksa koneksi lalu coba ulang.',
          onRetry: () => ref.invalidate(daftarTemuanProvider),
        ),
        data: (items) {
          final terbuka = items
              .where((temuan) => temuan.status == StatusTemuan.terbuka)
              .length;
          return _Ringkasan(
            judul: 'Temuan TINGGI',
            jumlah: terbuka,
            rute: '/temuan',
            kosong: terbuka == 0,
            kosongTitle: 'Tidak ada temuan data',
            kosongDescription: 'Semua data siswa lengkap untuk angkatan ini.',
          );
        },
      );
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({
    required this.judul,
    required this.jumlah,
    required this.rute,
    required this.kosong,
    required this.kosongTitle,
    required this.kosongDescription,
  });

  final String judul;
  final int jumlah;
  final String rute;
  final bool kosong;
  final String kosongTitle;
  final String kosongDescription;

  @override
  Widget build(BuildContext context) => kosong
      ? KlapperEmptyState(
          icon: Icons.inbox_outlined,
          title: kosongTitle,
          description: kosongDescription,
        )
      : Card(
          child: ListTile(
            title: Text(judul),
            subtitle: Text('$jumlah'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => context.go(rute),
          ),
        );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../design_system/components/klapper_button.dart';
import '../../../design_system/components/klapper_controls.dart';
import '../../../design_system/components/klapper_empty_state.dart';
import '../../../design_system/components/klapper_error_state.dart';
import '../../../design_system/components/klapper_list_row.dart';
import '../../../design_system/components/klapper_skeleton.dart';
import '../../../design_system/components/klapper_status_map.dart';
import '../../../design_system/patterns/klapper_app_bar.dart';
import '../../../design_system/patterns/klapper_content_bounds.dart';
import '../../../design_system/tokens/spacing.dart';
import '../data/siswa_providers.dart';
import '../models/siswa.dart';

/// §4.2 `/siswa` — tujuan nav "Cari" (§12). Ini **daftar** siswa tempat
/// pencarian menempel (§6.2), bukan halaman hasil saja: tanpa kueri yang tampil
/// adalah seluruh siswa yang boleh tampil. Chip filter lanjutan belum ada, dan
/// itu celah terpisah (pilot-audit B16), bukan bagian yang diam-diam
/// dihilangkan.
class CariSiswaScreen extends ConsumerStatefulWidget {
  const CariSiswaScreen({super.key});

  @override
  ConsumerState<CariSiswaScreen> createState() => _CariSiswaScreenState();
}

class _CariSiswaScreenState extends ConsumerState<CariSiswaScreen> {
  final _kolom = TextEditingController();

  @override
  void dispose() {
    _kolom.dispose();
    super.dispose();
  }

  void _hapusKueri() {
    _kolom.clear();
    ref.read(siswaKueriProvider.notifier).kosongkan();
  }

  @override
  Widget build(BuildContext context) {
    final kueri = ref.watch(siswaKueriProvider);

    return Scaffold(
      // Judulnya nama tujuan dari §12, bukan nama rute atau nama folder.
      appBar: const KlapperAppBar(title: 'Cari'),
      body: KlapperContentBounds(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(KlapperSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KlapperSearch(
                    label: 'Cari nama, NIS, NISN',
                    // Tinggi field terkunci §6 dan maxLines 1, jadi hint apa
                    // pun yang lebih panjang dari label akan terpotong pada
                    // 2,0× (§11 melarang). §5.11 hanya mendaftar string
                    // label — hint dibiarkan kosong, bukan dikarang.
                    hint: '',
                    controller: _kolom,
                    onChanged: (v) =>
                        ref.read(siswaKueriProvider.notifier).ketik(v),
                    // Enter tidak menunggu debounce: yang diminta sudah
                    // selesai diketik.
                    onSubmitted: (v) =>
                        ref.read(siswaKueriProvider.notifier).kirim(v),
                  ),
                  // §5.11: keterangan ini tampil SEBELUM mengetik, bukan
                  // sesudah — kalimatnya dipindah apa adanya dari dokumen.
                  Padding(
                    padding: const EdgeInsets.only(top: KlapperSpacing.s8),
                    child: Text(
                      'Pencarian dengan NIK dibatasi peran dan dicatat di '
                      'audit.',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _hasil(context, kueri)),
          ],
        ),
      ),
    );
  }

  Widget _hasil(BuildContext context, String kueri) {
    final daftar = ref.watch(siswaDaftarProvider);
    final mencari = kueri.trim().isNotEmpty;

    return switch (daftar) {
      // Dua empty state §10 untuk satu layar, dibedakan oleh ada-tidaknya
      // kueri — keduanya copy kanonik baris "Daftar siswa", bukan karangan.
      AsyncData(:final value) when value.isEmpty && mencari =>
        KlapperEmptyState(
          icon: Icons.person_search_outlined,
          title: 'Tidak ada siswa yang cocok',
          description: 'Coba ubah kata kunci atau hapus filter.',
          action: KlapperButton(label: 'Hapus filter', onPressed: _hapusKueri),
        ),
      AsyncData(:final value) when value.isEmpty => KlapperEmptyState(
        icon: Icons.people_outline,
        title: 'Belum ada siswa terdaftar',
        description: 'Tambahkan siswa pertama untuk memulai.',
        action: KlapperButton(
          label: 'Tambah siswa',
          onPressed: () => context.push('/siswa/baru'),
        ),
      ),
      AsyncData(:final value) => _daftar(context, value),
      // Daftar lama tetap tampil sambil hasil baru dihitung (§13: "filter
      // lanjutan tidak mengosongkan daftar saat menghitung"), jadi pengguna
      // tidak pernah melihat layar kosong karena jemarinya sendiri.
      AsyncLoading(hasValue: true) => _daftar(context, daftar.value!),
      AsyncLoading() => const _RangkaDaftar(),
      AsyncError() => KlapperErrorState(
        headline: 'Data siswa gagal dimuat',
        detail: 'periksa koneksi',
        onRetry: () => ref.invalidate(siswaDaftarProvider),
        statusCode: '500 READ_FAILED',
      ),
    };
  }

  /// Anatomi baris dari DESIGN.md §11 (transformasi tabel → daftar < 600dp),
  /// kolomnya dari ux.md §6.2: baris 1 NIS (mono) + Nama (+ alias bila
  /// berbeda), baris 2 Rombel + badge Status, Terverifikasi jadi ikon tunggal
  /// di trailing. NISN sengaja tidak tampil: ia kolom yang DICARI (§5.11),
  /// bukan kolom yang DIDAFTARKAN (§6.2).
  Widget _daftar(BuildContext context, List<Siswa> hasil) {
    final theme = Theme.of(context);

    return ListView.builder(
      itemCount: hasil.length,
      itemBuilder: (context, i) {
        final s = hasil[i];
        final alias = s.alias;
        return KlapperListRow(
          title: Row(
            children: [
              // Kolom kunci: mono, tanpa ellipsis, tidak pernah terpotong
              // (§10 + DESIGN.md §11).
              Text(s.nis, style: theme.textTheme.labelLarge),
              const SizedBox(width: KlapperSpacing.s8),
              Expanded(
                child: Text(
                  alias == null || alias.isEmpty || alias == s.nama
                      ? s.nama
                      : '${s.nama} ($alias)',
                ),
              ),
            ],
          ),
          subtitle: Row(
            children: [
              if (s.rombelKini != null)
                Flexible(child: Text('${s.rombelKini}'))
              else
                const SizedBox.shrink(),
              const SizedBox(width: KlapperSpacing.s8),
              s.status.badge(),
            ],
          ),
          trailing: s.terverifikasi
              ? const Icon(Icons.check, semanticLabel: 'Terverifikasi')
              : null,
          onTap: () => context.push('/siswa/${s.id}'),
        );
      },
    );
  }
}

/// §10: loading daftar = skeleton yang meniru geometri baris, tanpa spinner.
class _RangkaDaftar extends StatelessWidget {
  const _RangkaDaftar();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (var i = 0; i < 6; i++)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: KlapperSpacing.s16),
            child: KlapperSkeleton(
              height: KlapperSpacing.listRowHeight - KlapperSpacing.s8,
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/sesi.dart';
import '../../../core/peran.dart';
import '../../../core/tanggal.dart';
import '../../../design_system/components/klapper_button.dart';
import '../../../design_system/components/klapper_empty_state.dart';
import '../../../design_system/components/klapper_error_state.dart';
import '../../../design_system/components/klapper_input.dart';
import '../../../design_system/components/klapper_masked_field.dart';
import '../../../design_system/components/klapper_skeleton.dart';
import '../../../design_system/components/klapper_status_map.dart';
import '../../../design_system/patterns/klapper_app_bar.dart';
import '../../../design_system/patterns/klapper_content_bounds.dart';
import '../../../design_system/patterns/klapper_headings.dart';
import '../../../design_system/tokens/motion.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../klapper/models/klapper.dart' show JalurVersiKlapper;
import '../../siswa/data/siswa_providers.dart';
import '../data/persetujuan_providers.dart';
import '../models/pengajuan.dart';

/// §4.2 `/persetujuan` — tujuan nav "Persetujuan" (§12) dan tempat kerja
/// SUPER_ADMIN (§6.6): dua bagian daftar, kelompok di satu kartu dengan nomor
/// SK + tanggal + jumlah event, dan satu jempol untuk keputusan — tidak ada
/// dialog bertingkat, alasan wajib tetap menempel di kartu yang sama.
class AntreanPersetujuanScreen extends ConsumerStatefulWidget {
  const AntreanPersetujuanScreen({super.key});

  @override
  ConsumerState<AntreanPersetujuanScreen> createState() =>
      _AntreanPersetujuanScreenState();
}

/// Satu butir antrean = satu keputusan. Anggota kelompok dan pengajuan tunggal
/// memakai tipe yang sama karena perlakuan layarnya sama (kartu, aksi, guard);
/// yang berbeda hanya isinya.
final class _Butir {
  const _Butir({required this.jenis, required this.anggota, this.kelompok});

  final JenisObjekPersetujuan jenis;

  /// Pengajuan dalam butir ini yang masih menunggu. Yang sudah diputuskan tidak
  /// ada di antrean, tetapi keputusan atas kelompok tetap menjangkau seluruh
  /// anggotanya — itu dikerjakan repository, bukan layar (§5.5 langkah 3).
  final List<Pengajuan> anggota;
  final KelompokPersetujuan? kelompok;

  bool get berkelompok => kelompok != null;

  String get id => berkelompok ? kelompok!.id : anggota.single.id;

  /// §6.6 tidak mendaftar urutan antrean, jadi urutan repository yang dipakai
  /// (§5.5: yang paling lama menunggu tampil lebih dulu): waktu pengajuan
  /// paling awal dalam butir ini.
  DateTime get waktu => anggota
      .map((p) => p.diajukanPada)
      .reduce((a, b) => a.isBefore(b) ? a : b);

  /// AC-03 + §5.9: guardnya ditanya ke model, tidak diulang di layar.
  PenolakanPenyetuju? halangan({required String aktor, required Peran peran}) {
    for (final p in anggota) {
      final tolak = p.penolakanUntuk(aktor: aktor, peran: peran);
      if (tolak != null) return tolak;
    }
    return null;
  }
}

/// Hanya [PenolakanPenyetuju.pembuatSendiri] yang punya kalimat di dokumen
/// (§5.5, dikutip apa adanya). Tiga lainnya butuh copy produk dan tercatat
/// sebagai celah (pilot-audit B18) — bukan sesuatu yang boleh dikarang layar.
String? _kalimatHalangan(PenolakanPenyetuju halangan) => switch (halangan) {
  PenolakanPenyetuju.pembuatSendiri =>
    'Anda pembuat pengajuan ini; penyetuju harus SUPER_ADMIN lain',
  PenolakanPenyetuju.sudahSelesai ||
  PenolakanPenyetuju.bukanSuperAdmin ||
  PenolakanPenyetuju.catatanWajib => null,
};

String _judulJenis(JenisObjekPersetujuan jenis) => switch (jenis) {
  // Dua nama bagian §6.6 dipakai apa adanya; kenaikan kelas massal punya
  // kelompoknya sendiri (AC-45) dan menamai kartunya dengan istilah §5.10.
  JenisObjekPersetujuan.status => 'Event status/mutasi',
  JenisObjekPersetujuan.klapper => 'Klapper',
  JenisObjekPersetujuan.kenaikan => 'Kenaikan kelas massal',
};

/// Nama jalur §5.3/§5.4 — kata dokumen, bukan istilah baru.
String _namaJalur(JalurVersiKlapper jalur) => switch (jalur) {
  JalurVersiKlapper.baru => 'Baru',
  JalurVersiKlapper.koreksi => 'Koreksi',
  JalurVersiKlapper.suplemen => 'Suplemen',
};

class _AntreanPersetujuanScreenState
    extends ConsumerState<AntreanPersetujuanScreen> {
  /// Satu kolom catatan untuk seluruh kartu: yang bisa dibuka hanya satu
  /// penolakan pada satu waktu, dan §12 menuntutnya menempel di kartu — bukan
  /// di dialog yang bisa menampung state lebih banyak.
  final _catatan = TextEditingController();
  String? _menolak;
  bool _mengirim = false;

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  void _bacaUlang() {
    ref.invalidate(antreanPersetujuanProvider);
    ref.invalidate(kelompokPersetujuanProvider);
  }

  void _bukaTolak(_Butir butir) => setState(() {
    _menolak = butir.id;
    _catatan.clear();
  });

  void _tutupTolak() {
    _catatan.clear();
    if (_menolak != null) setState(() => _menolak = null);
  }

  Future<void> _kirim(_Butir butir, JenisKeputusan jenis) async {
    setState(() => _mengirim = true);
    final aksi = ref.read(persetujuanAksiProvider.notifier);
    final catatan = jenis == JenisKeputusan.tolak ? _catatan.text.trim() : null;
    try {
      final kelompok = butir.kelompok;
      if (kelompok != null) {
        await aksi.putuskanKelompok(
          kelompokId: kelompok.id,
          jenis: jenis,
          catatan: catatan,
        );
      } else {
        await aksi.putuskan(
          pengajuanId: butir.id,
          jenis: jenis,
          catatan: catatan,
        );
      }
      _tutupTolak();
    } on PenyetujuanDitolak catch (gagal) {
      // §5.5: penolakan guard tidak pernah boleh hilang tanpa suara. Yang
      // punya kalimat menampilkannya; yang tidak (B18) membuat antrean dibaca
      // ulang supaya yang tampil adalah keadaan sebenarnya, bukan tebakan.
      final kalimat = _kalimatHalangan(gagal.penolakan);
      if (kalimat == null) {
        _bacaUlang();
      } else {
        _tampilkan(kalimat);
      }
    } catch (_) {
      // Kegagalan tulis lain (baca galat, 409): antrean dibaca ulang, dan kalau
      // memang tidak bisa dibaca lagi keadaan galat layar yang tampil.
      _bacaUlang();
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  void _tampilkan(String kalimat) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(kalimat), duration: KlapperMotion.toast),
      );
  }

  @override
  Widget build(BuildContext context) {
    final antrean = ref.watch(antreanPersetujuanProvider);
    final kelompok = ref.watch(kelompokPersetujuanProvider);
    final sesi = ref.watch(sesiProvider);

    return Scaffold(
      // Nama tujuan dari §12, bukan nama rute.
      appBar: const KlapperAppBar(title: 'Persetujuan'),
      body: KlapperContentBounds(child: _isi(context, antrean, kelompok, sesi)),
    );
  }

  Widget _isi(
    BuildContext context,
    AsyncValue<List<Pengajuan>> antrean,
    AsyncValue<List<KelompokPersetujuan>> kelompok,
    Sesi sesi,
  ) {
    // Dua bacaan untuk satu layar: kegagalan salah satunya adalah kegagalan
    // antrean, bukan sebagian daftar yang hilang diam-diam.
    if (antrean.hasError || kelompok.hasError) {
      return KlapperErrorState(
        headline: 'Antrean persetujuan gagal dimuat',
        detail: 'periksa koneksi',
        onRetry: _bacaUlang,
        statusCode: '500 READ_FAILED',
      );
    }
    if (!antrean.hasValue || !kelompok.hasValue) return const _RangkaAntrean();

    final butir = _butir(antrean.requireValue, kelompok.requireValue);
    if (butir.isEmpty) return const _AntreanKosong();
    return _daftar(context, butir, sesi);
  }

  /// Kelompok yang masih punya anggota menunggu menjadi satu kartu; pengajuan
  /// di dalamnya tidak pernah muncul dua kali — satu SK satu keputusan (AC-22).
  static List<_Butir> _butir(
    List<Pengajuan> menunggu,
    List<KelompokPersetujuan> semuaKelompok,
  ) {
    final byId = {for (final p in menunggu) p.id: p};
    final hasil = <_Butir>[];
    final dalamKelompok = <String>{};
    for (final k in semuaKelompok) {
      final anggota = [
        for (final id in k.anggotaId) byId[id],
      ].nonNulls.toList();
      if (anggota.isEmpty) continue;
      dalamKelompok.addAll(k.anggotaId);
      hasil.add(_Butir(jenis: k.jenis, anggota: anggota, kelompok: k));
    }
    for (final p in menunggu) {
      if (dalamKelompok.contains(p.id)) continue;
      hasil.add(_Butir(jenis: p.jenis, anggota: [p]));
    }
    return hasil..sort((a, b) => a.waktu.compareTo(b.waktu));
  }

  Widget _daftar(BuildContext context, List<_Butir> butir, Sesi sesi) {
    final status = [
      for (final b in butir)
        if (b.jenis != JenisObjekPersetujuan.klapper) b,
    ];
    final klapper = [
      for (final b in butir)
        if (b.jenis == JenisObjekPersetujuan.klapper) b,
    ];

    return ListView(
      children: [
        // §6.6 mendaftar dua bagian. Kenaikan kelas massal bukan keduanya — ia
        // ikut bagian pertama karena yang diputuskan juga perubahan record
        // siswa, dan kartunya menamai dirinya sendiri (AC-45).
        if (status.isNotEmpty)
          ..._bagian(context, 'Event status/mutasi', status, sesi),
        if (klapper.isNotEmpty) ..._bagian(context, 'Klapper', klapper, sesi),
        const SizedBox(height: KlapperSpacing.s16),
      ],
    );
  }

  List<Widget> _bagian(
    BuildContext context,
    String judul,
    List<_Butir> butir,
    Sesi sesi,
  ) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(
        KlapperSpacing.s16,
        KlapperSpacing.s16,
        KlapperSpacing.s16,
        KlapperSpacing.s8,
      ),
      child: KlapperSectionHeading(label: judul),
    ),
    for (final b in butir)
      Padding(
        padding: const EdgeInsets.fromLTRB(
          KlapperSpacing.s16,
          0,
          KlapperSpacing.s16,
          KlapperSpacing.s16,
        ),
        child: _kartu(context, b, sesi),
      ),
  ];

  Widget _kartu(BuildContext context, _Butir butir, Sesi sesi) {
    // §4.1: aksi yang tidak boleh dipakai peran ini tidak dirender — bukan
    // dirender lalu ditolak.
    final boleh = sesi.peran.bolehMenyetujui;
    final halangan = boleh
        ? butir.halangan(aktor: sesi.aktor, peran: sesi.peran)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(KlapperSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ..._isiKartu(context, butir),
            if (boleh) ..._aksi(butir, halangan),
          ],
        ),
      ),
    );
  }

  List<Widget> _isiKartu(BuildContext context, _Butir butir) {
    final kelompok = butir.kelompok;
    if (kelompok != null) {
      return [
        KlapperSectionHeading(label: _judulJenis(kelompok.jenis)),
        const SizedBox(height: KlapperSpacing.s8),
        // Tiga hal yang didaftar §6.6 untuk kartu kelompok — dan hanya itu:
        // daftar anggotanya adalah isi pengajuan masing-masing, bukan kartu.
        KlapperDetailField(
          label: 'Nomor SK',
          value: kelompok.nomorSk,
          mono: true,
        ),
        KlapperDetailField(
          label: 'Tanggal',
          value: tanggalIndonesia(kelompok.tanggal),
        ),
        KlapperDetailField(label: 'Event', value: '${kelompok.jumlah}'),
      ];
    }

    final pengajuan = butir.anggota.single;
    return switch (pengajuan) {
      final PengajuanStatus e => [
        _BarisSiswa(siswaId: e.siswaId),
        _Transisi(dari: e.dari, ke: e.ke),
        const SizedBox(height: KlapperSpacing.s8),
        KlapperDetailField(
          label: 'Tanggal efektif',
          value: tanggalIndonesia(e.tanggalEfektif),
        ),
        KlapperDetailField(label: 'Alasan', value: e.alasan),
        if (e.nomorDokumen != null)
          KlapperDetailField(
            label: 'Nomor dokumen',
            value: e.nomorDokumen!,
            mono: true,
          ),
      ],
      final PengajuanKlapper k => [
        const KlapperSectionHeading(label: 'Pengesahan klapper'),
        const SizedBox(height: KlapperSpacing.s8),
        KlapperDetailField(label: 'Angkatan', value: k.angkatan, mono: true),
        KlapperDetailField(label: 'Jalur', value: _namaJalur(k.jalur)),
      ],
      final PengajuanKenaikan n => [
        const KlapperSectionHeading(label: 'Kenaikan kelas massal'),
        const SizedBox(height: KlapperSpacing.s8),
        KlapperDetailField(
          label: 'Tahun ajaran',
          value: 'TA ${n.dariTahunAjaran.label} → TA ${n.keTahunAjaran.label}',
        ),
        KlapperDetailField(label: 'Event', value: '${n.anggota.length}'),
      ],
    };
  }

  List<Widget> _aksi(_Butir butir, PenolakanPenyetuju? halangan) {
    if (halangan != null) {
      final kalimat = _kalimatHalangan(halangan);
      if (kalimat == null) return const [];
      return [
        const SizedBox(height: KlapperSpacing.s12),
        // §5.5 + §18 butir 6: tanpa tombol setujui, dengan alasannya.
        Text(kalimat),
      ];
    }

    return [
      const SizedBox(height: KlapperSpacing.s16),
      if (_menolak == butir.id)
        _panelTolak(butir)
      else
        Wrap(
          spacing: KlapperSpacing.s8,
          runSpacing: KlapperSpacing.s8,
          children: [
            KlapperButton(
              // §6.6 mendaftar "Setujui kelompok"; untuk satu pengajuan
              // kata kerjanya diambil dari §5.9 ("menyetujui") — bukan
              // label baru (§15: tombol memakai kata kerja).
              label: butir.berkelompok ? 'Setujui kelompok' : 'Setujui',
              busy: _mengirim,
              onPressed: () => _kirim(butir, JenisKeputusan.setuju),
            ),
            KlapperButton(
              label: 'Tolak dengan catatan',
              variant: KlapperButtonVariant.secondary,
              onPressed: _mengirim ? null : () => _bukaTolak(butir),
            ),
          ],
        ),
    ];
  }

  /// Alasan menempel di kartu yang sama (§12) — tidak ada sheet, tidak ada
  /// dialog, tidak ada tingkat kedua.
  Widget _panelTolak(_Butir butir) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      KlapperTextarea(
        // §5.5/§6.6: menolak selalu "dengan catatan".
        label: 'Catatan',
        controller: _catatan,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: KlapperSpacing.s8),
      Wrap(
        spacing: KlapperSpacing.s8,
        runSpacing: KlapperSpacing.s8,
        children: [
          KlapperButton(
            label: 'Tolak dengan catatan',
            variant: KlapperButtonVariant.danger,
            busy: _mengirim,
            // Aturan `KeputusanPersetujuan.catatanLengkap` ditegakkan sebelum
            // dikirim: penolakan tanpa alasan tidak pernah jadi keputusan.
            onPressed: _catatan.text.trim().isEmpty || _mengirim
                ? null
                : () => _kirim(butir, JenisKeputusan.tolak),
          ),
          KlapperButton(
            label: 'Batal',
            variant: KlapperButtonVariant.ghost,
            onPressed: _mengirim ? null : _tutupTolak,
          ),
        ],
      ),
    ],
  );
}

/// Nama + NIS pemilik event. §6.6 tidak mendaftar kolom kartu, tetapi AC-03
/// dan §5.9 menuntut keputusan diambil atas orang yang benar — jadi identitas
/// itu dibaca lewat provider profil yang sudah ada, bukan lewat aturan baru.
class _BarisSiswa extends ConsumerWidget {
  const _BarisSiswa({required this.siswaId});

  final String siswaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final siswa = ref.watch(siswaDetailProvider(siswaId)).value;
    if (siswa == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: KlapperSpacing.s8),
      child: Row(
        children: [
          Text(siswa.nis, style: theme.textTheme.labelLarge),
          const SizedBox(width: KlapperSpacing.s8),
          Expanded(child: Text(siswa.nama)),
        ],
      ),
    );
  }
}

class _Transisi extends StatelessWidget {
  const _Transisi({required this.dari, required this.ke});

  final SiswaStatus dari;
  final SiswaStatus ke;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(child: dari.badge()),
      // Konektor visual saja: kedua badge sudah membawa kalimatnya masing-
      // masing (§15), jadi pembaca layar tidak butuh teks tambahan.
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: KlapperSpacing.s8),
        child: ExcludeSemantics(
          child: Icon(Icons.arrow_forward, size: KlapperSpacing.s16),
        ),
      ),
      Flexible(child: ke.badge()),
    ],
  );
}

/// §10: loading = rangka yang meniru geometri kartu, tanpa spinner.
class _RangkaAntrean extends StatelessWidget {
  const _RangkaAntrean();

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 0; i < 3; i++)
        const Padding(
          padding: EdgeInsets.fromLTRB(
            KlapperSpacing.s16,
            KlapperSpacing.s16,
            KlapperSpacing.s16,
            0,
          ),
          child: Card(child: KlapperSkeleton(lines: 4)),
        ),
    ],
  );
}

/// §10 baris "Persetujuan": copy kanonik, tanpa aksi.
class _AntreanKosong extends StatelessWidget {
  const _AntreanKosong();

  @override
  Widget build(BuildContext context) => const KlapperEmptyState(
    icon: Icons.done_all,
    title: 'Antrean bersih',
    description: 'Tidak ada pengajuan menunggu keputusan Anda.',
  );
}

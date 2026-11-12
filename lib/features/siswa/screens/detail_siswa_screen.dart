import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/keadaan_uji.dart';
import '../../../app/sesi.dart';
import '../../../core/peran.dart';
import '../../../core/tanggal.dart';
import '../../../design_system/components/klapper_button.dart';
import '../../../design_system/components/klapper_dialog.dart';
import '../../../design_system/components/klapper_empty_state.dart';
import '../../../design_system/components/klapper_error_state.dart';
import '../../../design_system/components/klapper_list_row.dart';
import '../../../design_system/components/klapper_masked_field.dart';
import '../../../design_system/components/klapper_sheet.dart';
import '../../../design_system/components/klapper_skeleton.dart';
import '../../../design_system/components/klapper_status_map.dart';
import '../../../design_system/patterns/klapper_content_bounds.dart';
import '../../../design_system/patterns/klapper_headings.dart';
import '../../../design_system/patterns/klapper_tabs.dart';
import '../../../design_system/tokens/motion.dart';
import '../../../design_system/tokens/palette.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/responsive.dart';
import '../../../design_system/tokens/spacing.dart';
import '../data/siswa_providers.dart';
import '../models/siswa.dart';

/// Layar pilot Fase 0 — UX.md §4.3, §6.3, §9; DESIGN.md §5, §8, §9, §11.
///
/// Alur yang disentuh: reveal sensitif (§7.4), pengajuan ubah status (§5.9),
/// empat keadaan layar, peran menentukan slot field (§11.1),
/// event SUPERSEDED tetap tampil (§9.2).
class DetailSiswaScreen extends ConsumerStatefulWidget {
  const DetailSiswaScreen({super.key, required this.siswaId});

  final String siswaId;

  @override
  ConsumerState<DetailSiswaScreen> createState() => _DetailSiswaScreenState();
}

class _DetailSiswaScreenState extends ConsumerState<DetailSiswaScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final peran = ref.watch(sesiProvider).peran;

    return Scaffold(
      // Tab §7 lewat pola komponen; app bar masih `AppBar` polos karena layar
      // ini tidak punya judul — `KlapperAppBar` menuntut satu, dan menamai
      // tanpa dasar adalah mengarang copy (§10).
      appBar: AppBar(
        bottom: KlapperTabs(
          controller: _tabs,
          labels: const ['Ringkasan', 'Riwayat Status'],
        ),
        actions: [
          PopupMenuButton<Peran>(
            tooltip: 'Ganti peran (uji)',
            icon: const Icon(Icons.people_outline),
            initialValue: peran,
            onSelected: (p) => ref.read(sesiProvider.notifier).gantiPeran(p),
            itemBuilder: (_) => [
              for (final p in Peran.values)
                PopupMenuItem(value: p, child: Text(p.label)),
            ],
          ),
          // Empat keadaan ux.md §14 dipaksa lewat provider, bukan lewat
          // repository — lihat lib/app/keadaan_uji.dart.
          PopupMenuButton<KeadaanPaksa>(
            tooltip: 'Keadaan uji',
            icon: const Icon(Icons.bug_report_outlined),
            initialValue: ref.watch(keadaanPaksaProvider),
            onSelected: (k) => ref.read(keadaanPaksaProvider.notifier).pilih(k),
            itemBuilder: (_) => const [
              PopupMenuItem(value: KeadaanPaksa.muat, child: Text('Loading')),
              PopupMenuItem(value: KeadaanPaksa.data, child: Text('Data')),
              PopupMenuItem(value: KeadaanPaksa.kosong, child: Text('Empty')),
              PopupMenuItem(value: KeadaanPaksa.galat, child: Text('Error')),
            ],
          ),
        ],
      ),
      body: _body(ref.watch(siswaDetailProvider(widget.siswaId)), peran),
    );
  }

  Widget _body(AsyncValue<Siswa?> rekaman, Peran peran) {
    // Cabang dituntut `switch` atas AsyncValue, bukan `.when`: compiler yang
    // menolak kalau ada keadaan terlewat (CONTRIBUTING "State management").
    return switch (rekaman) {
      AsyncLoading() => const _LoadingDetail(),
      AsyncError() => KlapperErrorState(
        headline: 'Data siswa gagal dimuat',
        detail:
            'Permintaan terakhir ke server tidak selesai. Periksa '
            'koneksi, lalu muat ulang layar ini.',
        onRetry: () => ref.invalidate(siswaDetailProvider(widget.siswaId)),
        statusCode: '500 READ_FAILED',
      ),
      AsyncData(:final value) =>
        value == null
            ? KlapperEmptyState(
                title: 'Siswa tidak ditemukan',
                description:
                    'Periksa kembali NIS atau nama pada pencarian — '
                    'catatan mungkin sudah diarsipkan atau dianonimkan.',
                icon: Icons.person_search_outlined,
                action: KlapperButton(
                  label: 'Kembali ke pencarian',
                  variant: KlapperButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              )
            : _isi(value, peran),
    };
  }

  Widget _isi(Siswa siswa, Peran peran) {
    return TabBarView(
      controller: _tabs,
      children: [
        KlapperContentBounds(
          child: _RingkasanTab(siswa: siswa, peran: peran),
        ),
        KlapperContentBounds(child: _RiwayatTab(siswa: siswa)),
      ],
    );
  }
}

class _LoadingDetail extends StatelessWidget {
  const _LoadingDetail();

  @override
  Widget build(BuildContext context) {
    // Skeleton meniru geometri baris asli — tanpa spinner (DESIGN.md §6).
    return ListView(
      padding: const EdgeInsets.all(KlapperSpacing.s16),
      children: const [
        KlapperSkeleton(height: KlapperSpacing.skeletonHeaderHeight),
        SizedBox(height: KlapperSpacing.s16),
        KlapperSkeleton(lines: 6),
      ],
    );
  }
}

class _RingkasanTab extends ConsumerWidget {
  const _RingkasanTab({required this.siswa, required this.peran});

  final Siswa siswa;
  final Peran peran;

  /// AC-69: reveal = peristiwa, dan setiap peristiwa dicatat sekali.
  void _catatBaca(WidgetRef ref, String field) => ref
      .read(auditBacaAksiProvider.notifier)
      .catat(siswaId: siswa.id, field: field, aktor: peran.label);

  bool get _statusFinal => switch (siswa.status) {
    SiswaStatus.lulus ||
    SiswaStatus.pindahKeluar ||
    SiswaStatus.mengundurkanDiri ||
    SiswaStatus.dikeluarkan ||
    SiswaStatus.putusSekolah ||
    SiswaStatus.meninggalDunia => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(KlapperSpacing.s16),
      children: [
        _HeaderSiswa(siswa: siswa),
        const SizedBox(height: KlapperSpacing.s16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KlapperSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const KlapperSectionHeading(label: 'Identitas'),
                const SizedBox(height: KlapperSpacing.s8),
                KlapperDetailField(label: 'NIS', value: siswa.nis, mono: true),
                KlapperDetailField(
                  label: 'NISN',
                  value: siswa.nisn,
                  mono: true,
                ),
                if (peran.dapatMelihatNik && siswa.nik != null)
                  KlapperMaskedField(
                    label: 'NIK',
                    value: siswa.nik!,
                    actor: peran.label,
                    onRevealLogged: () => _catatBaca(ref, 'nik'),
                  ),
                KlapperDetailField(
                  label: 'Tempat, tanggal lahir',
                  value:
                      '${siswa.tempatLahir}, ${tanggalIndonesia(siswa.tanggalLahir)}',
                ),
                KlapperDetailField(
                  label: 'Jenis kelamin',
                  value: siswa.jenisKelamin,
                ),
                const SizedBox(height: KlapperSpacing.s8),
                const KlapperSectionHeading(label: 'Klapper'),
                const SizedBox(height: KlapperSpacing.s8),
                if (siswa.nomorKlapper != null)
                  KlapperDetailField(
                    label: 'Nomor klapper',
                    value:
                        '${siswa.nomorKlapper} '
                        '(angkatan ${siswa.angkatan})',
                    mono: true,
                  )
                else
                  KlapperDetailField(
                    label: 'Nomor klapper',
                    value:
                        'Belum terbit — terbit saat klapper angkatan '
                        '${siswa.angkatan ?? '…'} digenerate',
                  ),
                if (siswa.rombelKini != null)
                  KlapperDetailField(
                    label: 'Rombel kini',
                    value:
                        '${siswa.rombelKini} · TA '
                        '${siswa.tahunAjaranKini}',
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KlapperSpacing.s16),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  KlapperSpacing.s16,
                  KlapperSpacing.s16,
                  KlapperSpacing.s16,
                  0,
                ),
                child: KlapperSectionHeading(label: 'Wali'),
              ),
              for (final w in siswa.wali)
                KlapperListRow(
                  title: Text(w.nama),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${w.hubungan}${w.berbagiDengan > 0 ? ' · wali bersama ${w.berbagiDengan} siswa' : ''}',
                      ),
                      if (w.nik != null && peran.dapatMelihatNik)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: KlapperSpacing.s4,
                          ),
                          child: KlapperMaskedField(
                            label: 'NIK wali',
                            value: w.nik!,
                            actor: peran.label,
                            onRevealLogged: () => _catatBaca(ref, 'wali.nik'),
                          ),
                        ),
                    ],
                  ),
                ),
              if (siswa.wali.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(KlapperSpacing.s16),
                  child: Text(
                    'Belum ada wali tercatat — tambahkan lewat alur tambah siswa (ux.md §5.1 langkah 3).',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: KlapperSpacing.s24),
        KlapperButton(
          label: 'Ajukan perubahan status',
          icon: Icons.edit_outlined,
          expanded: true,
          onPressed: _statusFinal ? null : () => _bukaFormPengajuan(context),
        ),
        if (_statusFinal)
          Padding(
            padding: const EdgeInsets.only(top: KlapperSpacing.s8),
            child: Text(
              'Status final tidak dapat diubah; riwayat permanen.',
              style: theme.textTheme.labelMedium,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: KlapperSpacing.s24),
      ],
    );
  }

  void _bukaFormPengajuan(BuildContext context) {
    Widget form(BuildContext ctx) => _FormPengajuanStatus(siswa: siswa);

    // DESIGN.md §7/§6: sheet untuk ponsel, dialog tengah untuk 600dp ke atas.
    if (!KlapperResponsive.useDialogInsteadOfSheet(context)) {
      showKlapperSheet<void>(
        context,
        title: 'Ajukan perubahan status',
        content: form,
      );
      return;
    }
    showKlapperDialog<void>(
      context,
      dialog: KlapperDialog(
        title: 'Ajukan perubahan status',
        body: SingleChildScrollView(child: Builder(builder: form)),
      ),
    );
  }
}

class _HeaderSiswa extends StatelessWidget {
  const _HeaderSiswa({required this.siswa});

  final Siswa siswa;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KlapperPageHeading(label: siswa.nama),
        if (siswa.alias != null && siswa.alias != siswa.nama) ...[
          const SizedBox(height: KlapperSpacing.micro),
          Text(
            'Dikenal sebagai ${siswa.alias}',
            style: theme.textTheme.labelMedium,
          ),
        ],
        const SizedBox(height: KlapperSpacing.s12),
        Wrap(
          spacing: KlapperSpacing.s8,
          runSpacing: KlapperSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            siswa.status.badge(),
            Text(
              'efektif ${tanggalIndonesia(siswa.statusEfektifSejak)}',
              style: theme.textTheme.labelMedium,
            ),
            if (siswa.terverifikasi)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: KlapperSpacing.s8,
                  vertical: KlapperSpacing.s4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.onSurface,
                    width: KlapperBorders.interactive,
                  ),
                  borderRadius: KlapperRadii.borderRadiusDense,
                ),
                child: Text('TERVERIFIKASI', style: theme.textTheme.labelSmall),
              ),
          ],
        ),
      ],
    );
  }
}

class _FormPengajuanStatus extends ConsumerStatefulWidget {
  const _FormPengajuanStatus({required this.siswa});

  final Siswa siswa;

  @override
  ConsumerState<_FormPengajuanStatus> createState() =>
      _FormPengajuanStatusState();
}

class _FormPengajuanStatusState extends ConsumerState<_FormPengajuanStatus> {
  static const _target = [
    SiswaStatus.cuti,
    SiswaStatus.skorsing,
    SiswaStatus.pindahKeluar,
    SiswaStatus.mengundurkanDiri,
    SiswaStatus.dikeluarkan,
    SiswaStatus.putusSekolah,
    SiswaStatus.meninggalDunia,
  ];

  SiswaStatus? _ke;
  DateTime _tanggal = DateTime.now();
  final _alasan = TextEditingController();
  final _dokumen = TextEditingController();
  String? _alasanError;
  bool _submitting = false;

  @override
  void dispose() {
    _alasan.dispose();
    _dokumen.dispose();
    super.dispose();
  }

  /// UX.md §7.2 — kolom alasan menolak pola NIK (16 digit).
  String? _validasiAlasan(String v) {
    if (v.trim().length < 10) {
      return 'Alasan wajib diisi — minimal satu kalimat yang menjelaskan '
          'mengapa status berubah.';
    }
    if (RegExp(r'\d{16}').hasMatch(v)) {
      return 'Kolom ini tidak menerima data sensitif.';
    }
    return null;
  }

  Future<void> _submit() async {
    final err = _validasiAlasan(_alasan.text);
    if (err != null || _ke == null) {
      setState(() => _alasanError = err ?? 'Pilih status usulan.');
      return;
    }
    setState(() => _submitting = true);
    // Aksi lewat provider: invalidasi rekaman terjadi di satu tempat
    // (CONTRIBUTING "Cara menambah layar" butir 3).
    final event = await ref
        .read(pengajuanStatusAksiProvider.notifier)
        .ajukan(
          siswaId: widget.siswa.id,
          dari: widget.siswa.status,
          ke: _ke!,
          tanggalEfektif: _tanggal,
          alasan: _alasan.text.trim(),
          nomorDokumen: _dokumen.text.trim().isEmpty
              ? null
              : _dokumen.text.trim(),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Diajukan — event #${event.nomor} menunggu persetujuan SUPER_ADMIN. '
          'Status kini belum berubah.',
        ),
        duration: KlapperMotion.toast,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Status usulan', style: theme.textTheme.labelSmall),
        const SizedBox(height: KlapperSpacing.s8),
        Wrap(
          spacing: KlapperSpacing.s8,
          runSpacing: KlapperSpacing.s8,
          children: [
            for (final s in _target)
              ChoiceChip(
                label: Text(s.label),
                selected: _ke == s,
                onSelected: (_) => setState(() {
                  _ke = s;
                  _alasanError = null;
                }),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                selectedColor: theme.colorScheme.primary,
                labelStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: _ke == s
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
                side: BorderSide(
                  width: KlapperBorders.interactive,
                  color: _ke == s
                      ? theme.colorScheme.primary
                      : KlapperPalette.hairline(theme.brightness),
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: KlapperRadii.borderRadiusControl,
                ),
              ),
          ],
        ),
        const SizedBox(height: KlapperSpacing.s16),
        KlapperDetailField(
          label: 'Dari',
          value:
              '${widget.siswa.status.label} · efektif '
              '${tanggalIndonesia(widget.siswa.statusEfektifSejak)}',
        ),
        const SizedBox(height: KlapperSpacing.s8),
        Row(
          children: [
            Expanded(
              child: Text('Tanggal efektif', style: theme.textTheme.labelSmall),
            ),
            Flexible(
              flex: 2,
              child: KlapperButton(
                label: tanggalIndonesia(_tanggal),
                variant: KlapperButtonVariant.ghost,
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _tanggal,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2030),
                  );
                  if (d != null) setState(() => _tanggal = d);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: KlapperSpacing.s8),
        TextField(
          controller: _dokumen,
          decoration: const InputDecoration(
            labelText: 'Nomor dokumen (opsional)',
            hintText: '421.5/…/SMK-2-SGR/…',
          ),
        ),
        const SizedBox(height: KlapperSpacing.s16),
        TextField(
          controller: _alasan,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Alasan perubahan (wajib)',
            errorText: _alasanError,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: KlapperSpacing.s8),
        Text(
          'Permanen: usulan diteruskan ke SUPER_ADMIN dan tidak bisa '
          'Anda setujui sendiri.',
          style: theme.textTheme.labelMedium,
        ),
        const SizedBox(height: KlapperSpacing.s16),
        KlapperButton(
          label: 'Ajukan perubahan status',
          expanded: true,
          busy: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _RiwayatTab extends StatelessWidget {
  const _RiwayatTab({required this.siswa});

  final Siswa siswa;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (siswa.statusRiwayat.isEmpty) {
      return const KlapperEmptyState(
        title: 'Belum ada riwayat status',
        description:
            'Status ditetapkan lewat event, bukan suntingan langsung. Buat '
            'pengajuan dari tab Ringkasan untuk mulai mencatat riwayat.',
        icon: Icons.history,
      );
    }
    // Terbaru di atas — UX.md §9.2.
    final events = [...siswa.statusRiwayat]
      ..sort((a, b) => b.tanggalEfektif.compareTo(a.tanggalEfektif));
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: KlapperSpacing.s8),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: KlapperSpacing.s4),
      itemBuilder: (context, i) {
        final e = events[i];
        final badge = switch (e.keadaan) {
          EventKeadaan.pending => const KlapperStatusBadge(
            label: 'Menunggu',
            glyph: '○',
            level: BadgeLevel.outline,
            hue: KlapperPalette.amber700,
          ),
          EventKeadaan.ditolak => const KlapperStatusBadge(
            label: 'Ditolak',
            glyph: '⊘',
            level: BadgeLevel.outline,
            hue: KlapperPalette.rose700,
          ),
          EventKeadaan.superseded => KlapperStatusBadge(
            label: 'Diperbaiki',
            glyph: '⊘',
            level: BadgeLevel.struck,
            hue: theme.colorScheme.onSurfaceVariant,
          ),
          EventKeadaan.sah => e.status.badge(),
        };
        return KlapperListRow(
          showDivider: false,
          overline: 'Event #${e.nomor} · ${tanggalIndonesia(e.tanggalEfektif)}',
          title: Text(e.status.label),
          subtitle: Text(
            '${e.aktor} — ${e.alasan}'
            '${e.nomorDokumen != null ? ' · dok ${e.nomorDokumen}' : ''}'
            '${e.digantikanOleh != null ? ' · diperbaiki oleh event #${e.digantikanOleh}' : ''}',
          ),
          trailing: badge,
        );
      },
    );
  }
}

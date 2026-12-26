import 'package:flutter/material.dart';

import '../design_system/components/klapper_avatar.dart';
import '../design_system/components/klapper_button.dart';
import '../design_system/components/klapper_choices.dart';
import '../design_system/components/klapper_controls.dart';
import '../design_system/components/klapper_date_field.dart';
import '../design_system/components/klapper_dialog.dart';
import '../design_system/components/klapper_document.dart';
import '../design_system/components/klapper_empty_state.dart';
import '../design_system/components/klapper_error_state.dart';
import '../design_system/components/klapper_field.dart';
import '../design_system/components/klapper_form_error_summary.dart';
import '../design_system/components/klapper_input.dart';
import '../design_system/components/klapper_list_row.dart';
import '../design_system/components/klapper_masked_field.dart';
import '../design_system/components/klapper_metric.dart';
import '../design_system/components/klapper_pagination.dart';
import '../design_system/components/klapper_password_field.dart';
import '../design_system/components/klapper_select.dart';
import '../design_system/components/klapper_sheet.dart';
import '../design_system/components/klapper_skeleton.dart';
import '../design_system/components/klapper_status_map.dart';
import '../design_system/components/klapper_table.dart';
import '../design_system/components/klapper_toast.dart';
import '../design_system/patterns/klapper_app_bar.dart';
import '../design_system/patterns/klapper_bottom_nav.dart';
import '../design_system/patterns/klapper_content_bounds.dart';
import '../design_system/patterns/klapper_form_section.dart';
import '../design_system/patterns/klapper_tabs.dart';
import '../design_system/tokens/spacing.dart';

/// Daftar contoh komponen — SATU sumber untuk galeri dan untuk golden.
///
/// Dulu daftar ini hidup di dalam `_KlapperGalleryState`; dipindah ke sini
/// supaya "masuk galeri" dan "dapat golden" adalah satu tindakan yang sama.
/// Selama daftarnya milik galeri dan tabel golden ditulis tangan, seorang
/// (atau AI) bisa menambah komponen tanpa menambah golden dan tidak ada yang
/// sadar.
///
/// Case yang interaktif dibungkus `KlapperGallery*` di file ini — state-nya
/// milik contoh, bukan milik daftarnya, supaya sebuah case bisa dirender
/// sendirian seperti yang dilakukan golden test.
@immutable
class KlapperGalleryCase {
  const KlapperGalleryCase(this.caption, this.child);

  /// Caption adalah **label pengembang**, bukan copy produk (§10). Ia tidak
  /// pernah sampai ke pengguna: dirender dengan `ExcludeSemantics`.
  final String caption;
  final Widget child;
}

@immutable
class KlapperGallerySection {
  const KlapperGallerySection({
    required this.title,
    required this.cases,
    this.twoUp = false,
  });

  final String title;
  final List<KlapperGalleryCase> cases;

  /// Dua kolom di ≥ 600dp — field sempit tidak tenggelam di lautan putih.
  final bool twoUp;
}

/// Dinamai `final`, bukan `const`: beberapa case memakai `for`, `Builder`, dan
/// `DateTime`. Tiap elemen yang bisa const tetap ditulis const.
final List<KlapperGallerySection> klapperGallerySections = [
  const KlapperGallerySection(
    title: 'Tombol (§6)',
    cases: [
      KlapperGalleryCase(
        'empat varian — tepat satu primary per layar',
        Wrap(
          spacing: KlapperSpacing.s12,
          runSpacing: KlapperSpacing.s8,
          children: [
            KlapperButton(label: 'Simpan'),
            KlapperButton(
              label: 'Batal',
              variant: KlapperButtonVariant.secondary,
            ),
            KlapperButton(label: 'Salin', variant: KlapperButtonVariant.ghost),
            KlapperButton(
              label: 'Hapus draf',
              variant: KlapperButtonVariant.danger,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'nonaktif (onPressed null) dan sibuk',
        Wrap(
          spacing: KlapperSpacing.s12,
          runSpacing: KlapperSpacing.s8,
          children: [
            KlapperButton(label: 'Simpan', onPressed: null),
            KlapperButton(
              label: 'Batal',
              variant: KlapperButtonVariant.secondary,
              onPressed: null,
            ),
            KlapperButton(label: 'Mengirim', busy: true),
          ],
        ),
      ),
      KlapperGalleryCase(
        'ikon dan penuh lebar',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperButton(label: 'Unduh', icon: Icons.download_outlined),
            SizedBox(height: KlapperSpacing.s8),
            KlapperButton(
              label: 'Lanjut',
              expanded: true,
              variant: KlapperButtonVariant.secondary,
            ),
          ],
        ),
      ),
    ],
  ),
  KlapperGallerySection(
    title: 'Badge status (§5, ux.md §9.1)',
    cases: [
      KlapperGalleryCase(
        'sepuluh status — tiga penanda sekaligus (fill + border + glyph)',
        KlapperNoInteractive(
          child: Wrap(
            spacing: KlapperSpacing.s8,
            runSpacing: KlapperSpacing.s8,
            children: [for (final status in SiswaStatus.values) status.badge()],
          ),
        ),
      ),
    ],
  ),
  const KlapperGallerySection(
    title: 'Kontrol teks (§6, §8.1)',
    twoUp: true,
    cases: [
      KlapperGalleryCase(
        'terisi',
        KlapperGalleryInput(label: 'Nama lengkap', initial: 'Siti Aminah'),
      ),
      KlapperGalleryCase(
        'galat — border bicara, pesan di bawah',
        KlapperGalleryInput(
          label: 'Email',
          initial: 'siti@aminah',
          error: 'Format email belum benar',
        ),
      ),
      KlapperGalleryCase(
        'kosong + helper, nilai mono',
        KlapperInput(
          label: 'NISN',
          hint: '10 digit',
          helper: 'Kosongkan bila belum punya',
          mono: true,
        ),
      ),
      KlapperGalleryCase(
        'nonaktif',
        KlapperInput(label: 'Tempat lahir', enabled: false),
      ),
      KlapperGalleryCase(
        'textarea',
        KlapperTextarea(
          label: 'Catatan wali kelas',
          hint: 'Maksimal 400 karakter',
          helper: 'Tidak tercetak di klapper',
        ),
      ),
      KlapperGalleryCase(
        'pencarian terisi — tombol hapus ada',
        KlapperGallerySearch(label: 'Cari siswa', initial: 'Amin'),
      ),
      KlapperGalleryCase(
        'pencarian kosong',
        KlapperSearch(label: 'Cari siswa'),
      ),
      KlapperGalleryCase(
        'kata sandi — tersamar + tombol tampil/sembunyikan',
        KlapperGalleryPassword(label: 'Kata sandi', initial: 'rahasia1'),
      ),
    ],
  ),
  const KlapperGallerySection(
    title: 'Pilihan (§6)',
    cases: [
      KlapperGalleryCase(
        'checkbox: kosong, tercentang + deskripsi, galat, nonaktif',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperGalleryCheckbox(label: 'Termasuk klapper'),
            KlapperGalleryCheckbox(
              label: 'Data sudah diverifikasi',
              initial: true,
              description: 'Diperiksa operator TU, 3 November 2026',
            ),
            KlapperCheckbox(
              label: 'Dokumen pendukung',
              checked: false,
              error: true,
              onChanged: null,
            ),
            KlapperCheckbox(
              label: 'Arsip lama',
              checked: true,
              enabled: false,
              onChanged: null,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'radio: satu grup, satu terpilih',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperRadio<String>(
              label: 'Tahun berjalan',
              value: 'berjalan',
              groupValue: 'berjalan',
              onChanged: _abaikan,
            ),
            KlapperRadio<String>(
              label: 'Arsip',
              value: 'arsip',
              groupValue: 'berjalan',
              onChanged: _abaikan,
            ),
            KlapperRadio<String>(
              label: 'Nonaktif',
              value: 'none',
              groupValue: 'berjalan',
              enabled: false,
              onChanged: _abaikan,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'switch: mati, hidup, nonaktif',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperGallerySwitch(label: 'Kirim ringkasan bulanan'),
            KlapperSwitch(
              label: 'Mode hemat',
              value: true,
              description: 'Berhenti menarik data di latar',
              onChanged: null,
            ),
            KlapperSwitch(
              label: 'Nonaktif',
              value: false,
              enabled: false,
              onChanged: null,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'slider dengan label nilai',
        KlapperGallerySlider(label: 'Ambang kehadiran', initial: 0.6),
      ),
      KlapperGalleryCase(
        'segmented',
        KlapperSegmented<String>(
          label: 'Lingkup daftar',
          options: {
            'kelas': 'Kelas',
            'jurusan': 'Jurusan',
            'sekolah': 'Sekolah',
          },
          value: 'jurusan',
          onChanged: _abaikanString,
        ),
      ),
      KlapperGalleryCase(
        'chip filter: terpilih dengan jumlah, biasa, nonaktif',
        Wrap(
          spacing: KlapperSpacing.s8,
          runSpacing: KlapperSpacing.s8,
          children: [
            KlapperFilterChip(
              label: 'Aktif',
              selected: true,
              count: '18',
              onSelected: _abaikanBool,
            ),
            KlapperFilterChip(
              label: 'Cuti',
              selected: false,
              onSelected: _abaikanBool,
            ),
            KlapperNoInteractive(
              child: KlapperFilterChip(
                label: 'Lulus',
                selected: false,
                onSelected: _abaikanBool,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
  const KlapperGallerySection(
    title: 'Pilih & tanggal (§6, §15)',
    twoUp: true,
    cases: [
      KlapperGalleryCase(
        'select: terpilih, belum memilih, galat, nonaktif',
        Column(
          children: [
            KlapperSelect<String>(
              label: 'Kelas',
              items: [
                KlapperSelectItem(value: '1A', label: '1A'),
                KlapperSelectItem(value: '1B', label: '1B'),
              ],
              value: '1B',
              onChanged: _abaikanString,
            ),
            KlapperSelect<String>(
              label: 'Jurusan',
              items: [KlapperSelectItem(value: 'ipa', label: 'IPA')],
              value: null,
              placeholder: 'Pilih salah satu',
              helper: 'Muncul di klapper',
              onChanged: _abaikanString,
            ),
            KlapperSelect<String>(
              label: 'Wali kelas',
              items: [
                KlapperSelectItem(value: 'rina', label: 'Rina Wulandari'),
              ],
              value: null,
              error: 'Wali kelas wajib diisi',
              onChanged: _abaikanString,
            ),
            KlapperSelect<String>(
              label: 'Angkatan',
              items: [KlapperSelectItem(value: '2026', label: '2026')],
              value: '2026',
              enabled: false,
              onChanged: _abaikanString,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'tanggal terisi (dd MMMM yyyy, mono tabular) dan kosong',
        Column(
          children: [
            KlapperGalleryDateField(
              label: 'Tanggal masuk',
              year: 2026,
              month: 7,
              day: 13,
            ),
            KlapperDateField(
              label: 'Tanggal lahir',
              value: null,
              helper: 'Ambil dari akta kelahiran',
              onChanged: _abaikanTanggal,
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'field sensitif: termasking, reveal atas permintaan (dicatat ke audit)',
        KlapperMaskedField(
          label: 'NIK',
          value: '3301011203980001',
          actor: 'OPERATOR_TU',
        ),
      ),
      KlapperGalleryCase(
        'field baca-saja',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperDetailField(label: 'NIS', value: '2026-0141', mono: true),
            KlapperDetailField(label: 'Kelas', value: '1B'),
          ],
        ),
      ),
    ],
  ),
  const KlapperGallerySection(
    title: 'Baris, metrik, avatar (§6)',
    cases: [
      KlapperGalleryCase(
        'list row: leading + trailing, overline, tanpa pembatas',
        Column(
          children: [
            KlapperListRow(
              title: Text('Siti Aminah'),
              subtitle: Text('1B · 2026-0141'),
              leading: KlapperAvatar(
                initials: 'SA',
                semanticLabel: 'Siti Aminah',
              ),
              trailing: KlapperGalleryChevron(),
            ),
            KlapperListRow(
              title: Text('Bagas Prakoso'),
              overline: 'PENGAJUAN AKTIF',
              subtitle: Text('1B · cuti sampai 12 Desember'),
              trailing: KlapperGalleryChevron(),
            ),
            KlapperListRow(
              title: Text('Nadia Rahmi'),
              showDivider: false,
              trailing: KlapperGalleryChevron(),
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'metrik: angka, dengan meter, dengan catatan',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperMetric(label: 'Siswa aktif', value: '18'),
            SizedBox(height: KlapperSpacing.s12),
            KlapperMetric(
              label: 'Kehadiran bulan ini',
              value: '94%',
              fraction: 0.94,
            ),
            SizedBox(height: KlapperSpacing.s12),
            KlapperMetric(
              label: 'Menunggu verifikasi',
              value: '3',
              note: 'Ketuk untuk membuka daftar',
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'avatar: inisial dan terpilih',
        Row(
          children: [
            KlapperAvatar(initials: 'SA'),
            SizedBox(width: KlapperSpacing.s8),
            KlapperAvatar(initials: 'BP', selected: true),
          ],
        ),
      ),
    ],
  ),
  KlapperGallerySection(
    title: 'Tabel & paginasi (§6, §11)',
    cases: [
      KlapperGalleryCase(
        'di bawah 600dp tabel jadi daftar; baris terpilih = bar tinta kiri',
        KlapperTable<_SiswaContoh>(
          shrinkWrap: true,
          accessibleName: 'Daftar siswa kelas 1B',
          rows: _siswa,
          selectedRow: _siswa.first,
          onTapRow: _abaikan,
          columns: const [
            KlapperColumn<_SiswaContoh>(
              header: 'Nama',
              value: _namaOf,
              role: KlapperColumnRole.keyField,
              weight: 3,
              sortAscending: true,
            ),
            KlapperColumn<_SiswaContoh>(header: 'Kelas', value: _kelasOf),
            KlapperColumn<_SiswaContoh>(
              header: 'Status',
              value: _statusOf,
              role: KlapperColumnRole.status,
              cellWidget: _badgeOf,
            ),
          ],
        ),
      ),
      const KlapperGalleryCase(
        'paginasi: tepi + elipsis (4/12) dan rapat (1/3)',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperPagination(
              page: 4,
              totalPages: 12,
              onPageChanged: _abaikanInt,
            ),
            SizedBox(height: KlapperSpacing.s12),
            KlapperPagination(
              page: 1,
              totalPages: 3,
              onPageChanged: _abaikanInt,
            ),
          ],
        ),
      ),
    ],
  ),
  KlapperGallerySection(
    title: 'Umpan balik (§6, §8, §10)',
    cases: [
      const KlapperGalleryCase(
        'empty state — copy kanonik ux.md §10',
        KlapperNoInteractive(
          child: KlapperEmptyState(
            title: 'Belum ada siswa di kelas ini',
            description:
                'Tambahkan siswa lewat menu Peserta didik, atau ubah '
                'filter untuk melihat kelas lain.',
            icon: Icons.person_add_outlined,
          ),
        ),
      ),
      const KlapperGalleryCase(
        'error state: sebab, jalan keluar, kode',
        KlapperNoInteractive(
          child: KlapperErrorState(
            headline: 'Data siswa gagal dimuat',
            detail:
                'Permintaan terakhir ke server tidak selesai. Periksa '
                'koneksi, lalu muat ulang layar ini.',
            statusCode: '500 READ_FAILED',
          ),
        ),
      ),
      const KlapperGalleryCase(
        'skeleton: meniru geometri baris, tanpa spinner',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperSkeleton(height: KlapperSpacing.skeletonHeaderHeight),
            SizedBox(height: KlapperSpacing.s12),
            KlapperSkeleton(lines: 3),
          ],
        ),
      ),
      const KlapperGalleryCase(
        'ringkasan galat form (tampil saat ≥ 3 field bermasalah)',
        KlapperNoInteractive(
          child: KlapperFormErrorSummary(
            errors: [
              KlapperFormError(label: 'Nama lengkap', message: 'Wajib diisi'),
              KlapperFormError(label: 'NISN', message: 'Harus 10 digit'),
              KlapperFormError(label: 'Email', message: 'Format belum benar'),
            ],
          ),
        ),
      ),
      KlapperGalleryCase(
        'permukaan modal — dialog, sheet, toast (ditutup sendiri)',
        Builder(
          builder: (context) => Wrap(
            spacing: KlapperSpacing.s12,
            runSpacing: KlapperSpacing.s8,
            children: [
              KlapperButton(
                label: 'Dialog',
                variant: KlapperButtonVariant.secondary,
                onPressed: () => showKlapperDialog<void>(
                  context,
                  dialog: const KlapperDialog(
                    title: 'Keluarkan siswa?',
                    body: Text(
                      'Status berubah permanen dan tercatat di audit. '
                      'Riwayat klapper tetap bisa dicetak.',
                    ),
                    actions: [
                      KlapperButton(
                        label: 'Batal',
                        variant: KlapperButtonVariant.ghost,
                      ),
                      KlapperButton(
                        label: 'Keluarkan',
                        variant: KlapperButtonVariant.danger,
                      ),
                    ],
                  ),
                ),
              ),
              KlapperButton(
                label: 'Sheet',
                variant: KlapperButtonVariant.secondary,
                onPressed: () => showKlapperSheet<void>(
                  context,
                  title: 'Ubah status',
                  content: (sheetContext) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final status in SiswaStatus.values)
                        KlapperListRow(
                          title: Text(status.label),
                          trailing: status.badge(),
                        ),
                    ],
                  ),
                ),
              ),
              KlapperButton(
                label: 'Toast sukses',
                variant: KlapperButtonVariant.ghost,
                onPressed: () => showKlapperToast(
                  context,
                  'Perubahan disimpan',
                  actionLabel: 'Buka audit',
                  onAction: () {},
                ),
              ),
              KlapperButton(
                label: 'Toast galat',
                variant: KlapperButtonVariant.ghost,
                onPressed: () => showKlapperToast(
                  context,
                  'Perubahan ditolak server',
                  level: KlapperToastLevel.error,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  KlapperGallerySection(
    title: 'Dokumen cetak (§6, §7.7)',
    cases: [
      KlapperGalleryCase(
        'A4 210:297 — DRAF: amber + empat marka sudut',
        _kertas(
          KlapperDocumentPage(
            schoolName: 'SMP Negeri 1 Klapper',
            place: 'Kabupaten Klapper',
            academicYear: '2025/2026',
            semesterName: 'Semester Ganjil',
            documentNumber: '421,5/SMP/2026',
            printedAt: DateTime(2026, 11, 3, 9, 41),
            pageLabel: 'Hal 1 / 1',
            rows: const [_docRow],
          ),
        ),
      ),
      KlapperGalleryCase(
        'final — penanda tangan + stempel, marka DRAF hilang',
        _kertas(
          KlapperDocumentPage(
            schoolName: 'SMP Negeri 1 Klapper',
            place: 'Kabupaten Klapper',
            academicYear: '2025/2026',
            semesterName: 'Semester Ganjil',
            documentNumber: '421,5/SMP/2026',
            printedAt: DateTime(2026, 11, 3, 9, 41),
            pageLabel: 'Hal 1 / 1',
            draft: false,
            signerName: 'Rina Wulandari, S.Pd.',
            signerNip: '19780412 200502 2 010',
            rows: const [_docRow],
          ),
        ),
      ),
    ],
  ),
  const KlapperGallerySection(
    title: 'Pola navigasi (§7, ux.md §12)',
    cases: [
      KlapperGalleryCase(
        'app bar 64dp — judul + meta; dan app bar dengan tab 48dp',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperGalleryBar(
              bar: KlapperAppBar(
                title: 'Siswa',
                subtitle: '32 siswa · TA 2025/2026',
                actions: [
                  KlapperAppBarAction(
                    icon: Icons.search,
                    tooltip: 'Cari — siswa',
                    onPressed: null,
                  ),
                ],
              ),
            ),
            SizedBox(height: KlapperSpacing.s12),
            KlapperGalleryBar(
              tabCount: 2,
              bar: KlapperAppBar(
                title: 'Klapper kelas 1B',
                bottom: KlapperTabs(
                  controller: null,
                  labels: ['Ringkasan', 'Riwayat status'],
                ),
              ),
            ),
          ],
        ),
      ),
      KlapperGalleryCase(
        'bottom nav lima tujuan — penanda tinta mengikuti tujuan aktif',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlapperGalleryNav(index: 0),
            SizedBox(height: KlapperSpacing.s12),
            KlapperGalleryNav(index: 2),
            SizedBox(height: KlapperSpacing.s12),
            KlapperGalleryNav(index: 4),
          ],
        ),
      ),
      KlapperGalleryCase(
        'form section: heading h2 + isi, jarak 8dp, konten dibatasi §11',
        KlapperContentBounds(
          child: KlapperFormSection(
            label: 'Identitas',
            children: [
              KlapperDetailField(label: 'Nama', value: 'Siti Aminah'),
              KlapperDetailField(label: 'NIS', value: '2026-0141', mono: true),
            ],
          ),
        ),
      ),
    ],
  ),
];

/* ── fixture contoh ─────────────────────────────────────────────────────── */

class _SiswaContoh {
  const _SiswaContoh(this.nama, this.nis, this.kelas, this.status);

  final String nama;
  final String nis;
  final String kelas;
  final SiswaStatus status;
}

const _siswa = [
  _SiswaContoh('Siti Aminah', '2026-0141', '1B', SiswaStatus.aktif),
  _SiswaContoh('Bagas Prakoso', '2026-0152', '1B', SiswaStatus.cuti),
  _SiswaContoh('Nadia Rahmi', '2026-0160', '1A', SiswaStatus.calon),
];

const _docRow = KlapperDocumentRow(
  number: 1,
  nisn: '0021014112',
  name: 'Siti Aminah',
  semester: '82 · 88 · 90',
  status: 'Aktif',
);

String _namaOf(_SiswaContoh row) => row.nama;
String _kelasOf(_SiswaContoh row) => row.kelas;
String _statusOf(_SiswaContoh row) => row.status.label;
Widget _badgeOf(_SiswaContoh row) => row.status.badge();

/* ── bingkai: komponen yang butuh Scaffold / kanvas tetap ────────────────── */

/// Kertas A4 punya lebar kanvas tetap (§6: 210mm, dirender `docCanvasWidth`).
/// Di layar 390dp ia tidak boleh di-reflow — kertas yang menyusut bukan kertas
/// yang akan dicetak — jadi di galeri ia digulir mendatar.
Widget _kertas(Widget halaman) => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: SizedBox(width: KlapperSpacing.docCanvasWidth, child: halaman),
);

/// App bar butuh Scaffold sebagai induk; di galeri ia dibingkai sendiri agar
/// tingginya persis `preferredSize` — termasuk tab bila ada.
///
/// [tabCount] memasang `DefaultTabController`. Tanpa itu `TabBar` melempar
/// "No TabController for TabBar": layar sungguhan selalu menyediakan
/// controller-nya, jadi bingkai galeri harus melakukan hal yang sama.
class KlapperGalleryBar extends StatelessWidget {
  const KlapperGalleryBar({super.key, required this.bar, this.tabCount});

  final PreferredSizeWidget bar;
  final int? tabCount;

  @override
  Widget build(BuildContext context) {
    final frame = SizedBox(
      height: bar.preferredSize.height,
      child: KlapperNoInteractive(
        child: Scaffold(appBar: bar, body: const SizedBox.shrink()),
      ),
    );
    return tabCount == null
        ? frame
        : DefaultTabController(length: tabCount!, child: frame);
  }
}

class KlapperGalleryNav extends StatelessWidget {
  const KlapperGalleryNav({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => KlapperNoInteractive(
    child: KlapperBottomNav(
      destinations: KlapperNavGoals.semua,
      index: index,
      onSelect: _abaikanInt,
    ),
  );
}

/// Chevron trailing pada contoh daftar — galeri tidak punya aksi sebenarnya.
class KlapperGalleryChevron extends StatelessWidget {
  const KlapperGalleryChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Icons.chevron_right,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

/* ── callback tanpa aksi ─────────────────────────────────────────────────── */

/// Galeri memperlihatkan state, bukan melakukan sesuatu. Callback kosong
/// dipakai lewat fungsi bernama agar tiap case tidak menduplikasi closure.
void _abaikan<T>(T _) {}
void _abaikanInt(int _) {}
void _abaikanString(String? _) {}
void _abaikanBool(bool _) {}
void _abaikanTanggal(DateTime? _) {}

/* ── contoh yang punya state sendiri ─────────────────────────────────────── */

/// `TextEditingController` hidup selama contohmounted, bukan selama build —
/// karena itu ia milik state widget ini, bukan milik daftar case.
class KlapperGalleryInput extends StatefulWidget {
  const KlapperGalleryInput({
    super.key,
    required this.label,
    this.initial = '',
    this.hint,
    this.helper,
    this.error,
    this.mono = false,
    this.enabled = true,
  });

  final String label;
  final String initial;
  final String? hint;
  final String? helper;
  final String? error;
  final bool mono;
  final bool enabled;

  @override
  State<KlapperGalleryInput> createState() => _KlapperGalleryInputState();
}

class _KlapperGalleryInputState extends State<KlapperGalleryInput> {
  late final TextEditingController _ctl = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KlapperInput(
    label: widget.label,
    controller: _ctl,
    hint: widget.hint,
    helper: widget.helper,
    error: widget.error,
    mono: widget.mono,
    enabled: widget.enabled,
  );
}

class KlapperGallerySearch extends StatefulWidget {
  const KlapperGallerySearch({
    super.key,
    required this.label,
    this.initial = '',
  });

  final String label;
  final String initial;

  @override
  State<KlapperGallerySearch> createState() => _KlapperGallerySearchState();
}

class _KlapperGallerySearchState extends State<KlapperGallerySearch> {
  late final TextEditingController _ctl = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      KlapperSearch(label: widget.label, controller: _ctl);
}

/// Contoh input kata sandi: sandi awalnya tersamar, ikon di belakang
/// mengubahnya. State milik contoh (sama dengan `KlapperGalleryInput`).
class KlapperGalleryPassword extends StatefulWidget {
  const KlapperGalleryPassword({
    super.key,
    required this.label,
    this.initial = '',
  });

  final String label;
  final String initial;

  @override
  State<KlapperGalleryPassword> createState() =>
      _KlapperGalleryPasswordState();
}

class _KlapperGalleryPasswordState extends State<KlapperGalleryPassword> {
  late final TextEditingController _ctl = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      KlapperPasswordField(label: widget.label, controller: _ctl);
}

class KlapperGalleryCheckbox extends StatefulWidget {
  const KlapperGalleryCheckbox({
    super.key,
    required this.label,
    this.initial = false,
    this.description,
  });

  final String label;
  final bool initial;
  final String? description;

  @override
  State<KlapperGalleryCheckbox> createState() => _KlapperGalleryCheckboxState();
}

class _KlapperGalleryCheckboxState extends State<KlapperGalleryCheckbox> {
  late bool _checked = widget.initial;

  @override
  Widget build(BuildContext context) => KlapperCheckbox(
    label: widget.label,
    checked: _checked,
    description: widget.description,
    onChanged: (v) => setState(() => _checked = v),
  );
}

class KlapperGallerySwitch extends StatefulWidget {
  const KlapperGallerySwitch({
    super.key,
    required this.label,
    this.initial = false,
    this.description,
  });

  final String label;
  final bool initial;
  final String? description;

  @override
  State<KlapperGallerySwitch> createState() => _KlapperGallerySwitchState();
}

class _KlapperGallerySwitchState extends State<KlapperGallerySwitch> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) => KlapperSwitch(
    label: widget.label,
    value: _value,
    description: widget.description,
    onChanged: (v) => setState(() => _value = v),
  );
}

class KlapperGallerySlider extends StatefulWidget {
  const KlapperGallerySlider({
    super.key,
    required this.label,
    this.initial = 0.5,
  });

  final String label;
  final double initial;

  @override
  State<KlapperGallerySlider> createState() => _KlapperGallerySliderState();
}

class _KlapperGallerySliderState extends State<KlapperGallerySlider> {
  late double _value = widget.initial;

  @override
  Widget build(BuildContext context) => KlapperSlider(
    label: widget.label,
    value: _value,
    min: 0,
    max: 1,
    divisions: 10,
    valueLabel: (v) => '${(v * 100).round()}%',
    onChanged: (v) => setState(() => _value = v),
  );
}

/// `DateTime` bukan ekspresi const, dan case galeri harus const agar daftarnya
/// tetap satu data. Tanggal contoh dibangun di initState wrapper ini.
class KlapperGalleryDateField extends StatefulWidget {
  const KlapperGalleryDateField({
    super.key,
    required this.label,
    required this.year,
    required this.month,
    required this.day,
    this.helper,
  });

  final String label;
  final int year;
  final int month;
  final int day;
  final String? helper;

  @override
  State<KlapperGalleryDateField> createState() =>
      _KlapperGalleryDateFieldState();
}

class _KlapperGalleryDateFieldState extends State<KlapperGalleryDateField> {
  late DateTime _value = DateTime(widget.year, widget.month, widget.day);

  @override
  Widget build(BuildContext context) => KlapperDateField(
    label: widget.label,
    value: _value,
    helper: widget.helper,
    onChanged: (v) => setState(() => _value = v ?? _value),
  );
}

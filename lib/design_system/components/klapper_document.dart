import 'package:flutter/material.dart';

import '../../core/tanggal.dart';
import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Satu baris tabel dokumen — apa yang dicetak, bukan apa yang ditampilkan
/// antarmuka. Kolom mengikuti spesimen klapper resmi: No · NISN · Nama ·
/// Semester · Status.
@immutable
class KlapperDocumentRow {
  const KlapperDocumentRow({
    required this.number,
    required this.nisn,
    required this.name,
    required this.semester,
    required this.status,
    this.statusValid = true,
  });

  final int number;
  final String nisn;
  final String name;
  final String semester;
  final String status;

  /// true = emerald (rekaman final/aktif), false = amber (menunggu). §7.7:
  /// di dokumen hanya dua hue itu + tinta yang boleh muncul.
  final bool statusValid;
}

/// Mock dokumen A4 — DESIGN.md §6 "satu-satunya teks 10px; tidak ikut mode
/// malam"; ux.md §7.7 "setiap draf berstempel DRAF".
///
/// Kertas, bukan antarmuka: warnanya konstan [KlapperPalette.printPaper] /
/// [KlapperPalette.printInk] berapa pun `Brightness` aplikasi, tipografinya
/// gaya `doc*` (floor 10px khusus cetak), dan bayangannya sengaja tidak ada —
/// §4 mengizinkan bayangan hanya pada permukaan modal, dan pratinjau dokumen
/// adalah permukaan inline. Spesimen web memberi bayangan; dokumen menang.
///
/// Halaman proporsional 210×297: tingginya minimal selebar × 297/210, sehingga
/// satu halaman kosong tetap terlihat sebagai kertas, dan isi yang lebih panjang
/// mengalir ke bawah tanpa memotong kolom kunci.
class KlapperDocumentPage extends StatelessWidget {
  const KlapperDocumentPage({
    super.key,
    required this.schoolName,
    required this.place,
    required this.academicYear,
    required this.semesterName,
    required this.documentNumber,
    required this.rows,
    required this.printedAt,
    required this.pageLabel,
    this.title = 'Klapper Data Peserta Didik',
    this.compiledBy = 'Disusun oleh wali kelas',
    this.draft = true,
    this.signerName,
    this.signerNip,
  });

  final String schoolName;
  final String place;
  final String academicYear;
  final String semesterName;

  /// Nomor naskah, mis. `421,5/SMP/2026`.
  final String documentNumber;
  final List<KlapperDocumentRow> rows;
  final DateTime printedAt;

  /// Kaki halaman, mis. `Hal 1 / 3 · micro 10px`.
  final String pageLabel;
  final String title;
  final String compiledBy;

  /// Draf = pita DRAF + marka sudut + lingkaran stempel (§7.7). Dokumen sah
  /// tidak pernah menampilkan ketiganya.
  final bool draft;
  final String? signerName;
  final String? signerNip;

  static const _ink = KlapperPalette.printInk;
  static const _meta = KlapperPalette.printMeta;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: KlapperSpacing.docCanvasWidth,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : KlapperSpacing.docCanvasWidth;
            return Container(
              constraints: BoxConstraints(
                minHeight: width * KlapperSpacing.docRatioHeight,
              ),
              decoration: BoxDecoration(
                color: KlapperPalette.printPaper,
                borderRadius: KlapperRadii.borderRadiusPrint,
                border: Border.all(color: KlapperPalette.printPageEdge()),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      KlapperSpacing.docPageHorizontal,
                      KlapperSpacing.docPageTop,
                      KlapperSpacing.docPageHorizontal,
                      KlapperSpacing.docPageBottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _masthead(),
                        if (draft) ...[
                          const SizedBox(height: KlapperSpacing.docSectionGap),
                          _draftBanner(),
                        ],
                        const SizedBox(height: KlapperSpacing.docBlockGap),
                        _heading(),
                        const SizedBox(height: KlapperSpacing.s8),
                        _table(),
                        const SizedBox(height: KlapperSpacing.docBlockGap),
                        _signatures(),
                        const SizedBox(height: KlapperSpacing.s12),
                        _footer(),
                      ],
                    ),
                  ),
                  if (draft) ..._cornerMarks(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /* ── Masthead bergaris ganda ── */
  Widget _masthead() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: KlapperSpacing.docMastheadVertical,
          ),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: _ink, width: KlapperBorders.print),
              bottom: BorderSide(color: _ink, width: KlapperBorders.print),
            ),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  Text(
                    schoolName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: KlapperTypography.docSchool.copyWith(color: _ink),
                  ),
                  Text(
                    '$place · TA $academicYear · $semesterName',
                    textAlign: TextAlign.center,
                    style: KlapperTypography.docOrg.copyWith(color: _meta),
                  ),
                  const SizedBox(height: KlapperSpacing.micro),
                  Text(
                    'KLAPPER',
                    textAlign: TextAlign.center,
                    style: KlapperTypography.docWordmark.copyWith(color: _ink),
                  ),
                  Text(
                    'No. $documentNumber',
                    textAlign: TextAlign.center,
                    style: KlapperTypography.docNumber.copyWith(color: _meta),
                  ),
                ],
              ),
              if (draft)
                PositionedDirectional(end: 0, top: 0, child: _draftChip()),
            ],
          ),
        ),
      ],
    );
  }

  /// Pita "D R A F — menunggu persetujuan kepala sekolah" (§7.7). Amber,
  /// satu-satunya hue selain status di dalam dokumen.
  Widget _draftBanner() {
    return Text(
      'D R A F — menunggu persetujuan kepala sekolah',
      textAlign: TextAlign.center,
      style: KlapperTypography.docDraftBanner.copyWith(
        color: KlapperPalette.amber700,
      ),
    );
  }

  Widget _draftChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KlapperSpacing.docChipHorizontal,
        vertical: KlapperSpacing.docChipVertical,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: KlapperPalette.amber700),
        borderRadius: KlapperRadii.borderRadiusPrint,
      ),
      child: Text(
        'DRAF',
        style: KlapperTypography.docCornerMark.copyWith(
          color: KlapperPalette.amber700,
        ),
      ),
    );
  }

  /// Empat marka sudut — §7.7 melarang draf tanpa stempel muncul.
  ///
  /// Masing-masing anak `Stack` halaman yang sudah dibatasi, bukan `Stack`
  /// sendiri: Stack tanpa anak non-positioned menolak tinggi tak berhingga
  /// (dokumen ini bisa berada di dalam gulir halaman).
  List<Widget> _cornerMarks() {
    Widget mark({double? start, double? end, double? top, double? bottom}) {
      return PositionedDirectional(
        start: start,
        end: end,
        top: top,
        bottom: bottom,
        child: Padding(
          padding: const EdgeInsets.all(KlapperSpacing.docCornerInset),
          child: Text(
            'DRAF',
            style: KlapperTypography.docCornerMark.copyWith(
              color: KlapperPalette.printDraftMark(),
            ),
          ),
        ),
      );
    }

    return [
      mark(start: 0, top: 0),
      mark(end: 0, top: 0),
      mark(start: 0, bottom: 0),
      mark(end: 0, bottom: 0),
    ];
  }

  Widget _heading() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: KlapperTypography.docSectionTitle.copyWith(color: _ink),
          ),
        ),
        // `Flexible`, bukan ukuran intrinsik: judul dan keterangan pembuat
        // berbagi baris yang sama, dan di kanvas sempit keduanya harus naik
        // baris sendiri, bukan saling memotong.
        Flexible(
          child: Text(
            compiledBy,
            textAlign: TextAlign.end,
            style: KlapperTypography.docCaption.copyWith(color: _meta),
          ),
        ),
      ],
    );
  }

  /* ── Tabel dokumen ── */
  Widget _table() {
    const edge = EdgeInsets.only(
      left: KlapperSpacing.docCellEdge,
      right: KlapperSpacing.docCellEdge,
    );

    Widget head(
      String text, {
      bool right = false,
      EdgeInsets padding = EdgeInsets.zero,
    }) {
      return Padding(
        padding: padding,
        child: Text(
          text.toUpperCase(),
          textAlign: right ? TextAlign.right : TextAlign.left,
          style: KlapperTypography.docTableHeader.copyWith(color: _meta),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: KlapperSpacing.docCellVertical,
          ),
          decoration: BoxDecoration(
            color: KlapperPalette.printWash(0.04),
            border: Border(
              top: BorderSide(color: KlapperPalette.printRuleHead()),
              bottom: BorderSide(color: KlapperPalette.printRuleHead()),
            ),
          ),
          child: Row(
            children: [
              Expanded(flex: 1, child: head('No', padding: edge)),
              Expanded(flex: 3, child: head('NISN')),
              Expanded(flex: 5, child: head('Nama')),
              Expanded(flex: 1, child: head('Smt', right: true)),
              Expanded(flex: 3, child: head('Status', padding: edge)),
            ],
          ),
        ),
        for (final row in rows)
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: KlapperSpacing.docCellVertical,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: KlapperPalette.printRuleBody()),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: edge,
                    child: Text(
                      '${row.number}',
                      style: KlapperTypography.docTableCell.copyWith(
                        color: _ink,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    row.nisn,
                    style: KlapperTypography.docTableCellMono.copyWith(
                      color: _ink,
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Text(
                    row.name,
                    overflow: TextOverflow.ellipsis,
                    style: KlapperTypography.docTableCell.copyWith(color: _ink),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    row.semester,
                    textAlign: TextAlign.right,
                    style: KlapperTypography.docTableCell.copyWith(color: _ink),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: edge,
                    child: Text(
                      row.status,
                      style: KlapperTypography.docTableCellStatus.copyWith(
                        color: row.statusValid
                            ? KlapperPalette.emerald700
                            : KlapperPalette.amber700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _signatures() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            children: [
              Container(
                width: KlapperSpacing.docStampDiameter,
                height: KlapperSpacing.docStampDiameter,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: KlapperPalette.printStampRing(),
                    width: KlapperBorders.print,
                  ),
                ),
                child: Text(
                  'Stempel\nsekolah'.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: KlapperTypography.docStamp.copyWith(
                    color: KlapperPalette.printStampText,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Kepala Sekolah,',
                style: KlapperTypography.docCaption.copyWith(color: _meta),
              ),
              const SizedBox(height: KlapperSpacing.docSignatureGap),
              Container(
                padding: const EdgeInsets.only(
                  top: KlapperSpacing.micro,
                  left: KlapperSpacing.s8,
                  right: KlapperSpacing.s8,
                ),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _ink)),
                ),
                child: Text(
                  signerName ?? '—',
                  textAlign: TextAlign.center,
                  style: KlapperTypography.docSignatureName.copyWith(
                    color: _ink,
                  ),
                ),
              ),
              if (signerNip != null)
                Text(
                  'NIP $signerNip',
                  style: KlapperTypography.docCaption.copyWith(color: _meta),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.only(top: KlapperSpacing.s8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: KlapperPalette.printRuleFoot())),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              capCetak(printedAt),
              style: KlapperTypography.docFooter.copyWith(color: _meta),
            ),
          ),
          Text(
            pageLabel,
            style: KlapperTypography.docFooter.copyWith(color: _meta),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/responsive.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';

/// Peran kolom — menentukan cara kolom yang sama ditulis di dua tempat.
///
/// §11 meminta transformasi tabel→daftar yang *spesifik*, bukan diserahkan
/// ke pemanggil layar. Peran inilah yang memetakannya: `keyField` + `primary`
/// naik ke baris pertama daftar, `meta` + `status` ke baris kedua, `trailing`
/// tetap sendiri di ujung kanan.
enum KlapperColumnRole { keyField, primary, meta, status, trailing }

/// Satu kolom [KlapperTable].
@immutable
class KlapperColumn<T> {
  const KlapperColumn({
    required this.header,
    required this.value,
    this.role = KlapperColumnRole.meta,
    this.cellWidget,
    this.numeric = false,
    this.weight = 2,
    this.sortAscending,
    this.onSort,
  });

  final String header;

  /// Isi sebagai teks — dipakai sel tabel, baris daftar, DAN label semantik
  /// baris. Kolom `status` mengirim label yang bisa diucapkan lantang di
  /// sini (`Aktif — status siswa saat ini`), sementara `cellWidget` menggambar
  /// badge-nya.
  final String Function(T row) value;

  final KlapperColumnRole role;

  /// Visual pengganti teks (badge status, ikon terverifikasi). Hanya untuk
  /// peran `status` dan `trailing`.
  final Widget Function(T row)? cellWidget;

  /// Angka rata kanan (§6 "teks kiri / angka kanan") + tabular.
  final bool numeric;

  /// Berat kolom yang melebar. `keyField` dan `trailing` tidak melebar —
  /// ukurannya mengikuti isi, karena §11 melarang kolom kunci terpotong.
  final int weight;

  /// null = header statis. Isi `true`/`false` bila kolom ini sedang diurut.
  final bool? sortAscending;
  final VoidCallback? onSort;

  /// §6/§11 + ux.md §15: NIS, NISN, nomor klapper, tanggal dan angka =
  /// JetBrains Mono tabular.
  bool get mono =>
      role == KlapperColumnRole.keyField ||
      (numeric && role != KlapperColumnRole.meta);

  /// Kolom yang ukurannya mengikuti isi dan tidak boleh menciut: badge status
  /// (labelnya adalah makna, §11) dan aksi trailing. Kolom kunci TIDAK masuk
  /// daftar ini — ia dapat ruang `Expanded` lalu naik baris sendiri, karena
  /// §11 melarang pemotongan tapi tidak melarang pembungkusan.
  bool get fixedWidth =>
      role == KlapperColumnRole.status || role == KlapperColumnRole.trailing;

  /// Label satu baris untuk kolom ini (kosong = tidak ikut diucapkan).
  String spoken(T row) => value(row);
}

/// Tabel / daftar — DESIGN.md §6 "baris, bukan kartu; header terpaku; tanpa
/// garis vertikal"; ux.md §10 (baris 48dp, sort & paginasi server-side);
/// §11 (< 600dp wajib menjadi daftar, tanpa scroll horizontal).
///
/// Komponen ini tidak tahu apa-apa tentang data: ia menerima kolom + baris
/// dan memanggil `onSort` / `onTapRow`. Muat halaman, urutan, dan skrining
/// tetap di layar.
class KlapperTable<T> extends StatelessWidget {
  const KlapperTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onTapRow,
    this.rowKey,
    this.selectedRow,
    this.shrinkWrap = false,
    this.accessibleName,
  });

  final List<KlapperColumn<T>> columns;
  final List<T> rows;
  final ValueChanged<T>? onTapRow;

  /// Kunci baris terpilih — baris yang cocok memasang bar tinta di tepi kiri.
  final Object? Function(T row)? rowKey;
  final Object? selectedRow;

  /// `false` (bawaan): badan tabel punya scroll sendiri sehingga header
  /// terpaku. `true`: dipakai di dalam scroll halaman — dalam mode ini header
  /// TIDAK terpaku; layar yang butuh pinning memasang [KlapperTableHeader]
  /// sendiri di dalam `SliverPersistentHeader(pinned: true)`.
  final bool shrinkWrap;

  /// Nama wilayah data untuk screen reader, mis. `Daftar siswa kelas 1B`.
  final String? accessibleName;

  static double _horizontal(BuildContext context) =>
      KlapperResponsive.isPhone(context)
      ? KlapperSpacing.tableCellHorizontalPhone
      : KlapperSpacing.tableCellHorizontalWide;

  bool _isSelected(T row) =>
      rowKey != null && selectedRow != null && rowKey!(row) == selectedRow;

  /// Label satu baris: nilai tiap kolom berurutan, teks visual dikecualikan,
  /// jadi tidak ada yang diucapkan dua kali (§11).
  static String _spoken<T>(List<KlapperColumn<T>> columns, T row) => columns
      .map((c) => c.spoken(row))
      .where((teks) => teks.isNotEmpty)
      .join(', ');

  @override
  Widget build(BuildContext context) {
    // §11 — di bawah 600dp tabel SELALU menjadi daftar; tidak ada jalur
    // "tabel kecil di ponsel". Daftar tidak punya header tabel: kolom kunci,
    // nama, dan status sudah tampil sebagai teks.
    final phone = KlapperResponsive.useListInsteadOfTable(context);

    Widget body = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context),
      child: phone
          ? _ListView<T>(columns: columns, rows: rows, table: this)
          : _TableView<T>(columns: columns, rows: rows, table: this),
    );

    // Nama wilayah hanya membungkus BADAN, bukan header: sebuah `Semantics`
    // ber-label menyerap anak-anak non-scrollable ke dalam labelnya sendiri,
    // sehingga tombol urut di header ikut lenyap sebagai target bicara.
    if (accessibleName != null) {
      body = Semantics(container: true, label: accessibleName!, child: body);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (!phone) KlapperTableHeader<T>(columns: columns),
        if (shrinkWrap) body else Expanded(child: body),
      ],
    );
  }
}

/// Badan tabel (≥ 600dp): satu baris sel per baris data.
class _TableView<T> extends StatelessWidget {
  const _TableView({
    required this.columns,
    required this.rows,
    required this.table,
  });

  final List<KlapperColumn<T>> columns;
  final List<T> rows;
  final KlapperTable<T> table;

  @override
  Widget build(BuildContext context) {
    final padding = KlapperTable._horizontal(context);

    return ListView.builder(
      shrinkWrap: table.shrinkWrap,
      physics: table.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];
        return Column(
          children: [
            _RowShell(
              label: KlapperTable._spoken(columns, row),
              onTap: table.onTapRow == null ? null : () => table.onTapRow!(row),
              selected: table._isSelected(row),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: KlapperSpacing.tableCellVertical,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (final c in columns)
                      if (c.fixedWidth)
                        Padding(
                          padding: EdgeInsets.only(right: padding),
                          child: KlapperCell(column: c, row: row),
                        )
                      else
                        Expanded(
                          flex: c.weight,
                          child: Padding(
                            padding: EdgeInsets.only(right: padding),
                            child: KlapperCell(column: c, row: row),
                          ),
                        ),
                  ],
                ),
              ),
            ),
            if (i != rows.length - 1) const _Rule(),
          ],
        );
      },
    );
  }
}

/// Badan daftar (< 600dp) — transformasi §11: baris 1 = kolom kunci (mono) +
/// nama; baris 2 = metadata + badge status; trailing = ikon tunggal di kanan.
class _ListView<T> extends StatelessWidget {
  const _ListView({
    required this.columns,
    required this.rows,
    required this.table,
  });

  final List<KlapperColumn<T>> columns;
  final List<T> rows;
  final KlapperTable<T> table;

  @override
  Widget build(BuildContext context) {
    final padding = KlapperTable._horizontal(context);

    KlapperColumn<T>? firstOf(Iterable<KlapperColumn<T>> cols) {
      for (final c in cols) {
        return c;
      }
      return null;
    }

    final key = firstOf(
      columns.where((c) => c.role == KlapperColumnRole.keyField),
    );
    final nama = firstOf(
      columns.where((c) => c.role == KlapperColumnRole.primary),
    );
    final status = firstOf(
      columns.where((c) => c.role == KlapperColumnRole.status),
    );
    final trailing = firstOf(
      columns.where((c) => c.role == KlapperColumnRole.trailing),
    );
    final meta = columns
        .where((c) => c.role == KlapperColumnRole.meta)
        .toList(growable: false);

    Widget cell(KlapperColumn<T>? c, T row) => c == null
        ? const SizedBox.shrink()
        : KlapperCell<T>(column: c, row: row);

    return ListView.builder(
      shrinkWrap: table.shrinkWrap,
      physics: table.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];

        final metaCells = <Widget>[];
        for (var m = 0; m < meta.length; m++) {
          metaCells.add(
            Flexible(
              child: KlapperCell<T>(column: meta[m], row: row),
            ),
          );
          if (m != meta.length - 1) metaCells.add(const _DotSeparator());
        }

        return Column(
          children: [
            _RowShell(
              label: KlapperTable._spoken(columns, row),
              onTap: table.onTapRow == null ? null : () => table.onTapRow!(row),
              selected: table._isSelected(row),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: KlapperSpacing.listRowVertical,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              cell(key, row),
                              if (key != null)
                                const SizedBox(
                                  width: KlapperSpacing.listRowGap,
                                ),
                              Expanded(child: cell(nama, row)),
                            ],
                          ),
                          const SizedBox(height: KlapperSpacing.micro),
                          Row(
                            children: [
                              if (metaCells.isNotEmpty)
                                Flexible(child: Row(children: metaCells)),
                              cell(status, row),
                            ],
                          ),
                        ],
                      ),
                    ),
                    cell(trailing, row),
                  ],
                ),
              ),
            ),
            if (i != rows.length - 1) const _Rule(),
          ],
        );
      },
    );
  }
}

/// Satu sel: teks (dengan varian mono/angka/bobot per peran) atau visual
/// khusus dari `cellWidget`.
class KlapperCell<T> extends StatelessWidget {
  const KlapperCell({super.key, required this.column, required this.row});

  final KlapperColumn<T> column;
  final T row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final custom = column.cellWidget;
    if (custom != null) return custom(row);

    final base = column.mono
        ? KlapperTypography.tableCellNumeric
        : KlapperTypography.tableCell;
    final utama = column.role == KlapperColumnRole.primary;
    final kunci = column.role == KlapperColumnRole.keyField;

    return Text(
      column.value(row),
      // §11: kolom kunci tidak pernah dipotong — ia naik baris, bukan
      // diellipsis dan bukan di-clip. Kolom yang melebar boleh dipotong.
      maxLines: kunci ? null : 1,
      overflow: kunci ? TextOverflow.visible : TextOverflow.ellipsis,
      textAlign: column.numeric ? TextAlign.right : TextAlign.left,
      style: base.copyWith(
        color: utama
            ? theme.textTheme.bodyMedium?.color
            : theme.textTheme.bodySmall?.color,
        fontWeight: utama ? FontWeight.w600 : base.fontWeight,
      ),
    );
  }
}

/// Bungkus satu baris: target 48dp, wash saat terpilih, bar tinta kiri, dan
/// satu label gabungan — teks visual dikecualikan agar tidak diucapkan dua
/// kali (§11). Pola sama dengan `KlapperFilterChip`: `ExcludeSemantics`
/// dipasang di dalam `InkWell` supaya aksi tap tetap hidup.
class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.label,
    required this.onTap,
    required this.selected,
    required this.child,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      child: Material(
        color: selected
            ? KlapperPalette.rowWash(theme.brightness)
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: KlapperSpacing.listRowHeight,
            ),
            // Isi = anak non-positioned, jadi tinggi baris mengikuti konten;
            // Stack tanpa anak non-positioned akan menolak tinggi tak
            // berhingga dari ListView. Bar tinta lewat sebagai overlay.
            child: Stack(
              children: [
                ExcludeSemantics(child: child),
                if (selected)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    child: ColoredBox(
                      color: theme.colorScheme.primary,
                      child: const SizedBox(
                        width: KlapperSpacing.selectionBarWidth,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pemisah baris — hairline, tanpa garis vertikal (§6).
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Divider(
    height: KlapperBorders.dividerThickness,
    thickness: KlapperBorders.dividerThickness,
    color: KlapperPalette.divider(Theme.of(context).brightness),
  );
}

/// Pemisah metadata pada baris kedua daftar ("1B · Aktif").
class _DotSeparator extends StatelessWidget {
  const _DotSeparator();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: KlapperSpacing.micro),
      child: Text(
        '·',
        style: KlapperTypography.tableCell.copyWith(
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
    ),
  );
}

/// Header tabel — terpisah dari badan agar bisa dipasang sendiri di dalam
/// `SliverPersistentHeader(pinned: true)` pada layar yang menggulir penuh.
class KlapperTableHeader<T> extends StatelessWidget {
  const KlapperTableHeader({super.key, required this.columns});

  final List<KlapperColumn<T>> columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = KlapperTable._horizontal(context);

    return ColoredBox(
      color: KlapperPalette.rowWash(theme.brightness),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: padding,
          vertical: KlapperSpacing.s8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (final c in columns)
              if (c.fixedWidth)
                Padding(
                  padding: EdgeInsets.only(right: padding),
                  child: _Head<T>(c),
                )
              else
                Expanded(
                  flex: c.weight,
                  child: Padding(
                    padding: EdgeInsets.only(right: padding),
                    child: _Head<T>(c),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Head<T> extends StatelessWidget {
  const _Head(this.column);

  final KlapperColumn<T> column;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Text(
      column.header.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: column.numeric ? TextAlign.right : TextAlign.left,
      style: KlapperTypography.tableHeader.copyWith(
        color: theme.textTheme.bodySmall?.color,
      ),
    );

    final sort = column.onSort;
    if (sort == null) return ExcludeSemantics(child: label);

    final arah = column.sortAscending;
    final spoken = arah == null
        ? 'Urutkan berdasarkan ${column.header}'
        : 'Urutkan berdasarkan ${column.header} — '
              '${arah ? "menaik" : "menurun"}';

    return KlapperFocusBuilder(
      builder: (context, node, {focused = false}) => KlapperFocusRing(
        focused: focused,
        borderRadius: KlapperRadii.borderRadiusDense,
        child: Semantics(
          button: true,
          label: spoken,
          child: InkWell(
            focusNode: node,
            onTap: sort,
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: column.numeric
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  Flexible(child: label),
                  if (arah != null) ...[
                    const SizedBox(width: KlapperSpacing.micro),
                    Icon(
                      arah ? Icons.arrow_upward : Icons.arrow_downward,
                      size: KlapperSpacing.iconInline,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

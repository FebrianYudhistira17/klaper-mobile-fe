import 'dart:ui' show Color;

import '../tokens/palette.dart';
import 'klapper_status_badge.dart';

export 'klapper_status_badge.dart' show KlapperStatusBadge, BadgeLevel;

/// Sepuluh status domain → badge (ux.md §9.1, melengkapi DESIGN.md §5).
enum SiswaStatus {
  calon,
  aktif,
  cuti,
  skorsing,
  lulus,
  pindahKeluar,
  mengundurkanDiri,
  dikeluarkan,
  putusSekolah,
  meninggalDunia,
}

extension SiswaStatusX on SiswaStatus {
  String get label => switch (this) {
    SiswaStatus.calon => 'Calon',
    SiswaStatus.aktif => 'Aktif',
    SiswaStatus.cuti => 'Cuti',
    SiswaStatus.skorsing => 'Skorsing',
    SiswaStatus.lulus => 'Lulus',
    SiswaStatus.pindahKeluar => 'Pindah keluar',
    SiswaStatus.mengundurkanDiri => 'Mengundurkan diri',
    SiswaStatus.dikeluarkan => 'Dikeluarkan',
    SiswaStatus.putusSekolah => 'Putus sekolah',
    SiswaStatus.meninggalDunia => 'Meninggal dunia',
  };

  /// DESIGN.md §5 (Edisi III.1): badge dibaca `[label Indonesia] — [konteks]`.
  /// Contoh normatif dari dokumen: `Aktif — status siswa saat ini` dan
  /// `Calon — data lengkap, menunggu aktivasi` (ux.md §15). Status lain memakai
  /// konteks yang sama seperti contoh dokumen — tidak ada kalimat baru yang
  /// dikarang di sini.
  String get spokenLabel => switch (this) {
    SiswaStatus.calon => 'Calon — data lengkap, menunggu aktivasi',
    _ => '$label — status siswa saat ini',
  };

  /// Glyph §9.1. Dua penyesuaian karena spesifikasi menyebut bentuk, bukan
  /// code point: CUTI memakai ◷ (dokumen menulis ⌛ — glyph itu punya presentasi
  /// emoji dan akan dirender berwarna, melanggar monokrom §2; ◷ adalah glyph
  /// "menunggu" pada specimen), MENINGGAL_DUNIA memakai ✝ sesuai keduanya.
  String get glyph => switch (this) {
    SiswaStatus.calon => '○',
    SiswaStatus.aktif => '●',
    SiswaStatus.cuti => '◷',
    SiswaStatus.skorsing => '!',
    SiswaStatus.lulus => '✓',
    SiswaStatus.pindahKeluar || SiswaStatus.mengundurkanDiri => '→',
    SiswaStatus.dikeluarkan => '⊘',
    SiswaStatus.putusSekolah => '⏸',
    SiswaStatus.meninggalDunia => '✝',
  };

  BadgeLevel get level => switch (this) {
    SiswaStatus.calon => BadgeLevel.quiet,
    SiswaStatus.aktif => BadgeLevel.inverse,
    SiswaStatus.cuti => BadgeLevel.outline,
    SiswaStatus.skorsing => BadgeLevel.struck,
    SiswaStatus.lulus => BadgeLevel.solid,
    SiswaStatus.pindahKeluar ||
    SiswaStatus.mengundurkanDiri ||
    SiswaStatus.meninggalDunia => BadgeLevel.solid,
    SiswaStatus.dikeluarkan => BadgeLevel.struck,
    SiswaStatus.putusSekolah => BadgeLevel.solid,
  };

  /// Hue §2.3 + specimen §status: emerald untuk sah, amber untuk menunggu /
  /// berperiode, rose untuk non-final terberat. null = tinta.
  Color? get hue => switch (this) {
    SiswaStatus.cuti || SiswaStatus.putusSekolah => KlapperPalette.amber700,
    SiswaStatus.skorsing || SiswaStatus.dikeluarkan => KlapperPalette.rose700,
    SiswaStatus.lulus => KlapperPalette.emerald700,
    _ => null,
  };

  KlapperStatusBadge badge() => KlapperStatusBadge(
    label: label,
    glyph: glyph,
    level: level,
    hue: hue,
    semanticLabel: spokenLabel,
  );
}

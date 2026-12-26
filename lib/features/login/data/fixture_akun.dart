import 'package:flutter/foundation.dart' show immutable;

import '../../../core/peran.dart';
import '../models/akun.dart';

/// Kredensial contoh — pengganti baris tabel pengguna backend (pola
/// `FixturePengajuan`). Isinya contoh fixture, bukan aturan: format identitas,
/// lockout (FR-AUTH-04), dan sesi 30 menit (FR-AUTH-10) belum didaftar di
/// dokumen yang bisa dibaca — pilot-audit B23.
@immutable
class FixtureAkun {
  const FixtureAkun({
    required this.identitas,
    required this.kataSandi,
    required this.peran,
  });

  /// Identitas yang diketik pengguna (contoh: alamat surat elektronik kerja).
  final String identitas;
  final String kataSandi;
  final Peran peran;

  /// Hasil cocok: baris fixture menjadi akun sesi (tanpa kata sandi).
  Akun jadiAkun() => Akun(identitas: identitas, peran: peran);

  /// Satu akun per peran (ux.md §4.1): tiga baris, tiga peran.
  static const semua = [
    FixtureAkun(
      identitas: 'operator.tu@smds',
      kataSandi: 'rahasia1',
      peran: Peran.operatorTu,
    ),
    FixtureAkun(
      identitas: 'admin.sekolah@smds',
      kataSandi: 'rahasia2',
      peran: Peran.adminSekolah,
    ),
    FixtureAkun(
      identitas: 'super.admin@smds',
      kataSandi: 'rahasia3',
      peran: Peran.superAdmin,
    ),
  ];
}
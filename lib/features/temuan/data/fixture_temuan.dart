import '../models/temuan.dart';

/// Daftar perbaikan (Fase 2). Tiga prioritas yang perilakunya berbeda (§5.12)
/// semuanya terwakili, termasuk satu TINGGI yang diabaikan oleh SUPER_ADMIN
/// dengan alasan dan satu yang sudah diperbaiki sistem.
///
/// `sumber` memakai penanda batch/validasi operasional; dokumen tidak
/// mendaftar himpunan sumber yang sah (pilot-audit B13), jadi fixture
/// menulisnya sebagai teks.
abstract final class FixtureTemuan {
  static final tinggiTerbuka = Temuan(
    id: 'tm-001',
    siswaId: 's-007',
    field: 'nik',
    nilaiSekarang: '35071222021000070',
    prioritas: PrioritasTemuan.tinggi,
    status: StatusTemuan.terbuka,
    sumber: 'impor B-2026-014',
    nilaiUsulan: '3507122202100007',
    ditemukanPada: DateTime.utc(2026, 10, 14, 2, 5),
  );

  static final sedangTerbuka = Temuan(
    id: 'tm-002',
    siswaId: 's-002',
    field: 'tempatLahir',
    nilaiSekarang: 'Lawang',
    nilaiUsulan: 'Kabupaten Malang',
    prioritas: PrioritasTemuan.sedang,
    status: StatusTemuan.terbuka,
    sumber: 'validasi aktivasi',
    ditemukanPada: DateTime.utc(2026, 10, 14, 2, 5),
  );

  static final rendahTerbuka = Temuan(
    id: 'tm-003',
    siswaId: 's-001',
    field: 'alias',
    nilaiSekarang: 'Nayla Prasetyo',
    prioritas: PrioritasTemuan.rendah,
    status: StatusTemuan.terbuka,
    sumber: 'penamaan ganda',
    ditemukanPada: DateTime.utc(2026, 9, 2, 1, 40),
  );

  /// Diabaikan — hanya SUPER_ADMIN, dengan alasan (§5.12).
  static final tinggiDiabaikan = Temuan(
    id: 'tm-004',
    siswaId: 's-008',
    field: 'nis',
    nilaiSekarang: '2411180',
    nilaiUsulan: '241118',
    prioritas: PrioritasTemuan.tinggi,
    status: StatusTemuan.diabaikan,
    sumber: 'impor B-2024-003',
    ditemukanPada: DateTime.utc(2024, 8, 20, 3, 0),
    alasanAbaikan:
        'Nomor lama masih tercetak di buku klapper fisik; '
        'dibetulkan pada periode berikut',
    diabaikanOleh: 'super.admin@smds',
  );

  static final sudahDiperbaiki = Temuan(
    id: 'tm-005',
    siswaId: 's-004',
    field: 'nomorKlapper',
    nilaiSekarang: '044',
    prioritas: PrioritasTemuan.sedang,
    status: StatusTemuan.diperbaiki,
    sumber: 'validasi kelulusan',
    ditemukanPada: DateTime.utc(2025, 1, 9, 2, 30),
  );

  static final semua = [
    tinggiTerbuka,
    sedangTerbuka,
    rendahTerbuka,
    tinggiDiabaikan,
    sudahDiperbaiki,
  ];

  /// Yang menahan aktivasi dan snapshot resmi (§5.12, §7.6) — bukan daftar
  /// prioritas TINGGI: yang sudah diabaikan atau diperbaiki tidak menahan.
  static final memblokir = [
    for (final t in semua)
      if (t.memblokirAktivasi) t,
  ];
}

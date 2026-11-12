import '../models/kelas.dart';

/// Master data periode (Fase 2). Rantai rombel dibuat konsisten dengan
/// `FixtureSiswa`: angkatan menentukan kelas pada tiap tahun ajaran, dan
/// penempatan terakhir yang masih terbuka adalah `rombelKini` siswa itu.
abstract final class FixtureKelas {
  static const ta2223 = TahunAjaran(mulai: 2022, selesai: 2023, ditutup: true);
  static const ta2324 = TahunAjaran(mulai: 2023, selesai: 2024, ditutup: true);
  static const ta2425 = TahunAjaran(mulai: 2024, selesai: 2025, ditutup: true);
  static const ta2526 = TahunAjaran(mulai: 2025, selesai: 2026, ditutup: true);
  static const ta2627 = TahunAjaran(mulai: 2026, selesai: 2027);

  static const tahunAjaran = [ta2223, ta2324, ta2425, ta2526, ta2627];

  static const rombel = [
    Rombel(
      id: 'r-2223-x-tkr2',
      nama: 'X TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2223,
    ),
    Rombel(
      id: 'r-2324-x-tkr3',
      nama: 'X TKR 3',
      jurusan: 'TKR',
      tahunAjaran: ta2324,
    ),
    Rombel(
      id: 'r-2324-xi-tkr2',
      nama: 'XI TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2324,
    ),
    Rombel(
      id: 'r-2425-x-tkr1',
      nama: 'X TKR 1',
      jurusan: 'TKR',
      tahunAjaran: ta2425,
    ),
    Rombel(
      id: 'r-2425-x-tkr2',
      nama: 'X TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2425,
    ),
    Rombel(
      id: 'r-2425-xii-tkr2',
      nama: 'XII TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2425,
    ),
    Rombel(
      id: 'r-2425-xi-tkr3',
      nama: 'XI TKR 3',
      jurusan: 'TKR',
      tahunAjaran: ta2425,
    ),
    Rombel(
      id: 'r-2526-xi-tkr1',
      nama: 'XI TKR 1',
      jurusan: 'TKR',
      tahunAjaran: ta2526,
    ),
    Rombel(
      id: 'r-2526-xi-tkr2',
      nama: 'XI TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2526,
    ),
    Rombel(
      id: 'r-2627-x-tkr3',
      nama: 'X TKR 3',
      jurusan: 'TKR',
      tahunAjaran: ta2627,
    ),
    Rombel(
      id: 'r-2627-xii-tkr1',
      nama: 'XII TKR 1',
      jurusan: 'TKR',
      tahunAjaran: ta2627,
    ),
    Rombel(
      id: 'r-2627-xii-tkr2',
      nama: 'XII TKR 2',
      jurusan: 'TKR',
      tahunAjaran: ta2627,
    ),
  ];

  static final penempatan = [
    // Dewi Anggraini — angkatan 2022, lulus 2025/6/6. Penempatan terakhirnya
    // tidak punya hasil kenaikan karena kelulusan datang dari tabel
    // kelulusan, bukan dari riwayat kelas (§4.3).
    _p(
      'pn-001',
      's-003',
      'r-2223-x-tkr2',
      DateTime(2022, 7, 11),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2023, 6, 30),
    ),
    _p(
      'pn-002',
      's-003',
      'r-2324-xi-tkr2',
      DateTime(2023, 7, 17),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2024, 6, 28),
    ),
    _p(
      'pn-003',
      's-003',
      'r-2425-xii-tkr2',
      DateTime(2024, 7, 15),
      selesai: DateTime(2025, 6, 6),
    ),

    // Ahmad Fauzan Ramadhan — putus sekolah; penempatannya ditutup oleh event
    // status, bukan oleh kenaikan (§5.9, AC-04).
    _p(
      'pn-004',
      's-004',
      'r-2324-x-tkr3',
      DateTime(2023, 7, 17),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2024, 6, 28),
    ),
    _p(
      'pn-005',
      's-004',
      'r-2425-xi-tkr3',
      DateTime(2024, 7, 15),
      selesai: DateTime(2025, 2, 3),
    ),

    // Nayla Nurhaliza Prasetyo — angkatan 2024, TKR 1.
    _p(
      'pn-006',
      's-001',
      'r-2425-x-tkr1',
      DateTime(2024, 7, 15),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2025, 6, 30),
    ),
    _p(
      'pn-007',
      's-001',
      'r-2526-xi-tkr1',
      DateTime(2025, 7, 14),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2026, 6, 30),
    ),
    _p('pn-008', 's-001', 'r-2627-xii-tkr1', DateTime(2026, 7, 13)),

    // TKR 2 angkatan 2024 — tiga siswa, satu di antaranya cuti. Cuti tidak
    // menutup penempatan, jadi barisnya tetap aktif (bandingkan dengan
    // penempatan s-004 yang ditutup event putus sekolah).
    _p(
      'pn-009',
      's-007',
      'r-2425-x-tkr2',
      DateTime(2024, 7, 15),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2025, 6, 30),
    ),
    _p(
      'pn-010',
      's-008',
      'r-2425-x-tkr2',
      DateTime(2024, 7, 15),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2025, 6, 30),
    ),
    _p(
      'pn-011',
      's-009',
      'r-2425-x-tkr2',
      DateTime(2024, 7, 15),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2025, 6, 30),
    ),
    _p(
      'pn-012',
      's-007',
      'r-2526-xi-tkr2',
      DateTime(2025, 7, 14),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2026, 6, 30),
    ),
    _p(
      'pn-013',
      's-008',
      'r-2526-xi-tkr2',
      DateTime(2025, 7, 14),
      hasil: HasilKenaikan.naik,
      selesai: DateTime(2026, 6, 30),
    ),
    _p('pn-014', 's-007', 'r-2627-xii-tkr2', DateTime(2026, 7, 13)),
    _p('pn-015', 's-008', 'r-2627-xii-tkr2', DateTime(2026, 7, 13)),
    _p('pn-016', 's-009', 'r-2627-xii-tkr2', DateTime(2026, 7, 13)),

    // Rafiq Hidayat Wibowo — baru masuk 2026/2027, belum ada hasil.
    _p('pn-017', 's-002', 'r-2627-x-tkr3', DateTime(2026, 7, 13)),
  ];

  static Penempatan? aktifUntuk(String siswaId) {
    for (final p in penempatan) {
      if (p.siswaId == siswaId && p.aktif) return p;
    }
    return null;
  }

  static Penempatan _p(
    String id,
    String siswaId,
    String rombelId,
    DateTime mulai, {
    HasilKenaikan? hasil,
    DateTime? selesai,
  }) => Penempatan(
    id: id,
    siswaId: siswaId,
    rombelId: rombelId,
    mulai: mulai,
    hasil: hasil,
    selesai: selesai,
  );
}

import '../../../design_system/components/klapper_status_map.dart'
    show SiswaStatus;
import '../../kelas/data/fixture_kelas.dart';
import '../../kelas/models/kelas.dart' show HasilKenaikan;
import '../../klapper/models/klapper.dart' show JalurVersiKlapper;
import '../models/pengajuan.dart';

/// Antrean persetujuan (Fase 2). Empat keadaan yang harus terlihat di layar
/// §6.6 ada di sini: menunggu, disetujui per kelompok, ditolak dengan catatan,
/// dan satu pengajuan yang pembuatnya sendiri tidak boleh menyetujuinya
/// (AC-03).
abstract final class FixturePengajuan {
  static final menunggu = PengajuanStatus(
    id: 'pg-001',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 11, 2, 1, 30),
    siswaId: 's-001',
    dari: SiswaStatus.aktif,
    ke: SiswaStatus.cuti,
    tanggalEfektif: DateTime(2026, 12, 1), // Selasa
    alasan: 'Cuti satu semester karena alasan keluarga',
  );

  static final disetujuiKelompok1 = PengajuanStatus(
    id: 'pg-002',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 10, 12, 2, 0),
    keputusan: KeputusanPersetujuan(
      jenis: JenisKeputusan.setuju,
      aktor: 'super.admin2@smds',
      waktu: DateTime.utc(2026, 10, 20, 2, 45),
      kelompokId: 'kg-001',
    ),
    siswaId: 's-009',
    dari: SiswaStatus.cuti,
    ke: SiswaStatus.aktif,
    tanggalEfektif: DateTime(2026, 11, 2), // Senin
    alasan: 'Kembali dari cuti kesehatan',
    nomorDokumen: '421.5/201/SMK-2-SGR/2026',
  );

  static final disetujuiKelompok2 = PengajuanStatus(
    id: 'pg-003',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 10, 12, 2, 5),
    keputusan: KeputusanPersetujuan(
      jenis: JenisKeputusan.setuju,
      aktor: 'super.admin2@smds',
      waktu: DateTime.utc(2026, 10, 20, 2, 45),
      kelompokId: 'kg-001',
    ),
    siswaId: 's-007',
    dari: SiswaStatus.aktif,
    ke: SiswaStatus.pindahKeluar,
    tanggalEfektif: DateTime(2026, 11, 2), // Senin
    alasan: 'Pindah sekolah ke SMK Negeri 1 Batu',
    nomorDokumen: '421.5/202/SMK-2-SGR/2026',
  );

  static final ditolak = PengajuanStatus(
    id: 'pg-006',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 9, 28, 1, 50),
    keputusan: KeputusanPersetujuan(
      jenis: JenisKeputusan.tolak,
      aktor: 'super.admin2@smds',
      waktu: DateTime.utc(2026, 10, 2, 2, 10),
      catatan: 'Lembar persetujuan kepala sekolah belum bertanda tangan',
    ),
    siswaId: 's-008',
    dari: SiswaStatus.aktif,
    ke: SiswaStatus.mengundurkanDiri,
    tanggalEfektif: DateTime(2026, 10, 5), // Senin
    alasan: 'Pengunduran diri diminta orang tua',
  );

  /// §5.4: koreksi klapper harus disetujui SUPER_ADMIN lain (AC-74).
  static final klapperDikoreksi = PengajuanKlapper(
    id: 'pg-004',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 10, 5, 1, 20),
    versiId: 'kl-2024-v3',
    angkatan: '2024',
    jalur: JalurVersiKlapper.koreksi,
  );

  /// Kenaikan kelas massal 2025/2026 → 2026/2027 — kelompoknya sendiri
  /// (AC-45). Satu siswa tinggal; yang lain naik ke rombel berikutnya.
  static final kenaikan = PengajuanKenaikan(
    id: 'pg-005',
    pembuat: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 6, 22, 2, 0),
    dariTahunAjaran: FixtureKelas.ta2526,
    keTahunAjaran: FixtureKelas.ta2627,
    anggota: const [
      KenaikanAnggota(
        siswaId: 's-001',
        dariRombelId: 'r-2526-xi-tkr1',
        keRombelId: 'r-2627-xii-tkr1',
        hasil: HasilKenaikan.naik,
      ),
      KenaikanAnggota(
        siswaId: 's-007',
        dariRombelId: 'r-2526-xi-tkr2',
        keRombelId: 'r-2627-xii-tkr2',
        hasil: HasilKenaikan.naik,
      ),
      KenaikanAnggota(
        siswaId: 's-008',
        dariRombelId: 'r-2526-xi-tkr2',
        keRombelId: 'r-2627-xi-tkr2',
        hasil: HasilKenaikan.tinggal,
      ),
    ],
  );

  static final semua = [
    menunggu,
    disetujuiKelompok1,
    disetujuiKelompok2,
    ditolak,
    klapperDikoreksi,
    kenaikan,
  ];

  /// Kelompok yang terbentuk dari dua event status sejenis — §5.5 langkah 2:
  /// satu SK, satu tanggal.
  static final kelompok = KelompokPersetujuan.dari(
    [disetujuiKelompok1, disetujuiKelompok2],
    id: 'kg-001',
    nomorSk: '421.5/101/SMK-2-SGR/2026',
    tanggal: DateTime(2026, 10, 20), // Senin
  );

  static final kelompokKenaikan = KelompokPersetujuan(
    id: 'kg-002',
    nomorSk: '421.5/102/SMK-2-SGR/2026',
    tanggal: DateTime(2026, 7, 1), // Rabu
    jenis: JenisObjekPersetujuan.kenaikan,
    anggotaId: const ['pg-005'],
  );

  static final semuaKelompok = [kelompok, kelompokKenaikan];
}

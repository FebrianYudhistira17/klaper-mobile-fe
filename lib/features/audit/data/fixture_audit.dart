import '../../../core/peran.dart';
import '../models/audit.dart';

/// Log append-only (Fase 2). Baris-barisnya menutup aksi yang punya rujukan
/// dokumen, termasuk satu entri `bacaSensitif` yang bentuknya dibuat oleh
/// konstruktor khusus supaya aturan "tepat satu entri per reveal" (AC-69)
/// tidak bergantung pada kehati-hatian pemanggil.
abstract final class FixtureAudit {
  static final revealNik = AuditEntry.bacaSensitif(
    id: 'ad-001',
    waktu: DateTime.utc(2026, 11, 3, 2, 11),
    aktor: 'operator.tu@smds',
    peranAktor: Peran.operatorTu,
    siswaId: 's-001',
    field: 'nik',
  );

  static final gantiAlamat = AuditEntry(
    id: 'ad-002',
    waktu: DateTime.utc(2026, 11, 2, 2, 40),
    aktor: 'operator.tu@smds',
    peranAktor: Peran.operatorTu,
    entitas: 'siswa',
    entitasId: 's-001',
    aksi: AksiAudit.ubah,
    perubahan: const [
      PerubahanAudit(
        field: 'detailJalan',
        sensitif: false,
        sebelum: 'Jl. Cengbiring No. 3',
        sesudah: 'Jl. Cengbiring No. 3A',
      ),
    ],
  );

  /// Satu entri approval kelompok (AC-22) — audit per event tetap ditulis
  /// terpisah, jadi `perubahan` di sini kosong.
  static final setujuiKelompok = AuditEntry(
    id: 'ad-003',
    waktu: DateTime.utc(2026, 10, 20, 2, 45),
    aktor: 'super.admin2@smds',
    peranAktor: Peran.superAdmin,
    entitas: 'kelompok_persetujuan',
    entitasId: 'kg-001',
    aksi: AksiAudit.setujui,
    nomorDokumen: '421.5/101/SMK-2-SGR/2026',
  );

  /// Entri milik SUPER_ADMIN — tidak muncul untuk ADMIN_SEKOLAH (§6.7), dan
  /// alasannya wajib ada (§5.8, §7.2).
  static final anonimisasi = AuditEntry(
    id: 'ad-004',
    waktu: DateTime.utc(2026, 10, 8, 3, 5),
    aktor: 'super.admin@smds',
    peranAktor: Peran.superAdmin,
    entitas: 'siswa',
    entitasId: 's-005',
    aksi: AksiAudit.anonimisasi,
    perubahan: const [
      PerubahanAudit(
        field: 'nama',
        sensitif: true,
        sebelum: 'Sulastri Wulandari',
        sesudah: 'SISWA-000123',
      ),
      PerubahanAudit(
        field: 'nis',
        sensitif: true,
        sebelum: '211045',
        versiEnkripsi: 3,
      ),
    ],
    alasan: 'Permintaan tertulis subjek data, kategori A (§5.8)',
  );

  static final mergeDuplikat = AuditEntry(
    id: 'ad-005',
    waktu: DateTime.utc(2026, 10, 19, 2, 20),
    aktor: 'operator.tu@smds',
    peranAktor: Peran.operatorTu,
    entitas: 'siswa',
    entitasId: 's-006',
    aksi: AksiAudit.merge,
    perubahan: const [
      PerubahanAudit(field: 'survivorId', sensitif: false, sesudah: 's-002'),
    ],
    alasan: 'Satu orang, dua NIS dari batch impor berbeda (§5.7)',
  );

  /// Audit tercatat saat berkas diunduh, bukan saat job dibuat (§5.13).
  static final unduhEkspor = AuditEntry(
    id: 'ad-006',
    waktu: DateTime.utc(2026, 11, 1, 7, 2),
    aktor: 'admin.sekolah@smds',
    peranAktor: Peran.adminSekolah,
    entitas: 'ekspor',
    entitasId: 'ex-2026-11-01',
    aksi: AksiAudit.unduh,
  );

  static final semua = [
    revealNik,
    gantiAlamat,
    setujuiKelompok,
    anonimisasi,
    mergeDuplikat,
    unduhEkspor,
  ];

  /// Versi yang dilihat ADMIN_SEKOLAH — tanpa entri milik SUPER_ADMIN, dan
  /// jumlahnya sengaja bisa dihitung supaya layar bisa menyebut pembatasannya
  /// alih-alih menampilkan daftar kosong (§6.7).
  static final untukAdminSekolah = [
    for (final e in semua)
      if (e.tampilUntuk(Peran.adminSekolah)) e,
  ];
}

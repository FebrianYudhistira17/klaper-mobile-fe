import '../../../design_system/components/klapper_status_map.dart'
    show SiswaStatus;
import '../models/klapper.dart';

/// Klapper fixture (Fase 2). Nomor ditulis apa adanya — `15a` adalah sisipan,
/// bukan 15.1 dan bukan 16 (ux.md §3).
///
/// Rantainya sengaja lengkap supaya §5.4 teruji: versi 1 sah → versi 2 sah
/// berupa suplemen → versi 3 koreksi yang masih menunggu pengesahan. Versi
/// lama tidak pernah berhenti bisa diunduh, jadi ketiganya tetap ada.
abstract final class FixtureKlapper {
  static final v2024_1 = VersiKlapper(
    id: 'kl-2024-v1',
    angkatan: '2024',
    mode: ModeKlapper.angkatan,
    nomorVersi: 1,
    keadaan: KeadaanVersiKlapper.sah,
    jalur: JalurVersiKlapper.baru,
    hashKontenSha256:
        '500b19e1397e17d92a4c8160750078042b0daa13b7b221eb8926429218a621e0',
    hashBerkasSha256:
        '3fab540762bb82d8bd3a2530712bbd6f0652cf4b262ad6d7b930f73eef308a33',
    nomorNaskah: '421.5/088/SMK-2-SGR/2024',
    diajukanOleh: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2024, 8, 1, 3, 0),
    disahkanOleh: 'super.admin@smds',
    disahkanPada: DateTime.utc(2024, 8, 5, 2, 30),
    baris: const [
      KlapperBaris(
        nomor: '014',
        siswaId: 's-007',
        nis: '241112',
        nisn: '0074512389',
        nama: 'Bagas Alfarizqi Santoso',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '015',
        siswaId: 's-008',
        nis: '241118',
        nisn: '0074598120',
        nama: 'Keisha Aulia Rahman',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '016',
        siswaId: 's-009',
        nis: '241123',
        nisn: '0074523901',
        nama: 'Taufik Hidayatullah',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.cuti,
      ),
    ],
  );

  /// Suplemen: seluruh baris lama + satu baris tambahan (§5.4). Nomor lama
  /// dibekukan, sisipan masuk di antara `015` dan `016`.
  static final v2024_2 = VersiKlapper(
    id: 'kl-2024-v2',
    angkatan: '2024',
    mode: ModeKlapper.angkatan,
    nomorVersi: 2,
    keadaan: KeadaanVersiKlapper.sah,
    jalur: JalurVersiKlapper.suplemen,
    menunjukVersiId: 'kl-2024-v1',
    hashKontenSha256:
        '677e9c4b1ca64834beb6654bd78c9f2dd93081460f721622a4e1dbb477425c9d',
    hashBerkasSha256:
        '3fab540762bb82d8bd3a2530712bbd6f0652cf4b262ad6d7b930f73eef308a33',
    nomorNaskah: '421.5/088/SMK-2-SGR/2024',
    diajukanOleh: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2025, 1, 13, 2, 15),
    disahkanOleh: 'super.admin2@smds',
    disahkanPada: DateTime.utc(2025, 1, 17, 3, 40),
    baris: const [
      KlapperBaris(
        nomor: '014',
        siswaId: 's-007',
        nis: '241112',
        nisn: '0074512389',
        nama: 'Bagas Alfarizqi Santoso',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '015',
        siswaId: 's-008',
        nis: '241118',
        nisn: '0074598120',
        nama: 'Keisha Aulia Rahman',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '15a',
        siswaId: 's-001',
        nis: '241107',
        nisn: '0071234567',
        nama: 'Nayla Nurhaliza Prasetyo',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '016',
        siswaId: 's-009',
        nis: '241123',
        nisn: '0074523901',
        nama: 'Taufik Hidayatullah',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.cuti,
      ),
    ],
  );

  /// Koreksi isi: ejaan nama diperbaiki, nomor dan keanggotaan tidak bergerak.
  /// Masih `diajukan` — §5.4 mensyaratkan SUPER_ADMIN lain, jadi ia menunggu
  /// di antrean (`pg-004`).
  static final v2024_3 = VersiKlapper(
    id: 'kl-2024-v3',
    angkatan: '2024',
    mode: ModeKlapper.angkatan,
    nomorVersi: 3,
    keadaan: KeadaanVersiKlapper.diajukan,
    jalur: JalurVersiKlapper.koreksi,
    menunjukVersiId: 'kl-2024-v2',
    hashKontenSha256:
        'ec1b0ca48e3c7268a40c650cfcdbdc4cea6e97ab8fe003b9c492c29d26dff771',
    nomorNaskah: '421.5/088/SMK-2-SGR/2024',
    diajukanOleh: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2026, 10, 5, 1, 20),
    baris: const [
      KlapperBaris(
        nomor: '014',
        siswaId: 's-007',
        nis: '241112',
        nisn: '0074512389',
        nama: 'Bagas Alfarizi Santoso',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '015',
        siswaId: 's-008',
        nis: '241118',
        nisn: '0074598120',
        nama: 'Keisha Aulia Rahman',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '15a',
        siswaId: 's-001',
        nis: '241107',
        nisn: '0071234567',
        nama: 'Nayla Nurhaliza Prasetyo',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.aktif,
      ),
      KlapperBaris(
        nomor: '016',
        siswaId: 's-009',
        nis: '241123',
        nisn: '0074523901',
        nama: 'Taufik Hidayatullah',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.cuti,
      ),
    ],
  );

  /// Mode abjad — judul cetaknya bentuk kedua §5.3 langkah 1.
  static final v2023AbjadA = VersiKlapper(
    id: 'kl-2023-abjad-a',
    angkatan: '2023',
    mode: ModeKlapper.abjad,
    huruf: 'A',
    nomorVersi: 1,
    keadaan: KeadaanVersiKlapper.sah,
    jalur: JalurVersiKlapper.baru,
    hashKontenSha256:
        'da77c2cac6070ead4d1b2ae30f53484756240b91c6588ca0e86d52849ca82253',
    hashBerkasSha256:
        'cced9b0c64cf2171410e8b24c28441c914bc32fb44f0c7b7be4df9e3193641a7',
    nomorNaskah: '421.5/041/SMK-2-SGR/2023',
    diajukanOleh: 'operator.tu@smds',
    diajukanPada: DateTime.utc(2023, 9, 4, 2, 0),
    disahkanOleh: 'super.admin@smds',
    disahkanPada: DateTime.utc(2023, 9, 8, 3, 10),
    baris: const [
      KlapperBaris(
        nomor: '044',
        siswaId: 's-004',
        nis: '231088',
        nisn: '0064512390',
        nama: 'Ahmad Fauzan Ramadhan',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.putusSekolah,
      ),
    ],
  );

  /// Angkatan 2026 — draf, belum terkunci, berkasnya belum pernah dihitung.
  static const v2026Draf = VersiKlapper(
    id: 'kl-2026-v1',
    angkatan: '2026',
    mode: ModeKlapper.angkatan,
    nomorVersi: 1,
    keadaan: KeadaanVersiKlapper.draf,
    jalur: JalurVersiKlapper.baru,
    hashKontenSha256:
        '563a49ef1eb16534e95d523f765b2cbbe082e58d65be84c6ea71da6ac8553948',
    baris: [
      KlapperBaris(
        nomor: '001',
        siswaId: 's-002',
        nis: '261145',
        nisn: '0098765432',
        nama: 'Rafiq Hidayat Wibowo',
        jurusanMasuk: 'TKR',
        status: SiswaStatus.calon,
      ),
    ],
  );

  static final semua = [v2024_1, v2024_2, v2024_3, v2023AbjadA, v2026Draf];

  /// Versi kini per angkatan+mode — §5.4: versi lama tidak pernah berhenti
  /// menjadi yang bisa diunduh, jadi daftar ini bukan pengganti `semua`.
  static VersiKlapper? kini(
    String angkatan, {
    ModeKlapper mode = ModeKlapper.angkatan,
  }) {
    VersiKlapper? terbaik;
    for (final v in semua) {
      if (v.angkatan != angkatan || v.mode != mode) continue;
      if (terbaik == null || v.nomorVersi > terbaik.nomorVersi) terbaik = v;
    }
    return terbaik;
  }
}

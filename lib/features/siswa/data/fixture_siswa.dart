import '../models/siswa.dart';

/// Fixture data realistis (Fase 0 → dilengkapi Fase 2). Nama Indonesia benar;
/// NISN 10 digit; hari pada setiap tanggal sudah diverifikasi kalender
/// (DESIGN.md §10, UX.md §15).
///
/// Konsistensi yang dijaga di sini bukan mania rapi: angkatan 2024 pada tahun
/// ajaran 2026/2027 duduk di kelas **XII**, dan baris yang bilang lain akan
/// membuat layar pilot menunjukkan data yang mustahil.
abstract final class FixtureSiswa {
  static final aktif = Siswa(
    id: 's-001',
    nama: 'Nayla Nurhaliza Prasetyo',
    alias: 'Nayla Prasetyo',
    nis: '241107',
    nisn: '0071234567',
    nik: '3507124503100001',
    tempatLahir: 'Singosari',
    tanggalLahir: DateTime(2010, 5, 3), // Senin
    jenisKelamin: 'Perempuan',
    status: SiswaStatus.aktif,
    statusEfektifSejak: DateTime(2024, 7, 15), // Senin
    rombelKini: 'XII TKR 1',
    tahunAjaranKini: '2026/2027',
    nomorKlapper: '15a',
    angkatan: '2024',
    terverifikasi: true,
    wali: const [
      Wali(
        nama: 'Bambang Prasetyo',
        hubungan: 'Ayah',
        nik: '3507120503780002',
        berbagiDengan: 1,
      ),
      Wali(
        nama: 'Sri Wahyuni',
        hubungan: 'Ibu',
        nik: '3507126001820006',
        berbagiDengan: 1,
      ),
    ],
    alamat: [
      Alamat(
        id: 'al-001',
        siswaId: 's-001',
        mulai: DateTime(2020, 1, 1), // Rabu
        detailJalan: 'Jl. Anggrek No. 12, Purwodadi',
        wilayah: 'Kecamatan Singosari',
        selesai: DateTime(2024, 6, 30), // Minggu — akhir tahun ajaran
      ),
      Alamat(
        id: 'al-002',
        siswaId: 's-001',
        mulai: DateTime(2024, 7, 1), // Senin
        detailJalan: 'Jl. Cengbiring No. 3, Purwodadi',
        wilayah: 'Kecamatan Singosari',
      ),
    ],
    atribut: const [
      NilaiAtribut(definisiId: 'at-001', versi: 2, nilai: 'Ahlul Bait'),
      NilaiAtribut(definisiId: 'at-002', versi: 1, nilai: 'TLDN'),
    ],
    statusRiwayat: [
      StatusEvent(
        nomor: 4021,
        status: SiswaStatus.aktif,
        tanggalEfektif: DateTime(2024, 7, 15), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Aktivasi awal setelah penempatan rombel pertama',
        nomorDokumen: '421.5/112/SMK-2-SGR/2024',
      ),
      StatusEvent(
        nomor: 3988,
        status: SiswaStatus.calon,
        tanggalEfektif: DateTime(2024, 7, 8), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Terdaftar dari buku klapper fisik kelas X TKR 1',
      ),
    ],
  );

  /// Nomor klapper belum terbit — keterangan eksplisit UI (UX.md §5.1).
  static final calonTanpaKlapper = Siswa(
    id: 's-002',
    nama: 'Rafiq Hidayat Wibowo',
    nis: '261145',
    nisn: '0098765432',
    nik: '3507120608120003',
    tempatLahir: 'Lawang',
    tanggalLahir: DateTime(2012, 8, 6), // Senin
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.calon,
    statusEfektifSejak: DateTime(2026, 7, 13), // Senin
    rombelKini: 'X TKR 3',
    tahunAjaranKini: '2026/2027',
    angkatan: '2026',
    wali: const [
      Wali(nama: 'Sri Wiyati', hubungan: 'Ibu', nik: '3507124401850004'),
    ],
    alamat: [
      Alamat(
        id: 'al-003',
        siswaId: 's-002',
        mulai: DateTime(2026, 7, 13), // Senin
        detailJalan: 'Jl. Raya Sumberkembar No. 45',
        wilayah: 'Kecamatan Lawang',
      ),
    ],
    statusRiwayat: [
      StatusEvent(
        nomor: 4402,
        status: SiswaStatus.calon,
        tanggalEfektif: DateTime(2026, 7, 13), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Pendaftaran siswa baru tahun ajaran 2026/2027',
      ),
    ],
  );

  /// Riwayat status kosong → empty state timeline.
  static final lulusTanpaRiwayat = Siswa(
    id: 's-003',
    nama: 'Dewi Anggraini',
    nis: '191002',
    nisn: '0034567891',
    tempatLahir: 'Malang',
    tanggalLahir: DateTime(2003, 11, 17), // Senin
    jenisKelamin: 'Perempuan',
    status: SiswaStatus.lulus,
    statusEfektifSejak: DateTime(2025, 6, 6), // Jumat
    angkatan: '2022',
    nomorKlapper: '087',
  );

  /// Putus sekolah dengan satu event SUPERSEDED (UX.md §9.2).
  static final putusDenganKoreksi = Siswa(
    id: 's-004',
    nama: 'Ahmad Fauzan Ramadhan',
    nis: '231088',
    nisn: '0064512390',
    nik: '3507121201090005',
    tempatLahir: 'Singosari',
    tanggalLahir: DateTime(2009, 1, 12), // Senin
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.putusSekolah,
    statusEfektifSejak: DateTime(2025, 2, 3), // Senin
    angkatan: '2023',
    nomorKlapper: '044',
    // NIS diterbitkan ulang saat penempatan ulang 2023; pencarian harus tetap
    // menemukan siswa ini lewat nomor lama (ux.md §5.11, AC-34).
    nisLama: const ['230144'],
    statusRiwayat: [
      StatusEvent(
        nomor: 4100,
        status: SiswaStatus.putusSekolah,
        tanggalEfektif: DateTime(2025, 2, 3), // Senin
        aktor: 'admin.sekolah@smds',
        alasan: 'Koreksi tanggal efektif event #4097 (salin dari log harian)',
        nomorDokumen: '421.5/019/SMK-2-SGR/2025',
      ),
      StatusEvent(
        nomor: 4097,
        status: SiswaStatus.putusSekolah,
        tanggalEfektif: DateTime(2025, 1, 20), // Senin
        aktor: 'admin.sekolah@smds',
        alasan: 'Tidak ada kabar selama tiga bulan berturut-turut',
        keadaan: EventKeadaan.superseded,
        digantikanOleh: 4100,
      ),
    ],
  );

  /// Hasil anonimisasi (UX.md §5.8): nama menjadi pseudonim, NIS digantikan
  /// hash-nya yang dipertahankan, dan kolom teks yang tidak diperlukan lagi
  /// dibiarkan kosong — bukan diisi penanda.
  ///
  /// Kategori §5.8 (A/B/C) menentukan field mana yang *boleh* dibersihkan,
  /// tetapi tidak ada dokumen yang mendaftar field mana yang *bersih* setelah
  /// eksekusi per kategori; baris ini memakai bentuk minimum yang disebut
  /// eksplisit di §5.8. Sisanya pertanyaan terbuka (pilot-audit B14).
  static final anonim = Siswa(
    id: 's-005',
    nama: 'SISWA-000123',
    nis: '',
    nisn: '',
    tempatLahir: '',
    tanggalLahir: DateTime(2006, 3, 20), // Senin
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.calon,
    statusEfektifSejak: DateTime(2021, 7, 12), // Senin
    keadaan: KeadaanRekaman.anonim,
    hashNis: '0333cfc224e9a8f7de760978883cec50d9aedd9d48be97fdf46686107de2f1e2',
  );

  /// Diarsipkan lewat merge (§5.7 langkah 6) — tetap ada, tidak muncul di
  /// pencarian dan laporan, dan menunjuk survivor (§11.8).
  static final arsipHasilMerge = Siswa(
    id: 's-006',
    nama: 'Rafiq Hidayat',
    nis: '261151',
    nisn: '0098765432',
    tempatLahir: 'Lawang',
    tanggalLahir: DateTime(2012, 8, 6), // Senin — kembar dengan s-002
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.calon,
    statusEfektifSejak: DateTime(2026, 7, 13), // Senin
    angkatan: '2026',
    keadaan: KeadaanRekaman.arsip,
    survivorId: 's-002',
  );

  /// Baris klapper biasa tanpa sisipan — angkatan 2024, satu rombel dengan
  /// klapper fixture (s-001 duduk di TKR 1, tiga siswa ini di TKR 2).
  static final kelasXiiLain = Siswa(
    id: 's-007',
    nama: 'Bagas Alfarizqi Santoso',
    nis: '241112',
    nisn: '0074512389',
    nik: '3507122202100007',
    tempatLahir: 'Singosari',
    tanggalLahir: DateTime(2010, 2, 22), // Senin
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.aktif,
    statusEfektifSejak: DateTime(2024, 7, 15), // Senin
    rombelKini: 'XII TKR 2',
    tahunAjaranKini: '2026/2027',
    nomorKlapper: '014',
    angkatan: '2024',
    terverifikasi: true,
    wali: const [
      Wali(nama: 'Agus Santoso', hubungan: 'Ayah', nik: '3507120804750011'),
    ],
    statusRiwayat: [
      StatusEvent(
        nomor: 4028,
        status: SiswaStatus.aktif,
        tanggalEfektif: DateTime(2024, 7, 15), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Aktivasi awal setelah penempatan rombel pertama',
        nomorDokumen: '421.5/112/SMK-2-SGR/2024',
      ),
    ],
  );

  /// Sepupu s-001 — dipakai untuk menguji wali bersama (AC-68). Nomor
  /// klappernya `015`, sedangkan s-001 `15a`: sisipan yang masuk di antara
  /// keduanya (ux.md §5.4 suplemen).
  static final kakakKelas = Siswa(
    id: 's-008',
    nama: 'Keisha Aulia Rahman',
    nis: '241118',
    nisn: '0074598120',
    nik: '3507121309100009',
    tempatLahir: 'Singosari',
    tanggalLahir: DateTime(2010, 9, 13), // Senin
    jenisKelamin: 'Perempuan',
    status: SiswaStatus.aktif,
    statusEfektifSejak: DateTime(2024, 7, 15), // Senin
    rombelKini: 'XII TKR 2',
    tahunAjaranKini: '2026/2027',
    nomorKlapper: '015',
    angkatan: '2024',
    terverifikasi: true,
    wali: const [
      Wali(
        nama: 'Bambang Prasetyo',
        hubungan: 'Ayah',
        nik: '3507120503780002',
        berbagiDengan: 1,
      ),
    ],
    statusRiwayat: [
      StatusEvent(
        nomor: 4032,
        status: SiswaStatus.aktif,
        tanggalEfektif: DateTime(2024, 7, 15), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Aktivasi awal setelah penempatan rombel pertama',
        nomorDokumen: '421.5/112/SMK-2-SGR/2024',
      ),
    ],
  );

  /// Satu-satunya baris CUTI — dipakai menguji status berperiode (amber, §9.1)
  /// dan bahwa cuti tidak menutup penempatan. Huruf awalnya setelah Nayla, jadi
  /// ia memegang nomor `016` dan sisipan `15a` masuk di antara keduanya.
  static final cuti = Siswa(
    id: 's-009',
    nama: 'Taufik Hidayatullah',
    nis: '241123',
    nisn: '0074523901',
    nik: '3507120112090010',
    tempatLahir: 'Pakis',
    tanggalLahir: DateTime(2009, 12, 1), // Selasa
    jenisKelamin: 'Laki-laki',
    status: SiswaStatus.cuti,
    statusEfektifSejak: DateTime(2026, 8, 17), // Senin
    rombelKini: 'XII TKR 2',
    tahunAjaranKini: '2026/2027',
    nomorKlapper: '016',
    angkatan: '2024',
    statusRiwayat: [
      StatusEvent(
        nomor: 4510,
        status: SiswaStatus.cuti,
        tanggalEfektif: DateTime(2026, 8, 17), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Cuti satu semester karena alasan kesehatan',
        nomorDokumen: '421.5/077/SMK-2-SGR/2026',
      ),
      StatusEvent(
        nomor: 4041,
        status: SiswaStatus.aktif,
        tanggalEfektif: DateTime(2024, 7, 15), // Senin
        aktor: 'operator.tu@smds',
        alasan: 'Aktivasi awal setelah penempatan rombel pertama',
      ),
    ],
  );

  /// Semua baris — termasuk yang tidak tampil, supaya test bisa menuntut
  /// [Siswa.tampilDiCarian] dan [Siswa.dihitungDiLaporan] bukan asumsi.
  static final semua = [
    aktif,
    calonTanpaKlapper,
    lulusTanpaRiwayat,
    putusDenganKoreksi,
    anonim,
    arsipHasilMerge,
    kelasXiiLain,
    kakakKelas,
    cuti,
  ];

  /// id yang boleh dicari: semuanya kecuali arsip (§11.8).
  static final tampilDiCarian = [
    for (final s in semua)
      if (s.tampilDiCarian) s,
  ];
}

/// Definisi kolom atribut fleksibel (§4.3 tab Atribut, PRD §3.3.11).
///
/// Hanya dua definisi yang bisa diturunkan dari dokumen tanpa mengarang tipe
/// nilai: keduanya contoh kolom yang disebut §5.8 sebagai field yang boleh
/// dianonimkan ("keterangan", "bahasa sehari-hari").
abstract final class FixtureAtribut {
  static const definisi = [
    DefinisiAtribut(
      id: 'at-001',
      label: 'Bahasa Sehari-hari',
      sensitif: false,
      versiAktif: 2,
    ),
    DefinisiAtribut(
      id: 'at-002',
      label: 'Keterangan',
      sensitif: true,
      versiAktif: 1,
    ),
  ];
}

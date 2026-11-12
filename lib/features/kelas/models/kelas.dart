import 'package:flutter/foundation.dart' show immutable;

import '../../../core/serialisasi.dart';

/// Tahun ajaran — unit periode di seluruh sistem (ux.md §5.10, §4.3).
///
/// [ditutup] adalah keadaan di belakang `409 TAHUN_AJARAN_TERKUNCI` (§8.3):
/// sesudahnya tidak ada penempatan, kenaikan, atau koreksi yang boleh menulis
/// ke tahun ajaran ini.
@immutable
class TahunAjaran {
  const TahunAjaran({
    required this.mulai,
    required this.selesai,
    this.ditutup = false,
  });

  factory TahunAjaran.fromJson(PetaJson m) => TahunAjaran(
    mulai: angkaWajib(m, 'mulai'),
    selesai: angkaWajib(m, 'selesai'),
    ditutup: flag(m, 'ditutup'),
  );

  final int mulai;
  final int selesai;
  final bool ditutup;

  /// `2024/2025` — bentuk yang dipakai fixture pilot. Prefiks "TA" adalah
  /// urusan layar (§4.3 menampilkannya sebagai "rombel + tahun ajaran").
  String get label => '$mulai/$selesai';

  PetaJson toJson() => {'mulai': mulai, 'selesai': selesai, 'ditutup': ditutup};

  TahunAjaran copyWith({int? mulai, int? selesai, bool? ditutup}) =>
      TahunAjaran(
        mulai: mulai ?? this.mulai,
        selesai: selesai ?? this.selesai,
        ditutup: ditutup ?? this.ditutup,
      );

  @override
  bool operator ==(Object other) =>
      other is TahunAjaran &&
      other.mulai == mulai &&
      other.selesai == selesai &&
      other.ditutup == ditutup;

  @override
  int get hashCode => Object.hash(mulai, selesai, ditutup);

  @override
  String toString() => 'TahunAjaran($label${ditutup ? ', ditutup' : ''})';
}

/// Rombongan belajar — baris master data yang dipilih pada penempatan awal
/// (ux.md §5.1 langkah 4) dan disiapkan ulang tiap tahun ajaran (§5.10).
///
/// [jurusan] sengaja `String`, bukan enum: dokumen menyebut kolom cetak
/// "Jurusan Masuk" (§5.3) dan chip filter "jurusan" (§5.11) tetapi tidak
/// pernah mendaftar jurusan yang sah. Master data jurusan adalah pertanyaan
/// untuk pemilik produk, bukan tempat mengarang kode.
@immutable
class Rombel {
  const Rombel({
    required this.id,
    required this.nama,
    required this.jurusan,
    required this.tahunAjaran,
  });

  factory Rombel.fromJson(PetaJson m) => Rombel(
    id: teksWajib(m, 'id'),
    nama: teksWajib(m, 'nama'),
    jurusan: teksWajib(m, 'jurusan'),
    tahunAjaran: TahunAjaran.fromJson(petaObjek(m, 'tahunAjaran')),
  );

  final String id;
  final String nama;
  final String jurusan;
  final TahunAjaran tahunAjaran;

  PetaJson toJson() => {
    'id': id,
    'nama': nama,
    'jurusan': jurusan,
    'tahunAjaran': tahunAjaran.toJson(),
  };

  Rombel copyWith({
    String? id,
    String? nama,
    String? jurusan,
    TahunAjaran? tahunAjaran,
  }) => Rombel(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    jurusan: jurusan ?? this.jurusan,
    tahunAjaran: tahunAjaran ?? this.tahunAjaran,
  );

  @override
  bool operator ==(Object other) =>
      other is Rombel &&
      other.id == id &&
      other.nama == nama &&
      other.jurusan == jurusan &&
      other.tahunAjaran == tahunAjaran;

  @override
  int get hashCode => Object.hash(id, nama, jurusan, tahunAjaran);

  @override
  String toString() => 'Rombel($nama · $jurusan · TA ${tahunAjaran.label})';
}

/// Hasil kenaikan kelas. Hanya dua nilai (ux.md §5.10: "NAIK / TINGGAL").
///
/// `lulus` tidak ada di sini — §4.3 menegaskan kelulusan datang dari tabel
/// kelulusan, bukan dari riwayat kelas, dan memasukkannya ke enum ini akan
/// membuat layar menganggap keduanya hal yang sama.
enum HasilKenaikan { naik, tinggal }

/// Satu baris "Riwayat Kelas" (ux.md §4.3): penempatan siswa pada satu
/// rombel, untuk satu tahun ajaran, dengan hasil kenaikan dan periode berlaku.
@immutable
class Penempatan {
  const Penempatan({
    required this.id,
    required this.siswaId,
    required this.rombelId,
    required this.mulai,
    this.hasil,
    this.selesai,
  });

  factory Penempatan.fromJson(PetaJson m) => Penempatan(
    id: teksWajib(m, 'id'),
    siswaId: teksWajib(m, 'siswaId'),
    rombelId: teksWajib(m, 'rombelId'),
    mulai: tanggalWajib(m, 'mulai'),
    hasil: enumOpsional(m, 'hasil', HasilKenaikan.values),
    selesai: tanggalOpsional(m, 'selesai'),
  );

  final String id;
  final String siswaId;
  final String rombelId;

  /// Tanggal mulai berlaku. Tanggal kalender — bukan cap waktu (lihat
  /// `core/serialisasi.dart`).
  final DateTime mulai;

  /// null selama tahun ajaran belum selesai; §5.10 mengetapkan NAIK/TINGGAL
  /// saat kenaikan massal dijalankan.
  final HasilKenaikan? hasil;

  /// null = masih berjalan. Ditutup dalam transaksi yang sama ketika event
  /// status yang `menutup_penempatan` disetujui (AC-04, §5.9).
  final DateTime? selesai;

  bool get aktif => selesai == null;

  PetaJson toJson() => {
    'id': id,
    'siswaId': siswaId,
    'rombelId': rombelId,
    'mulai': kodeTanggal(mulai),
    'hasil': hasil?.name,
    'selesai': selesai == null ? null : kodeTanggal(selesai!),
  };

  Penempatan copyWith({
    String? id,
    String? siswaId,
    String? rombelId,
    DateTime? mulai,
    HasilKenaikan? hasil,
    DateTime? selesai,
  }) => Penempatan(
    id: id ?? this.id,
    siswaId: siswaId ?? this.siswaId,
    rombelId: rombelId ?? this.rombelId,
    mulai: mulai ?? this.mulai,
    hasil: hasil ?? this.hasil,
    selesai: selesai ?? this.selesai,
  );

  @override
  bool operator ==(Object other) =>
      other is Penempatan &&
      other.id == id &&
      other.siswaId == siswaId &&
      other.rombelId == rombelId &&
      other.mulai == mulai &&
      other.hasil == hasil &&
      other.selesai == selesai;

  @override
  int get hashCode => Object.hash(id, siswaId, rombelId, mulai, hasil, selesai);

  @override
  String toString() =>
      'Penempatan($rombelId, ${hasil?.name ?? 'belum ada'}, '
      'selesai ${selesai == null ? 'belum' : kodeTanggal(selesai!)})';
}

/// Akses kelas, rombel dan penempatan. Basis data satu-satunya penulis
/// (ux.md §5.10): layar mobile membaca, dan hanya mengubah lewat persetujuan.
abstract class KelasRepository {
  /// §4.3 "Riwayat Kelas" — penempatan per tahun ajaran, terbaru lebih dulu.
  /// Kelulusan tidak ada di sini; ia dari tabel kelulusan (§4.3).
  Future<List<Penempatan>> riwayatKelas(String siswaId);

  /// Menjawab "di kelas mana" pada header profil (§4.3). null = belum pernah
  /// ditempatkan, bukan gagal.
  Future<Penempatan?> penempatanAktif(String siswaId);

  Future<Rombel?> rombelById(String id);

  /// Tahun ajaran yang belum ditutup; `ditutup` = TAHUN_AJARAN_TERKUNCI
  /// (§5.12) dan tidak pernah dipakai sebagai tahun aktif.
  Future<TahunAjaran> tahunAjaranAktif();
}

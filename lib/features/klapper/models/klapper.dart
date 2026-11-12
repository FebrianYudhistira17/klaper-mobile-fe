import 'package:flutter/foundation.dart' show immutable, listEquals;

import '../../../core/serialisasi.dart';
import '../../../design_system/components/klapper_status_map.dart'
    show SiswaStatus;

/// Cara baris klapper diurut dan diberi nomor (ux.md §5.3 langkah 1).
enum ModeKlapper { angkatan, abjad }

/// Keadaan siklus hidup versi — draf → diajukan → sah/ditolak (§5.3). Snapshot
/// yang sudah sah tidak pernah di-purge; draf tua di-purge otomatis (AC-49).
enum KeadaanVersiKlapper { draf, diajukan, sah, ditolak }

/// Jalur terbitnya versi. §5.4 membedakan dua jalur yang tidak boleh tertukar,
/// jadi perbedaannya ada di tipe, bukan di catatan teks.
enum JalurVersiKlapper {
  /// Generate pertama kali dari sumber kebenaran.
  baru,

  /// Isi baris salah setelah pengesahan — nomor dibekukan, keanggotaan tetap.
  koreksi,

  /// Siswa baru masuk setelah pengesahan — memuat seluruh baris lama + tambahan.
  suplemen,
}

/// Satu baris klapper. Yang disimpan adalah **baris detail**, bukan berkas:
/// §3 mengunci pembagian itu ("berkas = cache opsional; baris detail = arsip").
///
/// [nomor] `String` karena `15a` dan `15b` adalah nomor yang sah dan tampil apa
/// adanya tanpa normalisasi (§3). NIS/NISN juga `String` — NISN boleh berawalan
/// nol, dan `int` akan menghapusnya.
@immutable
class KlapperBaris {
  const KlapperBaris({
    required this.nomor,
    required this.siswaId,
    required this.nis,
    required this.nisn,
    required this.nama,
    required this.jurusanMasuk,
    required this.status,
  });

  factory KlapperBaris.fromJson(PetaJson m) => KlapperBaris(
    nomor: teksWajib(m, 'nomor'),
    siswaId: teksWajib(m, 'siswaId'),
    nis: teksWajib(m, 'nis'),
    nisn: teksWajib(m, 'nisn'),
    nama: teksWajib(m, 'nama'),
    jurusanMasuk: teksWajib(m, 'jurusanMasuk'),
    status: enumDariKode(teksWajib(m, 'status'), SiswaStatus.values),
  );

  final String nomor;
  final String siswaId;
  final String nis;
  final String nisn;
  final String nama;

  /// Selalu jurusan **masuk** (penempatan pertama), bukan jurusan kini —
  /// aturan cetak §5.3, dan label kolomnya "Jurusan Masuk".
  final String jurusanMasuk;

  /// Status siswa pada versi ini. Kolom "Status" pada tabel dokumen (§5.3);
  /// nilai yang tidak sah untuk aktivasi ikut terbaca di pratinjau.
  final SiswaStatus status;

  PetaJson toJson() => {
    'nomor': nomor,
    'siswaId': siswaId,
    'nis': nis,
    'nisn': nisn,
    'nama': nama,
    'jurusanMasuk': jurusanMasuk,
    'status': status.name,
  };

  KlapperBaris copyWith({
    String? nomor,
    String? siswaId,
    String? nis,
    String? nisn,
    String? nama,
    String? jurusanMasuk,
    SiswaStatus? status,
  }) => KlapperBaris(
    nomor: nomor ?? this.nomor,
    siswaId: siswaId ?? this.siswaId,
    nis: nis ?? this.nis,
    nisn: nisn ?? this.nisn,
    nama: nama ?? this.nama,
    jurusanMasuk: jurusanMasuk ?? this.jurusanMasuk,
    status: status ?? this.status,
  );

  @override
  bool operator ==(Object other) =>
      other is KlapperBaris &&
      other.nomor == nomor &&
      other.siswaId == siswaId &&
      other.nis == nis &&
      other.nisn == nisn &&
      other.nama == nama &&
      other.jurusanMasuk == jurusanMasuk &&
      other.status == status;

  @override
  int get hashCode =>
      Object.hash(nomor, siswaId, nis, nisn, nama, jurusanMasuk, status);

  @override
  String toString() => 'KlapperBaris($nomor, $nama)';
}

/// Satu versi klapper untuk satu angkatan pada satu mode.
@immutable
class VersiKlapper {
  const VersiKlapper({
    required this.id,
    required this.angkatan,
    required this.mode,
    required this.nomorVersi,
    required this.keadaan,
    required this.jalur,
    required this.hashKontenSha256,
    required this.baris,
    this.huruf,
    this.nomorNaskah,
    this.hashBerkasSha256,
    this.menunjukVersiId,
    this.diajukanOleh,
    this.diajukanPada,
    this.disahkanOleh,
    this.disahkanPada,
  });

  factory VersiKlapper.fromJson(PetaJson m) => VersiKlapper(
    id: teksWajib(m, 'id'),
    angkatan: teksWajib(m, 'angkatan'),
    mode: enumDariKode(teksWajib(m, 'mode'), ModeKlapper.values),
    nomorVersi: angkaWajib(m, 'nomorVersi'),
    keadaan: enumDariKode(teksWajib(m, 'keadaan'), KeadaanVersiKlapper.values),
    jalur: enumDariKode(teksWajib(m, 'jalur'), JalurVersiKlapper.values),
    hashKontenSha256: teksWajib(m, 'hashKontenSha256'),
    baris: daftarObjek(m, 'baris', KlapperBaris.fromJson),
    huruf: teksOpsional(m, 'huruf'),
    nomorNaskah: teksOpsional(m, 'nomorNaskah'),
    hashBerkasSha256: teksOpsional(m, 'hashBerkasSha256'),
    menunjukVersiId: teksOpsional(m, 'menunjukVersiId'),
    diajukanOleh: teksOpsional(m, 'diajukanOleh'),
    diajukanPada: waktuOpsional(m, 'diajukanPada'),
    disahkanOleh: teksOpsional(m, 'disahkanOleh'),
    disahkanPada: waktuOpsional(m, 'disahkanPada'),
  );

  final String id;

  /// Tahun masuk angkatan, mis. `2024`. `String` karena ia ikut ditampilkan
  /// apa adanya di judul cetak dan tidak pernah dihitung.
  final String angkatan;
  final ModeKlapper mode;
  final int nomorVersi;
  final KeadaanVersiKlapper keadaan;
  final JalurVersiKlapper jalur;

  /// SHA-256 dari konten baris — dihitung dari [baris], bukan dari berkas.
  /// §5.3 langkah 5 menyimpan keduanya karena berkas hanya cache.
  final String hashKontenSha256;
  final List<KlapperBaris> baris;

  /// hanya terisi pada [ModeKlapper.abjad] — "Klapper Siswa (Urut Abjad) —
  /// Huruf A" (§5.3).
  final String? huruf;

  /// Nomor naskah dokumen, mis. `421.5/SMK-2-SGR/2024` (kop cetak §5.3).
  final String? nomorNaskah;

  /// null bila berkas belum pernah diregenerasi; setiap unduhan diverifikasi
  /// terhadapnya dan gagal → `409 HASH_TIDAK_COCOK` (AC-76).
  final String? hashBerkasSha256;

  /// Versi lama yang tetap utuh dan tetap dapat diunduh (§5.4).
  final String? menunjukVersiId;

  final String? diajukanOleh;
  final DateTime? diajukanPada;
  final String? disahkanOleh;
  final DateTime? disahkanPada;

  /// Judul cetak, persis dua bentuk yang disebut §5.3 langkah 1.
  String get judulCetak => mode == ModeKlapper.angkatan
      ? 'Klapper Siswa Angkatan $angkatan'
      : 'Klapper Siswa (Urut Abjad) — Huruf $huruf';

  /// Kolom "total entri" pada footer cetakan (§5.3 langkah 6).
  int get totalEntri => baris.length;

  bool get sah => keadaan == KeadaanVersiKlapper.sah;

  /// Invarian §5.4: hanya versi pertama yang boleh tidak menunjuk versi lama.
  /// Versi koreksi/suplemen tanpa rujukan adalah data rusak — ia tidak akan
  /// pernah bisa menunjukkan "versi lama tetap utuh" di layar versi.
  bool get rujukanLamaSah =>
      jalur == JalurVersiKlapper.baru || menunjukVersiId != null;

  /// §5.4 — koreksi isi membekukan nomor. Peta `siswaId → (nomor lama, nomor
  /// baru)`; kosong berarti jalurnya sah dipakai untuk koreksi. Pesan
  /// `NOMOR_TIDAK_BISA_DIKOREKSI` menyebut nomor yang berbeda, jadi keduanya
  /// dikembalikan, bukan hanya boolean.
  Map<String, (String, String)> selisihNomorTerhadap(VersiKlapper lama) {
    final sebelumnya = {for (final b in lama.baris) b.siswaId: b.nomor};
    return {
      for (final b in baris)
        if (sebelumnya[b.siswaId] != null && sebelumnya[b.siswaId] != b.nomor)
          b.siswaId: (sebelumnya[b.siswaId]!, b.nomor),
    };
  }

  /// §5.4 — keanggotaan bukan objek koreksi. Yang bertambah harus lewat jalur
  /// suplemen; yang berkurang tidak pernah terjadi di kedua jalur.
  (List<String> bertambah, List<String> berkurang) selisihAnggotaTerhadap(
    VersiKlapper lama,
  ) {
    final sekarang = {for (final b in baris) b.siswaId};
    final sebelumnya = {for (final b in lama.baris) b.siswaId};
    return (
      [for (final id in sekarang.difference(sebelumnya)) id]..sort(),
      [for (final id in sebelumnya.difference(sekarang)) id]..sort(),
    );
  }

  PetaJson toJson() => {
    'id': id,
    'angkatan': angkatan,
    'mode': mode.name,
    'nomorVersi': nomorVersi,
    'keadaan': keadaan.name,
    'jalur': jalur.name,
    'hashKontenSha256': hashKontenSha256,
    'baris': [for (final b in baris) b.toJson()],
    'huruf': huruf,
    'nomorNaskah': nomorNaskah,
    'hashBerkasSha256': hashBerkasSha256,
    'menunjukVersiId': menunjukVersiId,
    'diajukanOleh': diajukanOleh,
    'diajukanPada': diajukanPada == null ? null : kodeWaktu(diajukanPada!),
    'disahkanOleh': disahkanOleh,
    'disahkanPada': disahkanPada == null ? null : kodeWaktu(disahkanPada!),
  };

  VersiKlapper copyWith({
    String? id,
    String? angkatan,
    ModeKlapper? mode,
    int? nomorVersi,
    KeadaanVersiKlapper? keadaan,
    JalurVersiKlapper? jalur,
    String? hashKontenSha256,
    List<KlapperBaris>? baris,
    String? huruf,
    String? nomorNaskah,
    String? hashBerkasSha256,
    String? menunjukVersiId,
    String? diajukanOleh,
    DateTime? diajukanPada,
    String? disahkanOleh,
    DateTime? disahkanPada,
  }) => VersiKlapper(
    id: id ?? this.id,
    angkatan: angkatan ?? this.angkatan,
    mode: mode ?? this.mode,
    nomorVersi: nomorVersi ?? this.nomorVersi,
    keadaan: keadaan ?? this.keadaan,
    jalur: jalur ?? this.jalur,
    hashKontenSha256: hashKontenSha256 ?? this.hashKontenSha256,
    baris: baris ?? this.baris,
    huruf: huruf ?? this.huruf,
    nomorNaskah: nomorNaskah ?? this.nomorNaskah,
    hashBerkasSha256: hashBerkasSha256 ?? this.hashBerkasSha256,
    menunjukVersiId: menunjukVersiId ?? this.menunjukVersiId,
    diajukanOleh: diajukanOleh ?? this.diajukanOleh,
    diajukanPada: diajukanPada ?? this.diajukanPada,
    disahkanOleh: disahkanOleh ?? this.disahkanOleh,
    disahkanPada: disahkanPada ?? this.disahkanPada,
  );

  @override
  bool operator ==(Object other) =>
      other is VersiKlapper &&
      other.id == id &&
      other.angkatan == angkatan &&
      other.mode == mode &&
      other.nomorVersi == nomorVersi &&
      other.keadaan == keadaan &&
      other.jalur == jalur &&
      other.hashKontenSha256 == hashKontenSha256 &&
      listEquals(other.baris, baris) &&
      other.huruf == huruf &&
      other.nomorNaskah == nomorNaskah &&
      other.hashBerkasSha256 == hashBerkasSha256 &&
      other.menunjukVersiId == menunjukVersiId &&
      other.diajukanOleh == diajukanOleh &&
      other.diajukanPada == diajukanPada &&
      other.disahkanOleh == disahkanOleh &&
      other.disahkanPada == disahkanPada;

  @override
  int get hashCode => Object.hash(
    id,
    angkatan,
    mode,
    nomorVersi,
    keadaan,
    jalur,
    hashKontenSha256,
    Object.hashAll(baris),
    huruf,
    nomorNaskah,
    hashBerkasSha256,
    menunjukVersiId,
    diajukanOleh,
    diajukanPada,
    disahkanOleh,
    disahkanPada,
  );

  @override
  String toString() =>
      'VersiKlapper($angkatan/${mode.name} v$nomorVersi, ${keadaan.name})';
}

/// Akses versi Klapper. Klapper tidak pernah diedit di tempat: setiap
/// perubahan melahirkan versi baru (§5.4), jadi tidak ada metode tulis di
/// sini selain yang lewat persetujuan (`PersetujuanRepository`).
abstract class KlapperRepository {
  /// §4.2 `/klapper/:angkatan` — semua versi angkatan, terbaru lebih dulu.
  /// Versi lama tetap bisa diunduh, jadi daftar ini tidak pernah dipangkas
  /// ke yang sah saja (§5.4).
  Future<List<VersiKlapper>> versiAngkatan(String angkatan);

  Future<VersiKlapper?> versiById(String id);

  /// Versi dengan `nomorVersi` tertinggi untuk angkatan+mode — belum tentu
  /// sah; keadaan dikirim apa adanya supaya layar bisa menampilkan DRAF.
  Future<VersiKlapper?> versiKini(
    String angkatan, {
    ModeKlapper mode = ModeKlapper.angkatan,
  });
}

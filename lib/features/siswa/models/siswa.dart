import 'package:flutter/foundation.dart' show immutable, listEquals;

import '../../../core/serialisasi.dart';
import '../../../design_system/components/klapper_status_map.dart';

export '../../../design_system/components/klapper_status_map.dart'
    show SiswaStatus;

/// Satu titik pada timeline riwayat status (§9.2). Event tidak pernah
/// ditimpa — koreksi menambahkan event baru dan menandai yang lama
/// `superseded` (§3, §5.6).
@immutable
class StatusEvent {
  const StatusEvent({
    required this.nomor,
    required this.status,
    required this.tanggalEfektif,
    required this.aktor,
    required this.alasan,
    this.nomorDokumen,
    this.keadaan = EventKeadaan.sah,
    this.digantikanOleh,
  });

  factory StatusEvent.fromJson(PetaJson m) => StatusEvent(
    nomor: angkaWajib(m, 'nomor'),
    status: enumDariKode(teksWajib(m, 'status'), SiswaStatus.values),
    tanggalEfektif: tanggalWajib(m, 'tanggalEfektif'),
    aktor: teksWajib(m, 'aktor'),
    alasan: teksWajib(m, 'alasan'),
    nomorDokumen: teksOpsional(m, 'nomorDokumen'),
    keadaan: enumDariKode(teksWajib(m, 'keadaan'), EventKeadaan.values),
    digantikanOleh: angkaOpsional(m, 'digantikanOleh'),
  );

  final int nomor;
  final SiswaStatus status;
  final DateTime tanggalEfektif;
  final String aktor;
  final String alasan;
  final String? nomorDokumen;
  final EventKeadaan keadaan;

  /// §5.6 / §3 model mental: koreksi bukan penimpaan. Event lama tetap ada di
  /// timeline dengan keadaan `superseded` dan menunjuk event yang menggantikannya.
  final int? digantikanOleh;

  PetaJson toJson() => {
    'nomor': nomor,
    'status': status.name,
    'tanggalEfektif': kodeTanggal(tanggalEfektif),
    'aktor': aktor,
    'alasan': alasan,
    'nomorDokumen': nomorDokumen,
    'keadaan': keadaan.name,
    'digantikanOleh': digantikanOleh,
  };

  StatusEvent copyWith({
    int? nomor,
    SiswaStatus? status,
    DateTime? tanggalEfektif,
    String? aktor,
    String? alasan,
    String? nomorDokumen,
    EventKeadaan? keadaan,
    int? digantikanOleh,
  }) => StatusEvent(
    nomor: nomor ?? this.nomor,
    status: status ?? this.status,
    tanggalEfektif: tanggalEfektif ?? this.tanggalEfektif,
    aktor: aktor ?? this.aktor,
    alasan: alasan ?? this.alasan,
    nomorDokumen: nomorDokumen ?? this.nomorDokumen,
    keadaan: keadaan ?? this.keadaan,
    digantikanOleh: digantikanOleh ?? this.digantikanOleh,
  );

  @override
  bool operator ==(Object other) =>
      other is StatusEvent &&
      other.nomor == nomor &&
      other.status == status &&
      other.tanggalEfektif == tanggalEfektif &&
      other.aktor == aktor &&
      other.alasan == alasan &&
      other.nomorDokumen == nomorDokumen &&
      other.keadaan == keadaan &&
      other.digantikanOleh == digantikanOleh;

  @override
  int get hashCode => Object.hash(
    nomor,
    status,
    tanggalEfektif,
    aktor,
    alasan,
    nomorDokumen,
    keadaan,
    digantikanOleh,
  );

  @override
  String toString() => 'StatusEvent(#$nomor, ${status.name}, ${keadaan.name})';
}

enum EventKeadaan { sah, pending, ditolak, superseded }

extension EventKeadaanX on EventKeadaan {
  String get label => switch (this) {
    EventKeadaan.sah => 'Sah',
    EventKeadaan.pending => 'Menunggu persetujuan',
    EventKeadaan.ditolak => 'Ditolak',
    EventKeadaan.superseded => 'Diperbaiki event lain',
  };
}

@immutable
/// Wali (§4.3 tab Wali): multi-wali, NIK tersamar, dan jumlah siswa lain yang
/// memakai wali yang sama.
@immutable
class Wali {
  const Wali({
    required this.nama,
    required this.hubungan,
    this.nik,
    this.berbagiDengan = 0,
  });

  factory Wali.fromJson(PetaJson m) => Wali(
    nama: teksWajib(m, 'nama'),
    hubungan: teksWajib(m, 'hubungan'),
    nik: teksOpsional(m, 'nik'),
    berbagiDengan: angkaOpsional(m, 'berbagiDengan') ?? 0,
  );

  final String nama;
  final String hubungan;
  final String? nik;

  /// Jumlah siswa lain yang memakai wali yang sama (AC-68). Peringatan di tab
  /// Wali muncul dari angka ini, bukan dari pencarian terpisah.
  final int berbagiDengan;

  PetaJson toJson() => {
    'nama': nama,
    'hubungan': hubungan,
    'nik': nik,
    'berbagiDengan': berbagiDengan,
  };

  Wali copyWith({
    String? nama,
    String? hubungan,
    String? nik,
    int? berbagiDengan,
  }) => Wali(
    nama: nama ?? this.nama,
    hubungan: hubungan ?? this.hubungan,
    nik: nik ?? this.nik,
    berbagiDengan: berbagiDengan ?? this.berbagiDengan,
  );

  @override
  bool operator ==(Object other) =>
      other is Wali &&
      other.nama == nama &&
      other.hubungan == hubungan &&
      other.nik == nik &&
      other.berbagiDengan == berbagiDengan;

  @override
  int get hashCode => Object.hash(nama, hubungan, nik, berbagiDengan);

  @override
  String toString() => 'Wali($nama, $hubungan)';
}

/// Satu periode alamat (ux.md §4.3: riwayat per periode, "periode berlaku tampil
/// eksplisit"; §5.1 langkah 3: periode alamat).
///
/// Hanya dua kolom isi yang bisa diturunkan dari dokumen: `detail jalan` disebut
/// §5.8 sebagai salah satu field yang boleh dianonimkan, dan §5.11 memakai
/// "wilayah" sebagai chip filter. RT/RW/kelurahan/kecamatan/kode pos tidak
/// terdaftar di mana pun — menambahkannya berarti mengarang skema (B13).
@immutable
class Alamat {
  const Alamat({
    required this.id,
    required this.siswaId,
    required this.mulai,
    this.detailJalan,
    this.wilayah,
    this.selesai,
  });

  factory Alamat.fromJson(PetaJson m) => Alamat(
    id: teksWajib(m, 'id'),
    siswaId: teksWajib(m, 'siswaId'),
    mulai: tanggalWajib(m, 'mulai'),
    detailJalan: teksOpsional(m, 'detailJalan'),
    wilayah: teksOpsional(m, 'wilayah'),
    selesai: tanggalOpsional(m, 'selesai'),
  );

  final String id;
  final String siswaId;
  final String? detailJalan;
  final String? wilayah;

  /// Tanggal kalender, bukan cap waktu — alamat berlaku pada rentang hari.
  final DateTime mulai;

  /// null = periode yang masih berlaku; tab Alamat menampilkannya sebagai
  /// "periode berlaku" (§4.3).
  final DateTime? selesai;

  bool get berlaku => selesai == null;

  PetaJson toJson() => {
    'id': id,
    'siswaId': siswaId,
    'mulai': kodeTanggal(mulai),
    'detailJalan': detailJalan,
    'wilayah': wilayah,
    'selesai': selesai == null ? null : kodeTanggal(selesai!),
  };

  Alamat copyWith({
    String? id,
    String? siswaId,
    DateTime? mulai,
    String? detailJalan,
    String? wilayah,
    DateTime? selesai,
  }) => Alamat(
    id: id ?? this.id,
    siswaId: siswaId ?? this.siswaId,
    mulai: mulai ?? this.mulai,
    detailJalan: detailJalan ?? this.detailJalan,
    wilayah: wilayah ?? this.wilayah,
    selesai: selesai ?? this.selesai,
  );

  @override
  bool operator ==(Object other) =>
      other is Alamat &&
      other.id == id &&
      other.siswaId == siswaId &&
      other.mulai == mulai &&
      other.detailJalan == detailJalan &&
      other.wilayah == wilayah &&
      other.selesai == selesai;

  @override
  int get hashCode =>
      Object.hash(id, siswaId, mulai, detailJalan, wilayah, selesai);

  @override
  String toString() => 'Alamat(${wilayah ?? '-'}, ${kodeTanggal(mulai)})';
}

/// Definisi kolom atribut fleksibel (§4.3 tab Atribut, PRD §3.3.11).
///
/// [versiAktif] adalah versi yang kini berlaku; versi lama immutable, sehingga
/// nilai yang tercatat pada versi lama tidak pernah ikut berubah ketika
/// definisinya diedit.
@immutable
class DefinisiAtribut {
  const DefinisiAtribut({
    required this.id,
    required this.label,
    required this.sensitif,
    required this.versiAktif,
  });

  factory DefinisiAtribut.fromJson(PetaJson m) => DefinisiAtribut(
    id: teksWajib(m, 'id'),
    label: teksWajib(m, 'label'),
    sensitif: flag(m, 'sensitif'),
    versiAktif: angkaWajib(m, 'versiAktif'),
  );

  final String id;
  final String label;

  /// "Definisi sensitif terenkripsi" (§4.3). Yang terenkripsi adalah definisi
  /// dan nilainya; audit menampilkan `⌈terenkripsi:vN⌉` (AC-44).
  final bool sensitif;
  final int versiAktif;

  PetaJson toJson() => {
    'id': id,
    'label': label,
    'sensitif': sensitif,
    'versiAktif': versiAktif,
  };

  DefinisiAtribut copyWith({
    String? id,
    String? label,
    bool? sensitif,
    int? versiAktif,
  }) => DefinisiAtribut(
    id: id ?? this.id,
    label: label ?? this.label,
    sensitif: sensitif ?? this.sensitif,
    versiAktif: versiAktif ?? this.versiAktif,
  );

  @override
  bool operator ==(Object other) =>
      other is DefinisiAtribut &&
      other.id == id &&
      other.label == label &&
      other.sensitif == sensitif &&
      other.versiAktif == versiAktif;

  @override
  int get hashCode => Object.hash(id, label, sensitif, versiAktif);

  @override
  String toString() => 'DefinisiAtribut($label v$versiAktif)';
}

/// Nilai satu atribut pada satu versi definisi (§4.3 "nilai per definisi,
/// versi aktif").
@immutable
class NilaiAtribut {
  const NilaiAtribut({
    required this.definisiId,
    required this.versi,
    required this.nilai,
  });

  factory NilaiAtribut.fromJson(PetaJson m) => NilaiAtribut(
    definisiId: teksWajib(m, 'definisiId'),
    versi: angkaWajib(m, 'versi'),
    nilai: teksWajib(m, 'nilai'),
  );

  final String definisiId;
  final int versi;

  /// Disimpan sebagai teks. Dokumen tidak pernah mendaftar sistem tipe
  /// atribut (teks/angka/tanggal/ya-tidak), jadi memberi tipe di sini berarti
  /// mengarang aturan yang tidak bisa diverifikasi ke dokumen (B13).
  final String nilai;

  PetaJson toJson() => {
    'definisiId': definisiId,
    'versi': versi,
    'nilai': nilai,
  };

  NilaiAtribut copyWith({String? definisiId, int? versi, String? nilai}) =>
      NilaiAtribut(
        definisiId: definisiId ?? this.definisiId,
        versi: versi ?? this.versi,
        nilai: nilai ?? this.nilai,
      );

  @override
  bool operator ==(Object other) =>
      other is NilaiAtribut &&
      other.definisiId == definisiId &&
      other.versi == versi &&
      other.nilai == nilai;

  @override
  int get hashCode => Object.hash(definisiId, versi, nilai);

  @override
  String toString() => 'NilaiAtribut($definisiId v$versi)';
}

/// Tiga kata yang tidak boleh tertukar (ux.md §1.8, P-06, AC-52).
enum KeadaanRekaman { biasa, anonim, arsip }

/// Field yang dibutuhkan pilot; model penuh sejak Fase 2.
@immutable
class Siswa {
  const Siswa({
    required this.id,
    required this.nama,
    this.alias,
    required this.nis,
    required this.nisn,
    this.nik,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.status,
    required this.statusEfektifSejak,
    this.rombelKini,
    this.tahunAjaranKini,
    this.nomorKlapper,
    this.angkatan,
    this.terverifikasi = false,
    this.keadaan = KeadaanRekaman.biasa,
    this.survivorId,
    this.hashNis,
    this.nisLama = const [],
    this.wali = const [],
    this.alamat = const [],
    this.atribut = const [],
    this.statusRiwayat = const [],
  });

  factory Siswa.fromJson(PetaJson m) => Siswa(
    id: teksWajib(m, 'id'),
    nama: teksWajib(m, 'nama'),
    alias: teksOpsional(m, 'alias'),
    nis: teksWajib(m, 'nis'),
    nisn: teksWajib(m, 'nisn'),
    nik: teksOpsional(m, 'nik'),
    tempatLahir: teksWajib(m, 'tempatLahir'),
    tanggalLahir: tanggalWajib(m, 'tanggalLahir'),
    jenisKelamin: teksWajib(m, 'jenisKelamin'),
    status: enumDariKode(teksWajib(m, 'status'), SiswaStatus.values),
    statusEfektifSejak: tanggalWajib(m, 'statusEfektifSejak'),
    rombelKini: teksOpsional(m, 'rombelKini'),
    tahunAjaranKini: teksOpsional(m, 'tahunAjaranKini'),
    nomorKlapper: teksOpsional(m, 'nomorKlapper'),
    angkatan: teksOpsional(m, 'angkatan'),
    terverifikasi: flag(m, 'terverifikasi'),
    keadaan: enumDariKode(teksWajib(m, 'keadaan'), KeadaanRekaman.values),
    survivorId: teksOpsional(m, 'survivorId'),
    hashNis: teksOpsional(m, 'hashNis'),
    nisLama: daftarTeks(m, 'nisLama'),
    wali: daftarObjek(m, 'wali', Wali.fromJson),
    alamat: daftarObjek(m, 'alamat', Alamat.fromJson),
    atribut: daftarObjek(m, 'atribut', NilaiAtribut.fromJson),
    statusRiwayat: daftarObjek(m, 'statusRiwayat', StatusEvent.fromJson),
  );

  final String id;
  final String nama;
  final String? alias;
  final String nis;
  final String nisn;
  final String? nik;
  final String tempatLahir;
  final DateTime tanggalLahir;
  final String jenisKelamin;
  final SiswaStatus status;
  final DateTime statusEfektifSejak;
  final String? rombelKini;
  final String? tahunAjaranKini;

  /// null selama klapper angkatan belum digenerate (UX.md §5.1 langkah 5).
  final String? nomorKlapper;
  final String? angkatan;
  final bool terverifikasi;

  /// §3, §11.8, AC-52. Anonim **tetap tampil** dengan pseudonim dan **tetap
  /// dihitung**; arsip **tidak tampil** dan **tidak dihitung**.
  ///
  /// Pseudonim hasil anonimisasi (§5.8, `SISWA-000123`) tidak disimpan di
  /// kolom sendiri: ia menggantikan [nama] pada rekaman itu, dan menyimpannya
  /// dua kali membuat dua sumber kebenaran yang bisa berbeda.
  final KeadaanRekaman keadaan;

  /// Rekaman yang diarsipkan karena merge (§5.7 langkah 6): sumber tetap ada,
  /// tidak muncul lagi di pencarian dan laporan, dan menunjuk survivor-nya.
  final String? survivorId;

  /// Hash NIS dipertahankan lewat anonimisasi (§5.8) supaya verifikasi
  /// dokumen lama tetap bisa dilakukan tanpa menyimpan NIS-nya.
  final String? hashNis;

  /// Riwayat NIS — pencarian harus menemukan siswa lewat NIS lama
  /// (§5.11, AC-12/AC-34), jadi yang lama tidak dibuang.
  final List<String> nisLama;

  final List<Wali> wali;
  final List<Alamat> alamat;
  final List<NilaiAtribut> atribut;
  final List<StatusEvent> statusRiwayat;

  /// §11.8: rekaman anonim tetap ikut dalam daftar dan laporan.
  bool get tampilDiCarian => keadaan != KeadaanRekaman.arsip;

  /// §11.8: yang tidak dihitung hanyalah arsip.
  bool get dihitungDiLaporan => keadaan != KeadaanRekaman.arsip;

  /// Alamat yang sedang berlaku (§4.3 tab Alamat menampilkan periode aktif di
  /// atas riwayat).
  Alamat? get alamatBerlaku {
    for (final a in alamat) {
      if (a.berlaku) return a;
    }
    return null;
  }

  PetaJson toJson() => {
    'id': id,
    'nama': nama,
    'alias': alias,
    'nis': nis,
    'nisn': nisn,
    'nik': nik,
    'tempatLahir': tempatLahir,
    'tanggalLahir': kodeTanggal(tanggalLahir),
    'jenisKelamin': jenisKelamin,
    'status': status.name,
    'statusEfektifSejak': kodeTanggal(statusEfektifSejak),
    'rombelKini': rombelKini,
    'tahunAjaranKini': tahunAjaranKini,
    'nomorKlapper': nomorKlapper,
    'angkatan': angkatan,
    'terverifikasi': terverifikasi,
    'keadaan': keadaan.name,
    'survivorId': survivorId,
    'hashNis': hashNis,
    'nisLama': nisLama,
    'wali': [for (final w in wali) w.toJson()],
    'alamat': [for (final a in alamat) a.toJson()],
    'atribut': [for (final x in atribut) x.toJson()],
    'statusRiwayat': [for (final e in statusRiwayat) e.toJson()],
  };

  Siswa copyWith({
    String? id,
    String? nama,
    String? alias,
    String? nis,
    String? nisn,
    String? nik,
    String? tempatLahir,
    DateTime? tanggalLahir,
    String? jenisKelamin,
    SiswaStatus? status,
    DateTime? statusEfektifSejak,
    String? rombelKini,
    String? tahunAjaranKini,
    String? nomorKlapper,
    String? angkatan,
    bool? terverifikasi,
    KeadaanRekaman? keadaan,
    String? survivorId,
    String? hashNis,
    List<String>? nisLama,
    List<Wali>? wali,
    List<Alamat>? alamat,
    List<NilaiAtribut>? atribut,
    List<StatusEvent>? statusRiwayat,
  }) => Siswa(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    alias: alias ?? this.alias,
    nis: nis ?? this.nis,
    nisn: nisn ?? this.nisn,
    nik: nik ?? this.nik,
    tempatLahir: tempatLahir ?? this.tempatLahir,
    tanggalLahir: tanggalLahir ?? this.tanggalLahir,
    jenisKelamin: jenisKelamin ?? this.jenisKelamin,
    status: status ?? this.status,
    statusEfektifSejak: statusEfektifSejak ?? this.statusEfektifSejak,
    rombelKini: rombelKini ?? this.rombelKini,
    tahunAjaranKini: tahunAjaranKini ?? this.tahunAjaranKini,
    nomorKlapper: nomorKlapper ?? this.nomorKlapper,
    angkatan: angkatan ?? this.angkatan,
    terverifikasi: terverifikasi ?? this.terverifikasi,
    keadaan: keadaan ?? this.keadaan,
    survivorId: survivorId ?? this.survivorId,
    hashNis: hashNis ?? this.hashNis,
    nisLama: nisLama ?? this.nisLama,
    wali: wali ?? this.wali,
    alamat: alamat ?? this.alamat,
    atribut: atribut ?? this.atribut,
    statusRiwayat: statusRiwayat ?? this.statusRiwayat,
  );

  @override
  bool operator ==(Object other) =>
      other is Siswa &&
      other.id == id &&
      other.nama == nama &&
      other.alias == alias &&
      other.nis == nis &&
      other.nisn == nisn &&
      other.nik == nik &&
      other.tempatLahir == tempatLahir &&
      other.tanggalLahir == tanggalLahir &&
      other.jenisKelamin == jenisKelamin &&
      other.status == status &&
      other.statusEfektifSejak == statusEfektifSejak &&
      other.rombelKini == rombelKini &&
      other.tahunAjaranKini == tahunAjaranKini &&
      other.nomorKlapper == nomorKlapper &&
      other.angkatan == angkatan &&
      other.terverifikasi == terverifikasi &&
      other.keadaan == keadaan &&
      other.survivorId == survivorId &&
      other.hashNis == hashNis &&
      listEquals(other.nisLama, nisLama) &&
      listEquals(other.wali, wali) &&
      listEquals(other.alamat, alamat) &&
      listEquals(other.atribut, atribut) &&
      listEquals(other.statusRiwayat, statusRiwayat);

  @override
  int get hashCode => Object.hashAll([
    id,
    nama,
    alias,
    nis,
    nisn,
    nik,
    tempatLahir,
    tanggalLahir,
    jenisKelamin,
    status,
    statusEfektifSejak,
    rombelKini,
    tahunAjaranKini,
    nomorKlapper,
    angkatan,
    terverifikasi,
    keadaan,
    survivorId,
    hashNis,
    Object.hashAll(nisLama),
    Object.hashAll(wali),
    Object.hashAll(alamat),
    Object.hashAll(atribut),
    Object.hashAll(statusRiwayat),
  ]);

  @override
  String toString() => 'Siswa($id, $nama)';
}

abstract class SiswaRepository {
  Future<Siswa?> siswaById(String id);

  /// §4.2 `/siswa` adalah **daftar** tempat pencarian menempel (§6.2), jadi
  /// tanpa kueri yang tampil adalah seluruh daftar — bukan layar kosong.
  /// Arsip tidak tampil (§11.8); urutan abjad seperti mode abjad klapper
  /// (§5.4) karena dokumen tidak menetapkan urutan default daftar.
  Future<List<Siswa>> daftar();

  /// §5.11 + AC-12/AC-34: satu kolom menemukan nama, NIS kini, NIS lama,
  /// NISN, dan alias nama (AC-13). Arsip tidak muncul; anonim muncul dengan
  /// pseudonimnya (§11.8).
  Future<List<Siswa>> cari(String kueri);

  /// Mengusulkan event status baru — permanen → PENDING (UX.md §5.9).
  Future<StatusEvent> ajukanEventStatus({
    required String siswaId,
    required SiswaStatus dari,
    required SiswaStatus ke,
    required DateTime tanggalEfektif,
    required String alasan,
    String? nomorDokumen,
  });

  /// Tepat satu entri audit baca sensitif per reveal (AC-69).
  Future<void> catatAuditBacaSensitif({
    required String siswaId,
    required String field,
    required String aktor,
  });
}

import 'package:flutter/foundation.dart' show immutable, listEquals;

import '../../../core/peran.dart';
import '../../../core/serialisasi.dart';
import '../../kelas/models/kelas.dart' show HasilKenaikan, TahunAjaran;
import '../../klapper/models/klapper.dart' show JalurVersiKlapper;
import '../../siswa/models/siswa.dart' show SiswaStatus;

/// Apa yang menunggu keputusan di antrean (§6.6: dua bagian — event
/// status/mutasi dan klapper; kenaikan kelas massal punya kelompok sendiri,
/// AC-45).
enum JenisObjekPersetujuan { status, klapper, kenaikan }

enum JenisKeputusan { setuju, tolak, batalkan }

/// Alasan penyetujuan ditolak, tanpa kalimat UI: §5.5 sudah menulis kalimatnya
/// dan layar mengambilnya dari sana, bukan dari model.
enum PenolakanPenyetuju {
  sudahSelesai,
  bukanSuperAdmin,
  pembuatSendiri,

  /// §5.9/§6.6: menolak selalu "dengan catatan" — penolakan tanpa alasan
  /// tidak pernah menjadi keputusan.
  catatanWajib,
}

/// Keputusan satu aktor atas satu pengajuan (atau atas satu kelompok —
/// [kelompokId] lalu terisi dan audit tetap mencatat per event, AC-22).
@immutable
class KeputusanPersetujuan {
  const KeputusanPersetujuan({
    required this.jenis,
    required this.aktor,
    required this.waktu,
    this.catatan,
    this.kelompokId,
  });

  factory KeputusanPersetujuan.fromJson(PetaJson m) => KeputusanPersetujuan(
    jenis: enumDariKode(teksWajib(m, 'jenis'), JenisKeputusan.values),
    aktor: teksWajib(m, 'aktor'),
    waktu: waktuWajib(m, 'waktu'),
    catatan: teksOpsional(m, 'catatan'),
    kelompokId: teksOpsional(m, 'kelompokId'),
  );

  final JenisKeputusan jenis;

  /// Akun SUPER_ADMIN yang memutuskan — harus ≠ [Pengajuan.pembuat] (AC-03).
  final String aktor;

  /// Cap waktu UTC (§15).
  final DateTime waktu;
  final String? catatan;
  final String? kelompokId;

  /// §5.9 "menyetujui/menolak dengan catatan" + §6.6 "Tolak dengan catatan":
  /// penolakan tanpa catatan tidak lengkap. Persetujuan boleh tanpa catatan.
  bool get catatanLengkap =>
      jenis == JenisKeputusan.setuju || (catatan?.trim().isNotEmpty ?? false);

  PetaJson toJson() => {
    'jenis': jenis.name,
    'aktor': aktor,
    'waktu': kodeWaktu(waktu),
    'catatan': catatan,
    'kelompokId': kelompokId,
  };

  KeputusanPersetujuan copyWith({
    JenisKeputusan? jenis,
    String? aktor,
    DateTime? waktu,
    String? catatan,
    String? kelompokId,
  }) => KeputusanPersetujuan(
    jenis: jenis ?? this.jenis,
    aktor: aktor ?? this.aktor,
    waktu: waktu ?? this.waktu,
    catatan: catatan ?? this.catatan,
    kelompokId: kelompokId ?? this.kelompokId,
  );

  @override
  bool operator ==(Object other) =>
      other is KeputusanPersetujuan &&
      other.jenis == jenis &&
      other.aktor == aktor &&
      other.waktu == waktu &&
      other.catatan == catatan &&
      other.kelompokId == kelompokId;

  @override
  int get hashCode => Object.hash(jenis, aktor, waktu, catatan, kelompokId);

  @override
  String toString() => 'KeputusanPersetujuan(${jenis.name}, $aktor)';
}

/// Satu pengajuan di antrean. `sealed`, bukan satu kelas dengan field longgar:
/// tiga bentuk yang tampil berbeda di layar (§6.6) harus memaksa `switch`
/// menangani semuanya.
@immutable
sealed class Pengajuan {
  const Pengajuan({
    required this.id,
    required this.pembuat,
    required this.diajukanPada,
    this.keputusan,
  });

  final String id;

  /// Identitas pembuat — dasar guard AC-03 (§5.5: pengajuan milik sendiri
  /// tidak punya tombol setujui).
  final String pembuat;
  final DateTime diajukanPada;

  /// null selama pengajuan menunggu keputusan.
  final KeputusanPersetujuan? keputusan;

  JenisObjekPersetujuan get jenis;

  bool get menunggu => keputusan == null;

  /// Dua aturan yang ditegakkan di model karena keduanya aturan bisnis, bukan
  /// aturan layar: hanya SUPER_ADMIN yang memutuskan (§5.9) dan pembuat ≠
  /// penyetuju (AC-03 — pemeriksaan database tetap penjaga akhir).
  PenolakanPenyetuju? penolakanUntuk({
    required String aktor,
    required Peran peran,
  }) {
    if (!menunggu) return PenolakanPenyetuju.sudahSelesai;
    if (!peran.bolehMenyetujui) return PenolakanPenyetuju.bukanSuperAdmin;
    if (aktor == pembuat) return PenolakanPenyetuju.pembuatSendiri;
    return null;
  }

  /// Isi khas bentuknya masing-masing; kunci bersama selalu dari
  /// [kepalaJson], supaya ketiga `toJson` tidak menyimpang diam-diam.
  PetaJson toJson();

  PetaJson kepalaJson() => {
    'id': id,
    'jenis': jenis.name,
    'pembuat': pembuat,
    'diajukanPada': kodeWaktu(diajukanPada),
    'keputusan': keputusan?.toJson(),
  };

  static Pengajuan fromJson(PetaJson m) {
    final bentuk = enumDariKode(
      teksWajib(m, 'jenis'),
      JenisObjekPersetujuan.values,
    );
    return switch (bentuk) {
      JenisObjekPersetujuan.status => PengajuanStatus.fromJson(m),
      JenisObjekPersetujuan.klapper => PengajuanKlapper.fromJson(m),
      JenisObjekPersetujuan.kenaikan => PengajuanKenaikan.fromJson(m),
    };
  }
}

/// Event status/mutasi yang menunggu persetujuan (§5.9 langkah 1–3). Sisi
/// "diajukan" dari `StatusEvent` pada timeline siswa.
@immutable
final class PengajuanStatus extends Pengajuan {
  const PengajuanStatus({
    required super.id,
    required super.pembuat,
    required super.diajukanPada,
    required this.siswaId,
    required this.dari,
    required this.ke,
    required this.tanggalEfektif,
    required this.alasan,
    super.keputusan,
    this.nomorDokumen,
  });

  factory PengajuanStatus.fromJson(PetaJson m) => PengajuanStatus(
    id: teksWajib(m, 'id'),
    pembuat: teksWajib(m, 'pembuat'),
    diajukanPada: waktuWajib(m, 'diajukanPada'),
    keputusan: m['keputusan'] == null
        ? null
        : KeputusanPersetujuan.fromJson(petaObjek(m, 'keputusan')),
    siswaId: teksWajib(m, 'siswaId'),
    dari: enumDariKode(teksWajib(m, 'dari'), SiswaStatus.values),
    ke: enumDariKode(teksWajib(m, 'ke'), SiswaStatus.values),
    tanggalEfektif: tanggalWajib(m, 'tanggalEfektif'),
    alasan: teksWajib(m, 'alasan'),
    nomorDokumen: teksOpsional(m, 'nomorDokumen'),
  );

  @override
  JenisObjekPersetujuan get jenis => JenisObjekPersetujuan.status;

  final String siswaId;
  final SiswaStatus dari;
  final SiswaStatus ke;
  final DateTime tanggalEfektif;

  /// Wajib ada (§5.9 langkah 1). Bahwa kolom alasan menolak pola NIK (AC-38)
  /// adalah aturan form; model hanya menyimpan isinya.
  final String alasan;
  final String? nomorDokumen;

  @override
  PetaJson toJson() => {
    ...kepalaJson(),
    'siswaId': siswaId,
    'dari': dari.name,
    'ke': ke.name,
    'tanggalEfektif': kodeTanggal(tanggalEfektif),
    'alasan': alasan,
    'nomorDokumen': nomorDokumen,
  };

  PengajuanStatus copyWith({
    String? id,
    String? pembuat,
    DateTime? diajukanPada,
    KeputusanPersetujuan? keputusan,
    String? siswaId,
    SiswaStatus? dari,
    SiswaStatus? ke,
    DateTime? tanggalEfektif,
    String? alasan,
    String? nomorDokumen,
  }) => PengajuanStatus(
    id: id ?? this.id,
    pembuat: pembuat ?? this.pembuat,
    diajukanPada: diajukanPada ?? this.diajukanPada,
    keputusan: keputusan ?? this.keputusan,
    siswaId: siswaId ?? this.siswaId,
    dari: dari ?? this.dari,
    ke: ke ?? this.ke,
    tanggalEfektif: tanggalEfektif ?? this.tanggalEfektif,
    alasan: alasan ?? this.alasan,
    nomorDokumen: nomorDokumen ?? this.nomorDokumen,
  );

  @override
  bool operator ==(Object other) =>
      other is PengajuanStatus &&
      other.id == id &&
      other.pembuat == pembuat &&
      other.diajukanPada == diajukanPada &&
      other.keputusan == keputusan &&
      other.siswaId == siswaId &&
      other.dari == dari &&
      other.ke == ke &&
      other.tanggalEfektif == tanggalEfektif &&
      other.alasan == alasan &&
      other.nomorDokumen == nomorDokumen;

  @override
  int get hashCode => Object.hash(
    id,
    pembuat,
    diajukanPada,
    keputusan,
    siswaId,
    dari,
    ke,
    tanggalEfektif,
    alasan,
    nomorDokumen,
  );

  @override
  String toString() => 'PengajuanStatus($siswaId, ${dari.name}→${ke.name})';
}

/// Versi klapper yang menunggu pengesahan (§5.3 langkah 4, §5.4).
@immutable
final class PengajuanKlapper extends Pengajuan {
  const PengajuanKlapper({
    required super.id,
    required super.pembuat,
    required super.diajukanPada,
    required this.versiId,
    required this.angkatan,
    required this.jalur,
    super.keputusan,
  });

  factory PengajuanKlapper.fromJson(PetaJson m) => PengajuanKlapper(
    id: teksWajib(m, 'id'),
    pembuat: teksWajib(m, 'pembuat'),
    diajukanPada: waktuWajib(m, 'diajukanPada'),
    keputusan: m['keputusan'] == null
        ? null
        : KeputusanPersetujuan.fromJson(petaObjek(m, 'keputusan')),
    versiId: teksWajib(m, 'versiId'),
    angkatan: teksWajib(m, 'angkatan'),
    jalur: enumDariKode(teksWajib(m, 'jalur'), JalurVersiKlapper.values),
  );

  @override
  JenisObjekPersetujuan get jenis => JenisObjekPersetujuan.klapper;

  final String versiId;
  final String angkatan;

  /// §5.4: koreksi harus disetujui SUPER_ADMIN **lain** (AC-74). Jalurnya ikut
  /// disimpan di pengajuan karena antrean butuh membedakan keduanya tanpa
  /// memuat seluruh versi.
  final JalurVersiKlapper jalur;

  @override
  PetaJson toJson() => {
    ...kepalaJson(),
    'versiId': versiId,
    'angkatan': angkatan,
    'jalur': jalur.name,
  };

  PengajuanKlapper copyWith({
    String? id,
    String? pembuat,
    DateTime? diajukanPada,
    KeputusanPersetujuan? keputusan,
    String? versiId,
    String? angkatan,
    JalurVersiKlapper? jalur,
  }) => PengajuanKlapper(
    id: id ?? this.id,
    pembuat: pembuat ?? this.pembuat,
    diajukanPada: diajukanPada ?? this.diajukanPada,
    keputusan: keputusan ?? this.keputusan,
    versiId: versiId ?? this.versiId,
    angkatan: angkatan ?? this.angkatan,
    jalur: jalur ?? this.jalur,
  );

  @override
  bool operator ==(Object other) =>
      other is PengajuanKlapper &&
      other.id == id &&
      other.pembuat == pembuat &&
      other.diajukanPada == diajukanPada &&
      other.keputusan == keputusan &&
      other.versiId == versiId &&
      other.angkatan == angkatan &&
      other.jalur == jalur;

  @override
  int get hashCode => Object.hash(
    id,
    pembuat,
    diajukanPada,
    keputusan,
    versiId,
    angkatan,
    jalur,
  );

  @override
  String toString() => 'PengajuanKlapper($versiId, ${jalur.name})';
}

/// Satu siswa dalam batch kenaikan kelas (§5.10).
@immutable
class KenaikanAnggota {
  const KenaikanAnggota({
    required this.siswaId,
    required this.dariRombelId,
    required this.keRombelId,
    required this.hasil,
  });

  factory KenaikanAnggota.fromJson(PetaJson m) => KenaikanAnggota(
    siswaId: teksWajib(m, 'siswaId'),
    dariRombelId: teksWajib(m, 'dariRombelId'),
    keRombelId: teksWajib(m, 'keRombelId'),
    hasil: enumDariKode(teksWajib(m, 'hasil'), HasilKenaikan.values),
  );

  final String siswaId;
  final String dariRombelId;
  final String keRombelId;
  final HasilKenaikan hasil;

  PetaJson toJson() => {
    'siswaId': siswaId,
    'dariRombelId': dariRombelId,
    'keRombelId': keRombelId,
    'hasil': hasil.name,
  };

  KenaikanAnggota copyWith({
    String? siswaId,
    String? dariRombelId,
    String? keRombelId,
    HasilKenaikan? hasil,
  }) => KenaikanAnggota(
    siswaId: siswaId ?? this.siswaId,
    dariRombelId: dariRombelId ?? this.dariRombelId,
    keRombelId: keRombelId ?? this.keRombelId,
    hasil: hasil ?? this.hasil,
  );

  @override
  bool operator ==(Object other) =>
      other is KenaikanAnggota &&
      other.siswaId == siswaId &&
      other.dariRombelId == dariRombelId &&
      other.keRombelId == keRombelId &&
      other.hasil == hasil;

  @override
  int get hashCode => Object.hash(siswaId, dariRombelId, keRombelId, hasil);

  @override
  String toString() => 'KenaikanAnggota($siswaId, ${hasil.name})';
}

/// Kenaikan kelas massal — satu commit, satu kelompok persetujuan (AC-45).
@immutable
final class PengajuanKenaikan extends Pengajuan {
  const PengajuanKenaikan({
    required super.id,
    required super.pembuat,
    required super.diajukanPada,
    required this.dariTahunAjaran,
    required this.keTahunAjaran,
    required this.anggota,
    super.keputusan,
  });

  factory PengajuanKenaikan.fromJson(PetaJson m) => PengajuanKenaikan(
    id: teksWajib(m, 'id'),
    pembuat: teksWajib(m, 'pembuat'),
    diajukanPada: waktuWajib(m, 'diajukanPada'),
    keputusan: m['keputusan'] == null
        ? null
        : KeputusanPersetujuan.fromJson(petaObjek(m, 'keputusan')),
    dariTahunAjaran: TahunAjaran.fromJson(petaObjek(m, 'dariTahunAjaran')),
    keTahunAjaran: TahunAjaran.fromJson(petaObjek(m, 'keTahunAjaran')),
    anggota: daftarObjek(m, 'anggota', KenaikanAnggota.fromJson),
  );

  @override
  JenisObjekPersetujuan get jenis => JenisObjekPersetujuan.kenaikan;

  /// §5.10 menutup tahun ajaran lama pada saat commit — [TahunAjaran.ditutup]
  /// adalah keadaan yang sama, dilihat dari sisi periode.
  final TahunAjaran dariTahunAjaran;
  final TahunAjaran keTahunAjaran;
  final List<KenaikanAnggota> anggota;

  @override
  PetaJson toJson() => {
    ...kepalaJson(),
    'dariTahunAjaran': dariTahunAjaran.toJson(),
    'keTahunAjaran': keTahunAjaran.toJson(),
    'anggota': [for (final a in anggota) a.toJson()],
  };

  PengajuanKenaikan copyWith({
    String? id,
    String? pembuat,
    DateTime? diajukanPada,
    KeputusanPersetujuan? keputusan,
    TahunAjaran? dariTahunAjaran,
    TahunAjaran? keTahunAjaran,
    List<KenaikanAnggota>? anggota,
  }) => PengajuanKenaikan(
    id: id ?? this.id,
    pembuat: pembuat ?? this.pembuat,
    diajukanPada: diajukanPada ?? this.diajukanPada,
    keputusan: keputusan ?? this.keputusan,
    dariTahunAjaran: dariTahunAjaran ?? this.dariTahunAjaran,
    keTahunAjaran: keTahunAjaran ?? this.keTahunAjaran,
    anggota: anggota ?? this.anggota,
  );

  @override
  bool operator ==(Object other) =>
      other is PengajuanKenaikan &&
      other.id == id &&
      other.pembuat == pembuat &&
      other.diajukanPada == diajukanPada &&
      other.keputusan == keputusan &&
      other.dariTahunAjaran == dariTahunAjaran &&
      other.keTahunAjaran == keTahunAjaran &&
      listEquals(other.anggota, anggota);

  @override
  int get hashCode => Object.hash(
    id,
    pembuat,
    diajukanPada,
    keputusan,
    dariTahunAjaran,
    keTahunAjaran,
    Object.hashAll(anggota),
  );

  @override
  String toString() =>
      'PengajuanKenaikan(${anggota.length} siswa, '
      '${dariTahunAjaran.label}→${keTahunAjaran.label})';
}

/// Kelompok persetujuan: satu keputusan untuk banyak pengajuan, dengan satu
/// nomor SK dan satu tanggal (§5.5 langkah 2, AC-22, model mental §3).
@immutable
class KelompokPersetujuan {
  const KelompokPersetujuan({
    required this.id,
    required this.nomorSk,
    required this.tanggal,
    required this.jenis,
    required this.anggotaId,
  });

  /// §5.5 langkah 1: antrean hanya bisa mengelompokkan event yang sejenis.
  /// Aturan itu dijaga di sini karena kelompok tidak bisa dibentuk tanpa
  /// daftar anggotanya.
  factory KelompokPersetujuan.dari(
    List<Pengajuan> anggota, {
    required String id,
    required String nomorSk,
    required DateTime tanggal,
  }) {
    if (anggota.isEmpty) {
      throw ArgumentError('kelompok persetujuan butuh minimal satu pengajuan');
    }
    final bentuk = anggota.first.jenis;
    for (final p in anggota) {
      if (p.jenis != bentuk) {
        throw ArgumentError(
          'kelompok harus homogen: $bentuk dan ${p.jenis} campur',
        );
      }
    }
    return KelompokPersetujuan(
      id: id,
      nomorSk: nomorSk,
      tanggal: tanggal,
      jenis: bentuk,
      anggotaId: [for (final p in anggota) p.id],
    );
  }

  factory KelompokPersetujuan.fromJson(PetaJson m) => KelompokPersetujuan(
    id: teksWajib(m, 'id'),
    nomorSk: teksWajib(m, 'nomorSk'),
    tanggal: tanggalWajib(m, 'tanggal'),
    jenis: enumDariKode(teksWajib(m, 'jenis'), JenisObjekPersetujuan.values),
    anggotaId: daftarTeks(m, 'anggotaId'),
  );

  final String id;

  /// Satu nomor SK untuk seluruh anggota — bukan per event (§3).
  final String nomorSk;

  /// Tanggal kalender, bukan cap waktu: SK berlaku pada harinya.
  final DateTime tanggal;

  final JenisObjekPersetujuan jenis;
  final List<String> anggotaId;

  int get jumlah => anggotaId.length;

  PetaJson toJson() => {
    'id': id,
    'nomorSk': nomorSk,
    'tanggal': kodeTanggal(tanggal),
    'jenis': jenis.name,
    'anggotaId': anggotaId,
  };

  KelompokPersetujuan copyWith({
    String? id,
    String? nomorSk,
    DateTime? tanggal,
    JenisObjekPersetujuan? jenis,
    List<String>? anggotaId,
  }) => KelompokPersetujuan(
    id: id ?? this.id,
    nomorSk: nomorSk ?? this.nomorSk,
    tanggal: tanggal ?? this.tanggal,
    jenis: jenis ?? this.jenis,
    anggotaId: anggotaId ?? this.anggotaId,
  );

  @override
  bool operator ==(Object other) =>
      other is KelompokPersetujuan &&
      other.id == id &&
      other.nomorSk == nomorSk &&
      other.tanggal == tanggal &&
      other.jenis == jenis &&
      listEquals(other.anggotaId, anggotaId);

  @override
  int get hashCode =>
      Object.hash(id, nomorSk, tanggal, jenis, Object.hashAll(anggotaId));

  @override
  String toString() =>
      'KelompokPersetujuan($nomorSk, ${kodeTanggal(tanggal)}, '
      '${anggotaId.length} anggota)';
}

/// Guard persetujuan gagal. [penolakan] dipakai layar untuk menampilkan
/// kalimat §5.5 — bukan untuk menolak tanpa suara.
final class PenyetujuanDitolak implements Exception {
  const PenyetujuanDitolak(this.penolakan);

  final PenolakanPenyetuju penolakan;

  @override
  String toString() => 'PenyetujuanDitolak(${penolakan.name})';
}

/// Antrean persetujuan — satu-satunya jalur tulis yang diizinkan di mobile
/// (§12 "satu jempol untuk persetujuan"). Keputusan tidak mengubah record
/// target: ia mengubah keadaan pengajuan, dan eksekusinya tetap di basis
/// data (§5.9).
abstract class PersetujuanRepository {
  /// §6.6: dua bagian daftar (event & klapper) — antrean hanya yang masih
  /// menunggu, riwayat keputusan dibaca lewat [pengajuanById].
  Future<List<Pengajuan>> antrean();

  Future<Pengajuan?> pengajuanById(String id);

  /// §5.5 — kelompok sejenis dengan satu SK + satu tanggal.
  Future<List<KelompokPersetujuan>> kelompok();

  Future<Pengajuan> putuskan({
    required String pengajuanId,
    required String aktor,
    required Peran peran,
    required JenisKeputusan jenis,
    String? catatan,
    DateTime? waktu,
    String? kelompokId,
  });

  /// Satu keputusan untuk seluruh anggota kelompok (AC-22): SK-nya satu,
  /// peristiwa auditnya tetap per event.
  Future<List<Pengajuan>> putuskanKelompok({
    required String kelompokId,
    required String aktor,
    required Peran peran,
    required JenisKeputusan jenis,
    String? catatan,
    DateTime? waktu,
  });
}

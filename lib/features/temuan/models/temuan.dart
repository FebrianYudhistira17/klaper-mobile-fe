import 'package:flutter/foundation.dart' show immutable;

import '../../../core/peran.dart';
import '../../../core/serialisasi.dart';

/// Prioritas temuan (§5.12). Urutannya bukan hiasan: TINGGI memblokir aktivasi
/// dan snapshot resmi, SEDANG memperingatkan, RENDAH informatif.
enum PrioritasTemuan { tinggi, sedang, rendah }

/// Status temuan. Operator tidak pernah memilihnya — "status ditetapkan
/// sistem setelah validasi ulang" (§5.12). Karena itu [diperbaiki] tidak punya
/// jalur tulis dari form operator.
enum StatusTemuan { terbuka, diperbaiki, diabaikan }

enum PenolakanAbaikan {
  sudahDiperbaiki,
  sudahDiabaikan,

  /// Mengabaikan temuan TINGGI hanya untuk SUPER_ADMIN (§5.12).
  peran,

  /// Alasan wajib, dan ikut tercatat sebagai aksi terpisah di audit.
  alasanWajib,
}

/// Satu baris "daftar perbaikan" (§5.12). Bukan bagian dari import batch:
/// temuan lahir dari validasi atas data yang sudah ada, sumbernya yang
/// menyebut asalnya.
///
/// [sumber] sengaja `String`. §5.2 memuat empat jalur lahirnya temuan
/// (BARU/PERBARUIAN/DUPLICATE/KOREKSI) tetapi dokumen tidak mendaftar himpunan
/// sumber yang tertutup, jadi enum di sini akan mengarang nilai yang tidak
/// bisa diverifikasi (pilot-audit B13).
@immutable
class Temuan {
  const Temuan({
    required this.id,
    required this.siswaId,
    required this.field,
    required this.prioritas,
    required this.status,
    required this.sumber,
    this.nilaiSekarang,
    this.nilaiUsulan,
    this.ditemukanPada,
    this.alasanAbaikan,
    this.diabaikanOleh,
  });

  factory Temuan.fromJson(PetaJson m) => Temuan(
    id: teksWajib(m, 'id'),
    siswaId: teksWajib(m, 'siswaId'),
    field: teksWajib(m, 'field'),
    prioritas: enumDariKode(teksWajib(m, 'prioritas'), PrioritasTemuan.values),
    status: enumDariKode(teksWajib(m, 'status'), StatusTemuan.values),
    sumber: teksWajib(m, 'sumber'),
    nilaiSekarang: teksOpsional(m, 'nilaiSekarang'),
    nilaiUsulan: teksOpsional(m, 'nilaiUsulan'),
    ditemukanPada: waktuOpsional(m, 'ditemukanPada'),
    alasanAbaikan: teksOpsional(m, 'alasanAbaikan'),
    diabaikanOleh: teksOpsional(m, 'diabaikanOleh'),
  );

  final String id;
  final String siswaId;

  /// Nama field yang bermasalah — tampil apa adanya di daftar (§5.12).
  final String field;
  final String? nilaiSekarang;
  final String? nilaiUsulan;
  final PrioritasTemuan prioritas;
  final StatusTemuan status;
  final String sumber;
  final DateTime? ditemukanPada;

  final String? alasanAbaikan;
  final String? diabaikanOleh;

  bool get terbuka => status == StatusTemuan.terbuka;

  /// §5.12 + §7.6: satu kondisi menahan dua hal — aktivasi siswa dan pengesahan
  /// snapshot resmi. Dokumen menyebut keduanya dalam kalimat yang sama, jadi
  /// hanya ada satu getter; pemanggil snapshot memakai nama yang sama.
  bool get memblokirAktivasi => terbuka && prioritas == PrioritasTemuan.tinggi;

  /// Aturan yang ditegakkan model, bukan layar: hanya SUPER_ADMIN, hanya untuk
  /// TINGGI yang masih terbuka, dan selalu dengan alasan (§5.12).
  ///
  /// Dokumen tidak mengatur siapa yang boleh mengabaikan SEDANG/RENDAH, jadi
  /// guard ini tidak diperluas ke sana — ia mengembalikan null dan menjadi
  /// pertanyaan terbuka, bukan keputusan sepihak.
  PenolakanAbaikan? penolakanAbaikan({
    required Peran peran,
    required String alasan,
  }) {
    if (status == StatusTemuan.diperbaiki) {
      return PenolakanAbaikan.sudahDiperbaiki;
    }
    if (status == StatusTemuan.diabaikan) {
      return PenolakanAbaikan.sudahDiabaikan;
    }
    if (prioritas == PrioritasTemuan.tinggi && !peran.bolehMenyetujui) {
      return PenolakanAbaikan.peran;
    }
    if (alasan.trim().isEmpty) return PenolakanAbaikan.alasanWajib;
    return null;
  }

  PetaJson toJson() => {
    'id': id,
    'siswaId': siswaId,
    'field': field,
    'prioritas': prioritas.name,
    'status': status.name,
    'sumber': sumber,
    'nilaiSekarang': nilaiSekarang,
    'nilaiUsulan': nilaiUsulan,
    'ditemukanPada': ditemukanPada == null ? null : kodeWaktu(ditemukanPada!),
    'alasanAbaikan': alasanAbaikan,
    'diabaikanOleh': diabaikanOleh,
  };

  Temuan copyWith({
    String? id,
    String? siswaId,
    String? field,
    PrioritasTemuan? prioritas,
    StatusTemuan? status,
    String? sumber,
    String? nilaiSekarang,
    String? nilaiUsulan,
    DateTime? ditemukanPada,
    String? alasanAbaikan,
    String? diabaikanOleh,
  }) => Temuan(
    id: id ?? this.id,
    siswaId: siswaId ?? this.siswaId,
    field: field ?? this.field,
    prioritas: prioritas ?? this.prioritas,
    status: status ?? this.status,
    sumber: sumber ?? this.sumber,
    nilaiSekarang: nilaiSekarang ?? this.nilaiSekarang,
    nilaiUsulan: nilaiUsulan ?? this.nilaiUsulan,
    ditemukanPada: ditemukanPada ?? this.ditemukanPada,
    alasanAbaikan: alasanAbaikan ?? this.alasanAbaikan,
    diabaikanOleh: diabaikanOleh ?? this.diabaikanOleh,
  );

  @override
  bool operator ==(Object other) =>
      other is Temuan &&
      other.id == id &&
      other.siswaId == siswaId &&
      other.field == field &&
      other.prioritas == prioritas &&
      other.status == status &&
      other.sumber == sumber &&
      other.nilaiSekarang == nilaiSekarang &&
      other.nilaiUsulan == nilaiUsulan &&
      other.ditemukanPada == ditemukanPada &&
      other.alasanAbaikan == alasanAbaikan &&
      other.diabaikanOleh == diabaikanOleh;

  @override
  int get hashCode => Object.hash(
    id,
    siswaId,
    field,
    prioritas,
    status,
    sumber,
    nilaiSekarang,
    nilaiUsulan,
    ditemukanPada,
    alasanAbaikan,
    diabaikanOleh,
  );

  @override
  String toString() => 'Temuan($field, ${prioritas.name}, ${status.name})';
}

/// Akses daftar perbaikan (§5.2, §5.12). Tidak ada "tulis temuan" di sini:
/// temuan lahir dari alur lain (impor, duplikat, koreksi), dan mobile hanya
/// mengubah statusnya lewat keputusan yang bisa diaudit.
abstract class TemuanRepository {
  /// §4.2 `/temuan` — daftar perbaikan per filter. Tanpa filter: semuanya,
  /// termasuk yang sudah selesai, karena audit menuntut jejaknya.
  Future<List<Temuan>> daftar({
    String? siswaId,
    StatusTemuan? status,
    PrioritasTemuan? prioritas,
  });

  /// Gerbang §5.12/§7.6: temuan yang menahan aktivasi siswa dan pengesahan
  /// snapshot resmi. Dipakai sebelum menulis, bukan sesudah.
  Future<List<Temuan>> pemblokir(String siswaId);

  /// Guard §5.12 ditegakkan oleh model ([Temuan.penolakanAbaikan]) — repo
  /// hanya punya satu jalur, jadi tidak ada tombol yang bisa lolos.
  Future<Temuan> abaikan({
    required String temuanId,
    required String aktor,
    required Peran peran,
    required String alasan,
  });
}

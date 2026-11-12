import 'package:flutter/foundation.dart' show immutable, listEquals;

import '../../../core/peran.dart';
import '../../../core/serialisasi.dart';

/// Jenis aksi — salah satu filter antrean audit (§6.7). Isinya hanya aksi yang
/// punya rujukan dokumen; tidak ada aksi umum seperti "lainnya", karena audit
/// yang bisa diisi apa saja tidak bisa difilter.
enum AksiAudit {
  /// Simpan siswa baru (§5.1 langkah 6).
  buat,

  /// Perubahan field (§6.7 before/after).
  ubah,

  /// Reveal nilai sensitif — tepat satu entri per reveal (§7.3, AC-69).
  bacaSensitif,

  /// Pencarian dengan NIK, dan pencarian pada umumnya (§5.11).
  cari,

  /// Commit batch import (§5.2).
  impor,

  /// Pengesahan klapper (§5.3 langkah 4).
  sahkanKlapper,

  /// Keputusan atas pengajuan (§5.5).
  setujui,

  /// Penolakan dengan catatan (§5.9 langkah 3).
  tolak,

  /// Berkas ekspor diambil — audit tercatat **saat diunduh**, bukan hanya
  /// saat dibuat (§5.13, §11.6).
  unduh,

  /// Anonimisasi UU PDP — satu entri dengan alasan (§5.8).
  anonimisasi,

  /// Merge duplikat, termasuk pengarsipan sumber (§5.7).
  merge,

  /// Kenaikan kelas massal (§5.10) — kelompok persetujuan tersendiri (AC-45).
  kenaikan,
}

/// Satu pasangan before/after pada entri audit (ux.md §6.7).
///
/// Nilai sensitif tidak pernah disimpan telanjang di sini: [sensitif] membuat
/// layar menyamarikannya, dan [versiEnkripsi] — kalau kolomnya ikut
/// terenkripsi — memberi angka untuk label `⌈terenkripsi:vN⌉` (AC-44).
@immutable
class PerubahanAudit {
  const PerubahanAudit({
    required this.field,
    required this.sensitif,
    this.sebelum,
    this.sesudah,
    this.versiEnkripsi,
  });

  factory PerubahanAudit.fromJson(PetaJson m) => PerubahanAudit(
    field: teksWajib(m, 'field'),
    sensitif: flag(m, 'sensitif'),
    sebelum: teksOpsional(m, 'sebelum'),
    sesudah: teksOpsional(m, 'sesudah'),
    versiEnkripsi: angkaOpsional(m, 'versiEnkripsi'),
  );

  final String field;
  final String? sebelum;
  final String? sesudah;
  final bool sensitif;

  /// null bila kolomnya hanya disamarkan, bukan dienkripsi.
  final int? versiEnkripsi;

  PetaJson toJson() => {
    'field': field,
    'sensitif': sensitif,
    'sebelum': sebelum,
    'sesudah': sesudah,
    'versiEnkripsi': versiEnkripsi,
  };

  PerubahanAudit copyWith({
    String? field,
    String? sebelum,
    String? sesudah,
    bool? sensitif,
    int? versiEnkripsi,
  }) => PerubahanAudit(
    field: field ?? this.field,
    sebelum: sebelum ?? this.sebelum,
    sesudah: sesudah ?? this.sesudah,
    sensitif: sensitif ?? this.sensitif,
    versiEnkripsi: versiEnkripsi ?? this.versiEnkripsi,
  );

  @override
  bool operator ==(Object other) =>
      other is PerubahanAudit &&
      other.field == field &&
      other.sebelum == sebelum &&
      other.sesudah == sesudah &&
      other.sensitif == sensitif &&
      other.versiEnkripsi == versiEnkripsi;

  @override
  int get hashCode =>
      Object.hash(field, sebelum, sesudah, sensitif, versiEnkripsi);

  @override
  String toString() => 'PerubahanAudit($field${sensitif ? ', sensitif' : ''})';
}

/// Entri log append-only (§6.7). Audit tidak punya jalur tulis ulang:
/// [copyWith] ada di sini hanya supaya test bisa menurunkan varian, bukan
/// untuk dipakai repository.
@immutable
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.waktu,
    required this.aktor,
    required this.peranAktor,
    required this.entitas,
    required this.entitasId,
    required this.aksi,
    this.perubahan = const [],
    this.alasan,
    this.nomorDokumen,
  });

  factory AuditEntry.fromJson(PetaJson m) => AuditEntry(
    id: teksWajib(m, 'id'),
    waktu: waktuWajib(m, 'waktu'),
    aktor: teksWajib(m, 'aktor'),
    peranAktor: enumDariKode(teksWajib(m, 'peranAktor'), Peran.values),
    entitas: teksWajib(m, 'entitas'),
    entitasId: teksWajib(m, 'entitasId'),
    aksi: enumDariKode(teksWajib(m, 'aksi'), AksiAudit.values),
    perubahan: daftarObjek(m, 'perubahan', PerubahanAudit.fromJson),
    alasan: teksOpsional(m, 'alasan'),
    nomorDokumen: teksOpsional(m, 'nomorDokumen'),
  );

  /// Bentuk khusus §7.3/AC-69: reveal nilai sensitif menghasilkan **tepat satu**
  /// entri, tanpa before/after — yang dibaca bukan diubah.
  factory AuditEntry.bacaSensitif({
    required String id,
    required DateTime waktu,
    required String aktor,
    required Peran peranAktor,
    required String siswaId,
    required String field,
  }) => AuditEntry(
    id: id,
    waktu: waktu,
    aktor: aktor,
    peranAktor: peranAktor,
    entitas: 'siswa',
    entitasId: siswaId,
    aksi: AksiAudit.bacaSensitif,
    perubahan: [PerubahanAudit(field: field, sensitif: true)],
  );

  final String id;

  /// Cap waktu UTC, tampil WIB (§15).
  final DateTime waktu;
  final String aktor;

  /// Peran aktor **pada saat aksi terjadi** — bukan peran sekarang. §6.7
  /// memfilter pada ini: ADMIN_SEKOLAH hanya melihat audit terbatas, yaitu
  /// tanpa entri milik SUPER_ADMIN.
  final Peran peranAktor;

  /// Nama tabel/objek, mis. `siswa`, `klapper_versi`. §5.8 bicara tentang
  /// "pratinjau per entitas (7 entitas)" tanpa mendaftar ketujuhnya, jadi
  /// nilainya `String` dan bukan enum (pilot-audit B13).
  final String entitas;
  final String entitasId;
  final AksiAudit aksi;
  final List<PerubahanAudit> perubahan;

  /// Wajib untuk aksi yang membutuhkannya: koreksi, merge, anonimisasi,
  /// abaikan temuan, tolak pengajuan (§7.2).
  final String? alasan;

  /// Nomor dokumen sumber, bila aksi bersandar pada naskah (§5.9 langkah 1).
  final String? nomorDokumen;

  /// §6.7 — pembatasan terlihat, bukan daftar yang diam-diam kosong.
  bool tampilUntuk(Peran peran) =>
      !(peran == Peran.adminSekolah && peranAktor == Peran.superAdmin);

  PetaJson toJson() => {
    'id': id,
    'waktu': kodeWaktu(waktu),
    'aktor': aktor,
    'peranAktor': peranAktor.name,
    'entitas': entitas,
    'entitasId': entitasId,
    'aksi': aksi.name,
    'perubahan': [for (final p in perubahan) p.toJson()],
    'alasan': alasan,
    'nomorDokumen': nomorDokumen,
  };

  AuditEntry copyWith({
    String? id,
    DateTime? waktu,
    String? aktor,
    Peran? peranAktor,
    String? entitas,
    String? entitasId,
    AksiAudit? aksi,
    List<PerubahanAudit>? perubahan,
    String? alasan,
    String? nomorDokumen,
  }) => AuditEntry(
    id: id ?? this.id,
    waktu: waktu ?? this.waktu,
    aktor: aktor ?? this.aktor,
    peranAktor: peranAktor ?? this.peranAktor,
    entitas: entitas ?? this.entitas,
    entitasId: entitasId ?? this.entitasId,
    aksi: aksi ?? this.aksi,
    perubahan: perubahan ?? this.perubahan,
    alasan: alasan ?? this.alasan,
    nomorDokumen: nomorDokumen ?? this.nomorDokumen,
  );

  @override
  bool operator ==(Object other) =>
      other is AuditEntry &&
      other.id == id &&
      other.waktu == waktu &&
      other.aktor == aktor &&
      other.peranAktor == peranAktor &&
      other.entitas == entitas &&
      other.entitasId == entitasId &&
      other.aksi == aksi &&
      listEquals(other.perubahan, perubahan) &&
      other.alasan == alasan &&
      other.nomorDokumen == nomorDokumen;

  @override
  int get hashCode => Object.hash(
    id,
    waktu,
    aktor,
    peranAktor,
    entitas,
    entitasId,
    aksi,
    Object.hashAll(perubahan),
    alasan,
    nomorDokumen,
  );

  @override
  String toString() => 'AuditEntry(${aksi.name}, $entitas#$entitasId)';
}

/// Penelusuran append-only (§4.2 `/audit`, §6.7).
///
/// Sengaja hanya baca. Peristiwa audit ditulis oleh mutasi domain masing-masing
/// (reveal di `SiswaRepository`, keputusan di `PersetujuanRepository`) —
/// memisahkannya ke repo terpisah memberi dua penulis untuk satu aturan
/// AC-69, dan yang kedua akan selalu tertinggal.
abstract class AuditRepository {
  /// §6.7: ADMIN_SEKOLAH hanya melihat aktivitas tanpa entri milik
  /// SUPER_ADMIN — pembatasannya di filter, bukan di layar.
  Future<List<AuditEntry>> semua({required Peran peran});

  /// §4.3 tab "Perubahan" — aktor, waktu, before/after untuk satu siswa.
  Future<List<AuditEntry>> untukSiswa({
    required String siswaId,
    required Peran peran,
  });
}

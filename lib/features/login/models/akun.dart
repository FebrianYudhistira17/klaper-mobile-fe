import 'package:flutter/foundation.dart' show immutable;

import '../../../core/peran.dart';

/// Akun yang berhasil masuk — hasil login.
///
/// Field minimum saja: NIP/nama lengkap dan atribut akun lain tidak didaftar
/// di dokumen yang bisa dibaca (pilot-audit B23), jadi tidak dikarang di sini.
/// [identitas] cukup untuk mengisi sesi (`Sesi.aktor`, sesi.dart).
@immutable
final class Akun {
  const Akun({required this.identitas, required this.peran});

  /// Identitas yang dipakai masuk — menjadi `Sesi.aktor` setelah login.
  final String identitas;

  /// Peran akun — penentu menu/aksi (ux.md §4.1, sesi.dart).
  final Peran peran;

  @override
  bool operator ==(Object other) =>
      other is Akun && other.identitas == identitas && other.peran == peran;

  @override
  int get hashCode => Object.hash(identitas, peran);

  @override
  String toString() => 'Akun($identitas, ${peran.name})';
}

/// Kredensial ditolak. Kalimatnya tinggal di layar, bukan di model (ux.md §15);
/// kalimat itu sendiri masih placeholder — pilot-audit B22.
final class KredensialSalah implements Exception {
  const KredensialSalah();

  @override
  String toString() => 'KredensialSalah';
}

/// Kegagalan transport saat masuk (500/jaringan). Berbeda dari
/// [KredensialSalah]: ini yang punya halaman galat + "Coba ulang" (ux.md §14),
/// itu tidak. Rujukan pesan transport: pilot-audit B7/B22.
final class LoginGagalDibaca implements Exception {
  const LoginGagalDibaca();

  @override
  String toString() => 'LoginGagalDibaca';
}

/// Abstract repository login — pola `PersetujuanRepository` (pengajuan.dart):
/// satu sumber aturan, mock memakai guard yang sama dengan API nyata nanti.
abstract class LoginRepository {
  /// Guard akun: lockout (PRD FR-AUTH-04) dan sesi 30 menit (FR-AUTH-10)
  /// sengaja TIDAK ada di sini — belum ada di dokumen yang bisa dibaca
  /// (pilot-audit B23), jadi hanya yang tertulis yang ditegakkan.
  Future<Akun> masuk({required String identitas, required String kataSandi});
}
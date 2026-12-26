import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/peran.dart';

/// Sesi kerja: akun yang sedang masuk dan peran yang sedang aktif.
///
/// Peran bukan parameter layar: PRD §2.3 menentukan menu mana yang dirender
/// per peran dan §11.1 menentukan field mana yang ada, jadi dua layar yang
/// membaca rekaman yang sama wajib melihat peran yang sama.
///
/// Login belum dibangun (§5.14 mayoritas semantik sesi/step-up); sampai itu
/// ada, [aktor] masih penanda fixture dan perannya bisa dipindah lewat pemilih
/// peran di layar pilot — keduanya dicatat di jejak audit, bukan dipakai
/// diam-diam.
@immutable
final class Sesi {
  const Sesi({required this.aktor, required this.peran});

  final String aktor;
  final Peran peran;

  @override
  bool operator ==(Object other) =>
      other is Sesi && other.aktor == aktor && other.peran == peran;

  @override
  int get hashCode => Object.hash(aktor, peran);

  @override
  String toString() => 'Sesi($aktor, ${peran.name})';
}

final class SesiNotifier extends Notifier<Sesi> {
  @override
  Sesi build() =>
      const Sesi(aktor: 'pengguna aktif (fixture)', peran: Peran.operatorTu);

  void gantiPeran(Peran peran) =>
      state = Sesi(aktor: state.aktor, peran: peran);

  /// Tulis hasil login — satu-satunya tempat sesi berganti aktor & peran.
  /// Dipanggil provider aksi login (login_providers.dart), bukan layar:
  /// peran bukan parameter layar (komentar di atas).
  void masuk({required String aktor, required Peran peran}) =>
      state = Sesi(aktor: aktor, peran: peran);
}

final sesiProvider = NotifierProvider<SesiNotifier, Sesi>(SesiNotifier.new);

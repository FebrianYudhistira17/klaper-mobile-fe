import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../../../app/sesi.dart';
import '../models/akun.dart';

/// Aksi masuk — pola `persetujuanAksiProvider` (antrean_persetujuan): layar
/// tidak menyentuh repository, dan titik tulis sesi hanya di sini.
///
/// Rute `/login` belum ada di peta §4.2 (pilot-audit B21), jadi provider ini
/// berdiri sendiri; layar yang memasangnya nanti tinggal memanggil [masuk].
final loginAksiProvider = AsyncNotifierProvider<LoginAksi, Akun?>(
  LoginAksi.new,
);

final class LoginAksi extends AsyncNotifier<Akun?> {
  @override
  FutureOr<Akun?> build() => null;

  /// Panggil repository, lalu tulis hasil ke sesi. Peran bukan parameter layar
  /// (sesi.dart): siapa yang memanggil [SesiNotifier.masuk] hanya di sini.
  Future<Akun> masuk({
    required String identitas,
    required String kataSandi,
  }) async {
    state = const AsyncLoading();
    try {
      final akun = await ref
          .read(loginRepositoryProvider)
          .masuk(identitas: identitas, kataSandi: kataSandi);
      ref
          .read(sesiProvider.notifier)
          .masuk(aktor: akun.identitas, peran: akun.peran);
      state = AsyncData(akun);
      return akun;
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}
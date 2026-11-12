import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Empat keadaan wajib setiap layar (ux.md §14: rangka / kosong / galat /
/// data) harus bisa dipaksa tanpa backend, karena galat dan kosong tidak
/// bisa diandalkan muncul dari data fixture.
///
/// Toggle-nya hidup di provider, bukan di repository: kalau ia menumpang di
/// mock, implementasi API nyata mewarisi tombol yang tidak boleh ada di
/// produksi.
enum KeadaanPaksa { data, muat, kosong, galat }

final class KeadaanPaksaNotifier extends Notifier<KeadaanPaksa> {
  @override
  KeadaanPaksa build() => KeadaanPaksa.data;

  void pilih(KeadaanPaksa keadaan) => state = keadaan;
}

final keadaanPaksaProvider =
    NotifierProvider<KeadaanPaksaNotifier, KeadaanPaksa>(
      KeadaanPaksaNotifier.new,
    );

/// Galat yang diciptakan keadaan uji — bukan kegagalan baca nyata.
final class KeadaanGalatDipaksa implements Exception {
  const KeadaanGalatDipaksa();
}

/// Future yang tidak pernah selesai, dipakai provider ketika keadaan dipaksa
/// `muat`. Sengaja bukan `Future.delayed`: timer yang masih berjalan saat uji
/// selesai adalah galat, dan rangka tidak punya batas waktu di dokumen.
final Future<void> muatTahan = Completer<void>().future;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../../../app/sesi.dart';
import '../models/pengajuan.dart';

/// §4.2 `/persetujuan` — antrean tunggal + kelompok (§6.6).
final antreanPersetujuanProvider = FutureProvider<List<Pengajuan>>(
  (ref) => ref.watch(persetujuanRepositoryProvider).antrean(),
);

/// §5.5 — kelompok sejenis dengan satu SK.
final kelompokPersetujuanProvider = FutureProvider<List<KelompokPersetujuan>>(
  (ref) => ref.watch(persetujuanRepositoryProvider).kelompok(),
);

final pengajuanProvider = FutureProvider.family<Pengajuan?, String>(
  (ref, id) => ref.watch(persetujuanRepositoryProvider).pengajuanById(id),
);

/// Aksi jempol tunggal mobile (§12). Guard AC-03/§5.9 ada di repository dan
/// model; provider ini hanya memastikan layar ikut membaca ulang setelah
/// keputusan tertulis — bukan tempat menaruh aturannya.
final persetujuanAksiProvider =
    AsyncNotifierProvider<PersetujuanAksi, List<Pengajuan>?>(
      PersetujuanAksi.new,
    );

final class PersetujuanAksi extends AsyncNotifier<List<Pengajuan>?> {
  @override
  FutureOr<List<Pengajuan>?> build() => null;

  Future<Pengajuan> putuskan({
    required String pengajuanId,
    required JenisKeputusan jenis,
    String? catatan,
  }) async {
    state = const AsyncLoading();
    final sesi = ref.read(sesiProvider);
    try {
      final hasil = await ref
          .read(persetujuanRepositoryProvider)
          .putuskan(
            pengajuanId: pengajuanId,
            aktor: sesi.aktor,
            peran: sesi.peran,
            jenis: jenis,
            catatan: catatan,
          );
      ref.invalidate(antreanPersetujuanProvider);
      ref.invalidate(pengajuanProvider(pengajuanId));
      state = AsyncData([hasil]);
      return hasil;
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }

  Future<List<Pengajuan>> putuskanKelompok({
    required String kelompokId,
    required JenisKeputusan jenis,
    String? catatan,
  }) async {
    state = const AsyncLoading();
    final sesi = ref.read(sesiProvider);
    try {
      final hasil = await ref
          .read(persetujuanRepositoryProvider)
          .putuskanKelompok(
            kelompokId: kelompokId,
            aktor: sesi.aktor,
            peran: sesi.peran,
            jenis: jenis,
            catatan: catatan,
          );
      ref.invalidate(antreanPersetujuanProvider);
      ref.invalidate(kelompokPersetujuanProvider);
      state = AsyncData(hasil);
      return hasil;
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../../../app/sesi.dart';
import '../models/temuan.dart';

/// Filter daftar §4.2 `/temuan`. Hanya field yang dokumen menjadikannya
/// penyaring; tidak ada filter yang dikarang.
@immutable
final class FilterTemuan {
  const FilterTemuan({this.siswaId, this.status, this.prioritas});

  final String? siswaId;
  final StatusTemuan? status;
  final PrioritasTemuan? prioritas;

  @override
  bool operator ==(Object other) =>
      other is FilterTemuan &&
      other.siswaId == siswaId &&
      other.status == status &&
      other.prioritas == prioritas;

  @override
  int get hashCode => Object.hash(siswaId, status, prioritas);
}

final daftarTemuanProvider = FutureProvider.family<List<Temuan>, FilterTemuan>(
  (ref, filter) => ref
      .watch(temuanRepositoryProvider)
      .daftar(
        siswaId: filter.siswaId,
        status: filter.status,
        prioritas: filter.prioritas,
      ),
);

/// Gerbang §5.12/§7.6 — dibaca sebelum aktivasi atau pengesahan snapshot,
/// bukan sesudah.
final temuanPemblokirProvider = FutureProvider.family<List<Temuan>, String>(
  (ref, siswaId) => ref.watch(temuanRepositoryProvider).pemblokir(siswaId),
);

final temuanAksiProvider = AsyncNotifierProvider<TemuanAksi, Temuan?>(
  TemuanAksi.new,
);

final class TemuanAksi extends AsyncNotifier<Temuan?> {
  @override
  FutureOr<Temuan?> build() => null;

  Future<Temuan> abaikan({
    required String temuanId,
    required String alasan,
  }) async {
    state = const AsyncLoading();
    final sesi = ref.read(sesiProvider);
    try {
      final hasil = await ref
          .read(temuanRepositoryProvider)
          .abaikan(
            temuanId: temuanId,
            aktor: sesi.aktor,
            peran: sesi.peran,
            alasan: alasan,
          );
      ref.invalidate(daftarTemuanProvider);
      ref.invalidate(temuanPemblokirProvider(hasil.siswaId));
      state = AsyncData(hasil);
      return hasil;
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../models/klapper.dart';

/// Argumen daftar versi Klapper: angkatan + mode (§5.4).
@immutable
final class KunciAngkatan {
  const KunciAngkatan(this.angkatan, [this.mode = ModeKlapper.angkatan]);

  final String angkatan;
  final ModeKlapper mode;

  @override
  bool operator ==(Object other) =>
      other is KunciAngkatan &&
      other.angkatan == angkatan &&
      other.mode == mode;

  @override
  int get hashCode => Object.hash(angkatan, mode);
}

/// §4.2 `/klapper/:angkatan` — semua versi, termasuk yang sudah diganti.
final versiAngkatanProvider =
    FutureProvider.family<List<VersiKlapper>, KunciAngkatan>(
      (ref, kunci) =>
          ref.watch(klapperRepositoryProvider).versiAngkatan(kunci.angkatan),
    );

final versiKiniProvider = FutureProvider.family<VersiKlapper?, KunciAngkatan>(
  (ref, kunci) => ref
      .watch(klapperRepositoryProvider)
      .versiKini(kunci.angkatan, mode: kunci.mode),
);

/// Satu versi utuh — baris, hash konten, dan rantai `menunjukVersiId` (§5.4).
final versiKlapperProvider = FutureProvider.family<VersiKlapper?, String>(
  (ref, id) => ref.watch(klapperRepositoryProvider).versiById(id),
);

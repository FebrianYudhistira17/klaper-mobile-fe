import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../models/kelas.dart';

/// Header profil menjawab "di kelas mana" (§4.3) — null untuk siswa yang belum
/// pernah ditempatkan.
final penempatanAktifProvider = FutureProvider.family<Penempatan?, String>(
  (ref, siswaId) => ref.watch(kelasRepositoryProvider).penempatanAktif(siswaId),
);

/// §4.3 tab "Riwayat Kelas".
final riwayatKelasProvider = FutureProvider.family<List<Penempatan>, String>(
  (ref, siswaId) => ref.watch(kelasRepositoryProvider).riwayatKelas(siswaId),
);

/// Rombel resolved dari sebuah id — dipakai daftar dan dokumen sekaligus,
/// supaya nama kelas tidak ditulis ulang di dua tempat.
final rombelProvider = FutureProvider.family<Rombel?, String>(
  (ref, id) => ref.watch(kelasRepositoryProvider).rombelById(id),
);

/// Tahun ajaran yang sedang berjalan (§5.12 mengunci yang sudah ditutup).
final tahunAjaranAktifProvider = FutureProvider<TahunAjaran>(
  (ref) => ref.watch(kelasRepositoryProvider).tahunAjaranAktif(),
);

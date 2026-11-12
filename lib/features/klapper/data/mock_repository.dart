import '../models/klapper.dart';
import 'fixture_klapper.dart';

/// Mock repository — pengganti API NestJS (lihat `lib/app/repositories.dart`).
class MockKlapperRepository implements KlapperRepository {
  MockKlapperRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  bool gagalakan = false;

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  T _guard<T>(T Function() baca) {
    if (gagalakan) throw KlapperGagalDibaca();
    return baca();
  }

  @override
  Future<List<VersiKlapper>> versiAngkatan(String angkatan) async {
    await _hold();
    return _guard(() {
      final rows = [
        for (final v in FixtureKlapper.semua)
          if (v.angkatan == angkatan) v,
      ]..sort((a, b) => b.nomorVersi.compareTo(a.nomorVersi));
      return rows;
    });
  }

  @override
  Future<VersiKlapper?> versiById(String id) async {
    await _hold();
    return _guard(() {
      for (final v in FixtureKlapper.semua) {
        if (v.id == id) return v;
      }
      return null;
    });
  }

  @override
  Future<VersiKlapper?> versiKini(
    String angkatan, {
    ModeKlapper mode = ModeKlapper.angkatan,
  }) async {
    await _hold();
    return _guard(() => FixtureKlapper.kini(angkatan, mode: mode));
  }
}

class KlapperGagalDibaca implements Exception {
  final String pesan = 'Versi klapper gagal dibaca dari basis data.';
}

import '../models/kelas.dart';
import 'fixture_kelas.dart';

/// Mock repository — pengganti API NestJS. Diganti tanpa mengubah layar:
/// hanya provider di `lib/app/repositories.dart` yang menunjuk ke sini.
class MockKelasRepository implements KelasRepository {
  MockKelasRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  bool gagalakan = false;

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  T _guard<T>(T Function() baca) {
    if (gagalakan) throw KelasGagalDibaca();
    return baca();
  }

  @override
  Future<List<Penempatan>> riwayatKelas(String siswaId) async {
    await _hold();
    return _guard(() {
      final rows = [
        for (final p in FixtureKelas.penempatan)
          if (p.siswaId == siswaId) p,
      ]..sort((a, b) => b.mulai.compareTo(a.mulai));
      return rows;
    });
  }

  @override
  Future<Penempatan?> penempatanAktif(String siswaId) async {
    await _hold();
    return _guard(() => FixtureKelas.aktifUntuk(siswaId));
  }

  @override
  Future<Rombel?> rombelById(String id) async {
    await _hold();
    return _guard(() {
      for (final r in FixtureKelas.rombel) {
        if (r.id == id) return r;
      }
      return null;
    });
  }

  @override
  Future<TahunAjaran> tahunAjaranAktif() async {
    await _hold();
    return _guard(() {
      final aktif = [
        for (final t in FixtureKelas.tahunAjaran)
          if (!t.ditutup) t,
      ];
      // Satu tahun ajaran aktif adalah aturan basis data, bukan pilihan
      // tampilan: dua yang terbuka berarti fixture/API tidak konsisten.
      if (aktif.length != 1) {
        throw TahunAjaranAktifTidakTunggal(aktif.length);
      }
      return aktif.single;
    });
  }
}

class KelasGagalDibaca implements Exception {
  final String pesan = 'Data kelas gagal dibaca dari basis data.';
}

class TahunAjaranAktifTidakTunggal implements Exception {
  const TahunAjaranAktifTidakTunggal(this.jumlah);

  final int jumlah;
}

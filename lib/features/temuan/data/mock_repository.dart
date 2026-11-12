import '../../../core/peran.dart';
import '../models/temuan.dart';
import 'fixture_temuan.dart';

/// Mock repository — pengganti API NestJS (lihat `lib/app/repositories.dart`).
class MockTemuanRepository implements TemuanRepository {
  MockTemuanRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  final Map<String, Temuan> _temuan = {
    for (final t in FixtureTemuan.semua) t.id: t,
  };

  bool gagalakan = false;

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  void _guard() {
    if (gagalakan) throw TemuanGagalDibaca();
  }

  @override
  Future<List<Temuan>> daftar({
    String? siswaId,
    StatusTemuan? status,
    PrioritasTemuan? prioritas,
  }) async {
    await _hold();
    _guard();
    // Urutan daftar tidak ditetapkan dokumen (§5.2 hanya menyebut filter),
    // jadi urutan fixture dipertahankan apa adanya alih-alih mengarang sort.
    return [
      for (final t in _temuan.values)
        if ((siswaId == null || t.siswaId == siswaId) &&
            (status == null || t.status == status) &&
            (prioritas == null || t.prioritas == prioritas))
          t,
    ];
  }

  @override
  Future<List<Temuan>> pemblokir(String siswaId) async {
    await _hold();
    _guard();
    return [
      for (final t in _temuan.values)
        if (t.siswaId == siswaId && t.memblokirAktivasi) t,
    ];
  }

  @override
  Future<Temuan> abaikan({
    required String temuanId,
    required String aktor,
    required Peran peran,
    required String alasan,
  }) async {
    await _hold();
    _guard();
    final temuan = _temuan[temuanId];
    if (temuan == null) throw TemuanTidakDitemukan(temuanId);
    final tolak = temuan.penolakanAbaikan(peran: peran, alasan: alasan);
    if (tolak != null) throw PengabaianDitolak(tolak);
    final diabaikan = temuan.copyWith(
      status: StatusTemuan.diabaikan,
      alasanAbaikan: alasan,
      diabaikanOleh: aktor,
    );
    _temuan[temuanId] = diabaikan;
    return diabaikan;
  }
}

/// Guard §5.12 gagal — [penolakan] adalah alasannya, kalimat UI diambil dari
/// dokumen, bukan dari sini.
final class PengabaianDitolak implements Exception {
  const PengabaianDitolak(this.penolakan);

  final PenolakanAbaikan penolakan;

  @override
  String toString() => 'PengabaianDitolak(${penolakan.name})';
}

class TemuanGagalDibaca implements Exception {
  final String pesan = 'Daftar temuan gagal dibaca dari basis data.';
}

final class TemuanTidakDitemukan implements Exception {
  const TemuanTidakDitemukan(this.id);

  final String id;

  @override
  String toString() => 'TemuanTidakDitemukan($id)';
}

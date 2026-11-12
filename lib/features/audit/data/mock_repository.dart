import '../../../core/peran.dart';
import '../models/audit.dart';
import 'fixture_audit.dart';

/// Mock repository — pengganti API NestJS (lihat `lib/app/repositories.dart`).
///
/// Hanya baca, sesuai antarmuka: penulis peristiwa adalah domain yang
/// bersangkutan, bukan layar audit.
class MockAuditRepository implements AuditRepository {
  MockAuditRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  final List<AuditEntry> _entri = FixtureAudit.semua;

  bool gagalakan = false;

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  void _guard() {
    if (gagalakan) throw AuditGagalDibaca();
  }

  @override
  Future<List<AuditEntry>> semua({required Peran peran}) async {
    await _hold();
    _guard();
    // Log append-only dibaca apa adanya: urutan disimpan = urutan terjadi.
    return [
      for (final e in _entri)
        if (e.tampilUntuk(peran)) e,
    ];
  }

  @override
  Future<List<AuditEntry>> untukSiswa({
    required String siswaId,
    required Peran peran,
  }) async {
    await _hold();
    _guard();
    return [
      for (final e in _entri)
        if (e.entitas == 'siswa' &&
            e.entitasId == siswaId &&
            e.tampilUntuk(peran))
          e,
    ];
  }
}

class AuditGagalDibaca implements Exception {
  final String pesan = 'Jejak audit gagal dibaca dari basis data.';
}

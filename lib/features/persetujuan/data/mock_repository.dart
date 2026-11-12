import '../../../core/peran.dart';
import '../models/pengajuan.dart';
import 'fixture_pengajuan.dart';

/// Mock repository — pengganti API NestJS (lihat `lib/app/repositories.dart`).
///
/// Store-nya in-memory dan perubahan hilang saat aplikasi restart: itu memang
/// isinya di Fase 2. Guardnya tetap jalan, karena guard yang hanya ada di
/// tombol akan hilang bersama tombolnya.
class MockPersetujuanRepository implements PersetujuanRepository {
  /// Baris bawaan adalah fixture; uji yang butuh antrean dengan bentuk
  /// tertentu (mis. kelompok yang masih menunggu) boleh menggantinya.
  MockPersetujuanRepository({
    this.delay = const Duration(milliseconds: 400),
    Iterable<Pengajuan>? pengajuan,
    Iterable<KelompokPersetujuan>? kelompok,
  }) : _pengajuan = {
         for (final p in pengajuan ?? FixturePengajuan.semua) p.id: p,
       },
       _kelompok = {
         for (final k in kelompok ?? FixturePengajuan.semuaKelompok) k.id: k,
       };

  final Duration delay;

  final Map<String, Pengajuan> _pengajuan;
  final Map<String, KelompokPersetujuan> _kelompok;

  bool gagalakan = false;

  /// Peristiwa keputusan yang berhasil ditulis — yang dibaca AuditRepository
  /// nyata nanti; di fixture ini cukup bisa dilihat langsung saat uji.
  final List<KeputusanPersetujuan> keputusanTercatat = [];

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  void _guard() {
    if (gagalakan) throw PersetujuanGagalDibaca();
  }

  @override
  Future<List<Pengajuan>> antrean() async {
    await _hold();
    _guard();
    final rows = [
      for (final p in _pengajuan.values)
        if (p.menunggu) p,
    ]..sort((a, b) => a.diajukanPada.compareTo(b.diajukanPada));
    return rows;
  }

  @override
  Future<Pengajuan?> pengajuanById(String id) async {
    await _hold();
    _guard();
    return _pengajuan[id];
  }

  @override
  Future<List<KelompokPersetujuan>> kelompok() async {
    await _hold();
    _guard();
    return [for (final k in _kelompok.values) k];
  }

  @override
  Future<Pengajuan> putuskan({
    required String pengajuanId,
    required String aktor,
    required Peran peran,
    required JenisKeputusan jenis,
    String? catatan,
    DateTime? waktu,
    String? kelompokId,
  }) async {
    await _hold();
    _guard();
    final pengajuan = _pengajuan[pengajuanId];
    if (pengajuan == null) throw PersetujuanTidakDitemukan(pengajuanId);
    final tolak = pengajuan.penolakanUntuk(aktor: aktor, peran: peran);
    if (tolak != null) throw PenyetujuanDitolak(tolak);
    final keputusan = _keputusan(
      aktor: aktor,
      peran: peran,
      jenis: jenis,
      catatan: catatan,
      waktu: waktu,
      kelompokId: kelompokId,
    );
    return _tulis(pengajuan, keputusan);
  }

  @override
  Future<List<Pengajuan>> putuskanKelompok({
    required String kelompokId,
    required String aktor,
    required Peran peran,
    required JenisKeputusan jenis,
    String? catatan,
    DateTime? waktu,
  }) async {
    await _hold();
    _guard();
    final kelompok = _kelompok[kelompokId];
    if (kelompok == null) {
      throw PersetujuanTidakDitemukan(kelompokId);
    }
    // Satu SK = satu keputusan: kalau satu anggota ditolak, tidak ada yang
    // tertulis — sebagian kelompok yang sudah terputus tidak bisa dijelaskan
    // ke pengguna maupun ke audit.
    final anggota = [
      for (final id in kelompok.anggotaId)
        _pengajuan[id] ?? (throw PersetujuanTidakDitemukan(id)),
    ];
    final keputusan = _keputusan(
      aktor: aktor,
      peran: peran,
      jenis: jenis,
      catatan: catatan,
      waktu: waktu,
      kelompokId: kelompokId,
    );
    for (final p in anggota) {
      final tolak = p.penolakanUntuk(aktor: aktor, peran: peran);
      if (tolak != null) throw PenyetujuanDitolak(tolak);
      if (!keputusan.catatanLengkap) {
        throw const PenyetujuanDitolak(PenolakanPenyetuju.catatanWajib);
      }
    }
    return [for (final p in anggota) _tulis(p, keputusan)];
  }

  /// Semua guard dijaga di sini supaya tidak ada jalur tulis yang lolos.
  KeputusanPersetujuan _keputusan({
    required String aktor,
    required Peran peran,
    required JenisKeputusan jenis,
    String? catatan,
    DateTime? waktu,
    String? kelompokId,
  }) {
    final keputusan = KeputusanPersetujuan(
      jenis: jenis,
      aktor: aktor,
      waktu: waktu?.toUtc() ?? DateTime.utc(2026, 11, 6, 3, 0),
      catatan: catatan,
      kelompokId: kelompokId,
    );
    if (!keputusan.catatanLengkap) {
      throw const PenyetujuanDitolak(PenolakanPenyetuju.catatanWajib);
    }
    return keputusan;
  }

  Pengajuan _tulis(Pengajuan sumber, KeputusanPersetujuan keputusan) {
    final final_ = switch (sumber) {
      final PengajuanStatus p => p.copyWith(keputusan: keputusan),
      final PengajuanKlapper p => p.copyWith(keputusan: keputusan),
      final PengajuanKenaikan p => p.copyWith(keputusan: keputusan),
    };
    _pengajuan[sumber.id] = final_;
    keputusanTercatat.add(keputusan);
    return final_;
  }
}

class PersetujuanGagalDibaca implements Exception {
  final String pesan = 'Antrean persetujuan gagal dibaca dari basis data.';
}

final class PersetujuanTidakDitemukan implements Exception {
  const PersetujuanTidakDitemukan(this.id);

  final String id;

  @override
  String toString() => 'PersetujuanTidakDitemukan($id)';
}

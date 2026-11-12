import '../models/siswa.dart';
import 'fixture_siswa.dart';

class DataTelahBerubah implements Exception {
  final String pesan = 'Data berubah di database sejak layar dibuka.';
}

/// Mock repository — pengganti API NestJS (basis data satu-satunya penulis).
class MockSiswaRepository implements SiswaRepository {
  MockSiswaRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  final Map<String, Siswa> _store = {
    for (final s in FixtureSiswa.semua) s.id: s,
  };

  /// Toggle untuk menguji keadaan error tanpa backend.
  bool gagalakan = false;

  final List<(String, String)> auditBacaSensitif = [];
  int _eventNomor = 5000;

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  @override
  Future<Siswa?> siswaById(String id) async {
    await _hold();
    if (gagalakan) throw DataTelahBerubah();
    return _store[id];
  }

  @override
  Future<List<Siswa>> daftar() async {
    await _hold();
    if (gagalakan) throw DataTelahBerubah();
    return _tampil;
  }

  @override
  Future<List<Siswa>> cari(String kueri) async {
    await _hold();
    if (gagalakan) throw DataTelahBerubah();
    final q = kueri.trim().toLowerCase();
    // Kueri kosong bukan "tidak ada hasil": §6.2 menempelkan pencarian pada
    // daftar, jadi yang tersisa adalah daftar itu sendiri.
    if (q.isEmpty) return _tampil;
    return [
      for (final s in _tampil)
        if (_cocok(s, q)) s,
    ];
  }

  /// Arsip disaring di sini, bukan di layar (§11.8). Dokumen tidak menetapkan
  /// urutan hasil pencarian maupun daftar (§5.11 hanya menetapkan field yang
  /// dicocokkan), jadi abjad — sama seperti mode abjad klapper (§5.4).
  List<Siswa> get _tampil => [
    for (final s in _store.values)
      if (s.tampilDiCarian) s,
  ]..sort((a, b) => a.nama.compareTo(b.nama));

  bool _cocok(Siswa s, String q) =>
      s.nama.toLowerCase().contains(q) ||
      (s.alias?.toLowerCase().contains(q) ?? false) ||
      s.nis.toLowerCase() == q ||
      s.nisn.toLowerCase() == q ||
      s.nisLama.any((lama) => lama.toLowerCase() == q);

  @override
  Future<StatusEvent> ajukanEventStatus({
    required String siswaId,
    required SiswaStatus dari,
    required SiswaStatus ke,
    required DateTime tanggalEfektif,
    required String alasan,
    String? nomorDokumen,
  }) async {
    await _hold();
    final event = StatusEvent(
      nomor: ++_eventNomor,
      status: ke,
      tanggalEfektif: tanggalEfektif,
      aktor: 'pengguna aktif (fixture)',
      alasan: alasan,
      nomorDokumen: nomorDokumen,
      keadaan: EventKeadaan.pending,
    );
    final siswa = _store[siswaId]!;
    _store[siswaId] = siswa.copyWith(
      statusRiwayat: [event, ...siswa.statusRiwayat],
    );
    return event;
  }

  @override
  Future<void> catatAuditBacaSensitif({
    required String siswaId,
    required String field,
    required String aktor,
  }) async {
    auditBacaSensitif.add((siswaId, field));
  }
}

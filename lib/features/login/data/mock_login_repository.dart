import '../models/akun.dart';
import 'fixture_akun.dart';

/// Mock repository login — pengganti API NestJS (lihat `lib/app/repositories.dart`).
///
/// Guard hanya menegakkan yang tertulis di dokumen: kredensial cocok atau
/// tidak. Lockout (FR-AUTH-04) dan sesi 30 menit (FR-AUTH-10) sengaja tidak
/// ada di sini — pilot-audit B23.
class MockLoginRepository implements LoginRepository {
  /// Baris bawaan adalah fixture; uji yang butuh kredensial berbeda boleh
  /// menggantinya.
  MockLoginRepository({
    this.delay = const Duration(milliseconds: 400),
    Iterable<FixtureAkun>? akun,
  }) : _akun = akun?.toList() ?? FixtureAkun.semua;

  final Duration delay;
  final List<FixtureAkun> _akun;

  /// Toggle uji: kegagalan transport (500/jaringan). Satu-satunya jalan ke
  /// [LoginGagalDibaca] — kelas galat yang berbeda dari [KredensialSalah].
  bool gagalakan = false;

  /// Identitas yang dikirim, dalam urutan panggilan — dipakai uji untuk
  /// membuktikan "tidak ada panggilan" dan "submit ganda tertahan", sama
  /// seperti `keputusanTercatat` di repository persetujuan.
  final List<String> masukTercatat = [];

  Future<void> _hold() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  @override
  Future<Akun> masuk({
    required String identitas,
    required String kataSandi,
  }) async {
    masukTercatat.add(identitas);
    await _hold();
    if (gagalakan) throw const LoginGagalDibaca();
    for (final a in _akun) {
      if (a.identitas == identitas && a.kataSandi == kataSandi) {
        return a.jadiAkun();
      }
    }
    throw const KredensialSalah();
  }
}
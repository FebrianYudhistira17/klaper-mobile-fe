import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klapper_mobile/app/kebijakan_ulang.dart';
import 'package:klapper_mobile/app/repositories.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/audit/data/mock_repository.dart';
import 'package:klapper_mobile/features/kelas/data/mock_repository.dart';
import 'package:klapper_mobile/features/klapper/data/mock_repository.dart';
import 'package:klapper_mobile/features/login/data/mock_login_repository.dart';
import 'package:klapper_mobile/features/persetujuan/data/mock_repository.dart';
import 'package:klapper_mobile/features/siswa/data/mock_repository.dart';
import 'package:klapper_mobile/features/temuan/data/mock_repository.dart';

/// Instance repository fixture uji dalam satu record: satu tempat yang
/// memutuskan bahwa datanya buatan dan `delay`-nya nol.
///
/// Daftarnya tidak pernah disimpan sebagai `List<Override>`: Riverpod 3 tidak
/// mengekspor nama tipe itu, jadi setiap pemanggil membangun daftar override-
/// nya sendiri inline dari record ini.
({
  MockAuditRepository audit,
  MockKelasRepository kelas,
  MockKlapperRepository klapper,
  MockLoginRepository login,
  MockPersetujuanRepository persetujuan,
  MockSiswaRepository siswa,
  MockTemuanRepository temuan,
})
repositoriUji({
  MockLoginRepository? login,
  MockSiswaRepository? siswa,
  MockPersetujuanRepository? persetujuan,
}) => (
  siswa: siswa ?? MockSiswaRepository(delay: Duration.zero),
  kelas: MockKelasRepository(delay: Duration.zero),
  klapper: MockKlapperRepository(delay: Duration.zero),
  login: login ?? MockLoginRepository(delay: Duration.zero),
  persetujuan: persetujuan ?? MockPersetujuanRepository(delay: Duration.zero),
  temuan: MockTemuanRepository(delay: Duration.zero),
  audit: MockAuditRepository(delay: Duration.zero),
);

/// Wadah provider untuk uji yang membaca state tanpa widget.
ProviderContainer wadahUji({
  MockLoginRepository? login,
  MockSiswaRepository? siswa,
  MockPersetujuanRepository? persetujuan,
}) {
  final r = repositoriUji(login: login, siswa: siswa, persetujuan: persetujuan);
  return ProviderContainer(
    retry: kebijakanUlang,
    overrides: [
      siswaRepositoryProvider.overrideWithValue(r.siswa),
      kelasRepositoryProvider.overrideWithValue(r.kelas),
      klapperRepositoryProvider.overrideWithValue(r.klapper),
      loginRepositoryProvider.overrideWithValue(r.login),
      persetujuanRepositoryProvider.overrideWithValue(r.persetujuan),
      temuanRepositoryProvider.overrideWithValue(r.temuan),
      auditRepositoryProvider.overrideWithValue(r.audit),
    ],
  );
}

/// ProviderScope uji: semua repository fixture dengan `delay: Duration.zero`,
/// dan kebijakan ulang yang sama dengan produksi.
///
/// Tanpa override, `pumpAndSettle` menunggu 400 ms bawaan mock dan uji yang
/// lupa memberi delay nol lolos sambil menguji rangka, bukan datanya. Tanpa
/// [kebijakanUlang], bacaan yang gagal di-retry senyap oleh Riverpod dan
/// keadaan galat tidak pernah sampai ke layar.
///
/// Instance dibuat baru tiap panggilan supaya `gagalakan` dan jejak audit
/// tidak bocor antar uji.
Widget scopeUji({
  required Widget child,
  MockLoginRepository? login,
  MockSiswaRepository? siswa,
  MockPersetujuanRepository? persetujuan,
}) {
  final r = repositoriUji(login: login, siswa: siswa, persetujuan: persetujuan);
  return ProviderScope(
    retry: kebijakanUlang,
    overrides: [
      siswaRepositoryProvider.overrideWithValue(r.siswa),
      kelasRepositoryProvider.overrideWithValue(r.kelas),
      klapperRepositoryProvider.overrideWithValue(r.klapper),
      loginRepositoryProvider.overrideWithValue(r.login),
      persetujuanRepositoryProvider.overrideWithValue(r.persetujuan),
      temuanRepositoryProvider.overrideWithValue(r.temuan),
      auditRepositoryProvider.overrideWithValue(r.audit),
    ],
    child: child,
  );
}

/// Pembungkus uji standar: [scopeUji] + MaterialApp dengan tema Klapper.
Widget bungkusUji(
  Widget child, {
  MockSiswaRepository? siswa,
  ThemeMode themeMode = ThemeMode.light,
}) => scopeUji(
  siswa: siswa,
  child: MaterialApp(
    theme: KlapperTheme.light(),
    darkTheme: KlapperTheme.dark(),
    themeMode: themeMode,
    home: child,
  ),
);

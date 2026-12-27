import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/audit/data/mock_repository.dart';
import '../features/audit/models/audit.dart';
import '../features/kelas/data/mock_repository.dart';
import '../features/kelas/models/kelas.dart';
import '../features/klapper/data/mock_repository.dart';
import '../features/klapper/models/klapper.dart';
import '../features/login/data/mock_login_repository.dart';
import '../features/login/models/akun.dart';
import '../features/persetujuan/data/mock_repository.dart';
import '../features/persetujuan/models/pengajuan.dart';
import '../features/siswa/data/mock_repository.dart';
import '../features/siswa/models/siswa.dart';
import '../features/temuan/data/mock_repository.dart';
import '../features/temuan/models/temuan.dart';

/// Titik ganti fixture → API nyata. Inilah satu-satunya file yang tahu bahwa
/// datanya masih buatan (plan.md Fase 2 butir 5): ketika backend tiba, tipe
/// di sebelah kanan tetap `...Repository`, hanya konstruktor Mock-nya yang
/// berpindah ke implementasi HTTP. Tidak ada layar yang menyentuh repository
/// langsung (CONTRIBUTING "Cara menambah layar" butir 3).
final siswaRepositoryProvider = Provider<SiswaRepository>(
  (ref) => MockSiswaRepository(),
);

final kelasRepositoryProvider = Provider<KelasRepository>(
  (ref) => MockKelasRepository(),
);

final klapperRepositoryProvider = Provider<KlapperRepository>(
  (ref) => MockKlapperRepository(),
);

final loginRepositoryProvider = Provider<LoginRepository>(
  (ref) => MockLoginRepository(),
);

final persetujuanRepositoryProvider = Provider<PersetujuanRepository>(
  (ref) => MockPersetujuanRepository(),
);

final temuanRepositoryProvider = Provider<TemuanRepository>(
  (ref) => MockTemuanRepository(),
);

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => MockAuditRepository(),
);

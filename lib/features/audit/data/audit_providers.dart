import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/repositories.dart';
import '../../../app/sesi.dart';
import '../models/audit.dart';

/// §4.2 `/audit` — penelusuran append-only, sudah dipotong sesuai §6.7.
final auditSemuaProvider = FutureProvider<List<AuditEntry>>(
  (ref) => ref
      .watch(auditRepositoryProvider)
      .semua(peran: ref.watch(sesiProvider).peran),
);

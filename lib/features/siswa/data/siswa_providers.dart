import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/keadaan_uji.dart';
import '../../../app/repositories.dart';
import '../../../app/sesi.dart';
import '../../audit/models/audit.dart';
import '../models/siswa.dart';

/// §4.2 `/siswa/:id`. null berarti rekamannya tidak ada — keadaan kosong,
/// bukan galat; perbedaannya wajib tetap bisa diuji (§14).
final siswaDetailProvider = FutureProvider.family<Siswa?, String>((
  ref,
  id,
) async {
  final paksa = ref.watch(keadaanPaksaProvider);
  switch (paksa) {
    case KeadaanPaksa.muat:
      await muatTahan;
    case KeadaanPaksa.galat:
      throw const KeadaanGalatDipaksa();
    case KeadaanPaksa.kosong:
      return null;
    case KeadaanPaksa.data:
      break;
  }
  return ref.watch(siswaRepositoryProvider).siswaById(id);
});

/// §4.2 `/siswa` = daftar + pencarian (§6.2 "pencarian menempel di daftar").
/// Arsip tersaring di repository, bukan di layar (§11.8), jadi daftar dan hasil
/// cari memakai aturan tampil yang sama persis.
///
/// Satu provider untuk semua kueri, bukan family per kueri: kalau tiap kueri
/// punya provider sendiri, hasil lama tidak mungkin tertinggal waktu kueri
/// berganti, dan §13 ("daftar tidak dikosongkan saat hasil baru dihitung")
/// tidak bisa diuji sama sekali.
final siswaDaftarProvider = FutureProvider<List<Siswa>>((ref) async {
  final kueri = ref.watch(siswaKueriProvider);
  final repo = ref.watch(siswaRepositoryProvider);
  return kueri.trim().isEmpty ? repo.daftar() : repo.cari(kueri);
});

/// §13 — "Pencarian ditemukan ≤ 10 detik | Debounce; hasil muncul tanpa
/// spinner > 300 ms". Angka 300 ms adalah batas yang disebut dokumen, dipakai
/// di sini sebagai jeda ketik supaya satu ketukan tidak mengirim sembilan
/// bacaan.
const jedaCarian = Duration(milliseconds: 300);

/// Kueri yang sudah di-debounce. Layar menulis, provider yang menahan jamnya —
/// kalau timer hidup di widget, navigasi keluar mematikan debounce dan
/// cabang Cari tidak lagi mengingat ketikan terakhirnya.
final siswaKueriProvider = NotifierProvider<SiswaKueri, String>(SiswaKueri.new);

final class SiswaKueri extends Notifier<String> {
  Timer? _jeda;

  @override
  String build() {
    ref.onDispose(() => _jeda?.cancel());
    return '';
  }

  void ketik(String kueri) {
    _jeda?.cancel();
    _jeda = Timer(jedaCarian, () => state = kueri);
  }

  /// Enter mengirim langsung; debounce hanya menahan ketikan yang belum
  /// selesai.
  void kirim(String kueri) {
    _jeda?.cancel();
    state = kueri;
  }

  /// Aksi "Hapus filter" pada empty state §10.
  void kosongkan() {
    _jeda?.cancel();
    state = '';
  }
}

/// §4.3 tab "Perubahan" — audit per siswa, dengan pembatasan §6.7 yang
/// sudah ada di repository.
final siswaPerubahanProvider = FutureProvider.family<List<AuditEntry>, String>(
  (ref, id) => ref
      .watch(auditRepositoryProvider)
      .untukSiswa(siswaId: id, peran: ref.watch(sesiProvider).peran),
);

/// Aksi tulis satu-satunya di layar pilot: mengusulkan event status (§5.9).
/// Lewat provider supaya invalidasi rekaman terjadi di satu tempat, bukan di
/// setiap tempat yang memanggil repository.
final pengajuanStatusAksiProvider =
    AsyncNotifierProvider<PengajuanStatusAksi, StatusEvent?>(
      PengajuanStatusAksi.new,
    );

final class PengajuanStatusAksi extends AsyncNotifier<StatusEvent?> {
  @override
  FutureOr<StatusEvent?> build() => null;

  Future<StatusEvent> ajukan({
    required String siswaId,
    required SiswaStatus dari,
    required SiswaStatus ke,
    required DateTime tanggalEfektif,
    required String alasan,
    String? nomorDokumen,
  }) async {
    state = const AsyncLoading();
    try {
      final event = await ref
          .read(siswaRepositoryProvider)
          .ajukanEventStatus(
            siswaId: siswaId,
            dari: dari,
            ke: ke,
            tanggalEfektif: tanggalEfektif,
            alasan: alasan,
            nomorDokumen: nomorDokumen,
          );
      ref.invalidate(siswaDetailProvider(siswaId));
      state = AsyncData(event);
      return event;
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

/// AC-69: reveal data sensitif menghasilkan tepat satu entri audit.
/// Angka "satu" dijaga repository; provider ini yang membuat layar tidak
/// memanggil repository langsung.
final auditBacaAksiProvider = AsyncNotifierProvider<AuditBacaAksi, void>(
  AuditBacaAksi.new,
);

final class AuditBacaAksi extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> catat({
    required String siswaId,
    required String field,
    required String aktor,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(siswaRepositoryProvider)
          .catatAuditBacaSensitif(siswaId: siswaId, field: field, aktor: aktor),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/app/keadaan_uji.dart';
import 'package:klapper_mobile/app/sesi.dart';
import 'package:klapper_mobile/core/peran.dart';
import 'package:klapper_mobile/features/audit/data/mock_repository.dart';
import 'package:klapper_mobile/features/kelas/data/mock_repository.dart';
import 'package:klapper_mobile/features/klapper/data/mock_repository.dart';
import 'package:klapper_mobile/features/klapper/models/klapper.dart';
import 'package:klapper_mobile/features/persetujuan/data/fixture_pengajuan.dart';
import 'package:klapper_mobile/features/persetujuan/data/mock_repository.dart';
import 'package:klapper_mobile/features/persetujuan/models/pengajuan.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/data/mock_repository.dart';
import 'package:klapper_mobile/features/siswa/data/siswa_providers.dart';
import 'package:klapper_mobile/features/siswa/models/siswa.dart';
import 'package:klapper_mobile/features/temuan/data/fixture_temuan.dart';
import 'package:klapper_mobile/features/temuan/data/mock_repository.dart';
import 'package:klapper_mobile/features/temuan/models/temuan.dart';

import 'support/penyedia_uji.dart';

/// Mengembalikan salinan pengajuan yang keputusannya dilepas lagi. Lewat
/// codec, bukan `copyWith`: meniadakan nilai opsional bukan sesuatu yang
/// bisa dilakukan `??` di copyWith, dan itu memang gaya tangan model ini.
List<Pengajuan> _menungguLagi(List<Pengajuan> sumber) => [
  for (final p in sumber)
    Pengajuan.fromJson({...p.toJson(), 'keputusan': null}),
];

/// Gerbang Fase 2d: guard dokumen ditegakkan lapisan data, bukan tombol.
/// Kalau ada yang memindahkan aturan ini ke widget, uji ini yang menahan.
void main() {
  group('SiswaRepository', () {
    test('NIS lama tetap menemukan siswanya (AC-12/AC-34)', () async {
      final repo = MockSiswaRepository(delay: Duration.zero);
      final hasil = await repo.cari('230144');
      expect(hasil.map((s) => s.id), contains('s-004'));
    });

    test(
      'arsip tidak muncul, anonim muncul dengan pseudonim (§11.8, AC-52)',
      () async {
        final repo = MockSiswaRepository(delay: Duration.zero);
        final semua = await repo.cari('a');

        expect(
          semua.map((s) => s.id),
          isNot(contains(FixtureSiswa.arsipHasilMerge.id)),
          reason: 'rekaman arsip tidak boleh muncul di pencarian',
        );
        expect(
          semua.map((s) => s.nama),
          contains('SISWA-000123'),
          reason: 'anonim tetap tampil — dengan pseudonimnya',
        );
      },
    );

    test(
      'kueri kosong = daftar penuh (§4.2 + §6.2), arsip tetap tersaring',
      () async {
        final repo = MockSiswaRepository(delay: Duration.zero);
        final hasil = await repo.cari('   ');

        expect(hasil, isNotEmpty);
        expect(
          hasil.map((s) => s.id),
          equals((await repo.daftar()).map((s) => s.id)),
        );
        expect(
          hasil.map((s) => s.id),
          isNot(contains(FixtureSiswa.arsipHasilMerge.id)),
          reason: '§11.8 berlaku di jalur daftar, bukan hanya di jalur cari',
        );
      },
    );

    test('alias nama ditemukan (AC-13)', () async {
      final repo = MockSiswaRepository(delay: Duration.zero);
      final hasil = await repo.cari('Nayla Prasetyo');
      expect(hasil.map((s) => s.id), contains(FixtureSiswa.aktif.id));
    });

    test('pengajuan status tidak mengubah status kini (§5.9)', () async {
      final repo = MockSiswaRepository(delay: Duration.zero);
      final event = await repo.ajukanEventStatus(
        siswaId: FixtureSiswa.aktif.id,
        dari: SiswaStatus.aktif,
        ke: SiswaStatus.cuti,
        tanggalEfektif: DateTime(2026, 12, 1),
        alasan: 'Sakit — surat dokter terlampir.',
      );
      expect(event.keadaan, EventKeadaan.pending);
      expect(
        (await repo.siswaById(FixtureSiswa.aktif.id))!.status,
        SiswaStatus.aktif,
        reason:
            'status ditetapkan sistem setelah persetujuan, bukan saat '
            'diajukan',
      );
    });
  });

  group('PersetujuanRepository', () {
    test('pembuat tidak bisa menyetujui dirinya sendiri (AC-03)', () async {
      final repo = MockPersetujuanRepository(delay: Duration.zero);
      final pg = (await repo.antrean()).first;

      await expectLater(
        repo.putuskan(
          pengajuanId: pg.id,
          aktor: pg.pembuat,
          peran: Peran.superAdmin,
          jenis: JenisKeputusan.setuju,
        ),
        throwsA(
          isA<PenyetujuanDitolak>().having(
            (e) => e.penolakan,
            'penolakan',
            PenolakanPenyetuju.pembuatSendiri,
          ),
        ),
      );
      expect(
        await repo.pengajuanById(pg.id),
        same(pg),
        reason: 'keputusan yang ditolak tidak boleh tertulis sebagian',
      );
    });

    test('ADMIN_SEKOLAH bukan penyetuju (§5.9)', () async {
      final repo = MockPersetujuanRepository(delay: Duration.zero);
      final pg = (await repo.antrean()).first;

      await expectLater(
        repo.putuskan(
          pengajuanId: pg.id,
          aktor: 'siapa pun',
          peran: Peran.adminSekolah,
          jenis: JenisKeputusan.setuju,
        ),
        throwsA(isA<PenyetujuanDitolak>()),
      );
    });

    test('menolak wajib dengan catatan (§5.9/§6.6)', () async {
      final repo = MockPersetujuanRepository(delay: Duration.zero);
      final pg = (await repo.antrean()).first;

      await expectLater(
        repo.putuskan(
          pengajuanId: pg.id,
          aktor: 'kepala',
          peran: Peran.superAdmin,
          jenis: JenisKeputusan.tolak,
        ),
        throwsA(isA<PenyetujuanDitolak>()),
      );
    });

    test('kelompok diputus sekali untuk semua anggota (AC-22)', () async {
      final dua = _menungguLagi([
        FixturePengajuan.disetujuiKelompok1,
        FixturePengajuan.disetujuiKelompok2,
      ]);
      final repo = MockPersetujuanRepository(
        delay: Duration.zero,
        pengajuan: dua,
        kelompok: [
          KelompokPersetujuan.dari(
            dua,
            id: 'kg-uji',
            nomorSk: '421.5/113/SMK-2-SGR/2026',
            tanggal: DateTime(2026, 11, 4),
          ),
        ],
      );

      final hasil = await repo.putuskanKelompok(
        kelompokId: 'kg-uji',
        aktor: 'kepala',
        peran: Peran.superAdmin,
        jenis: JenisKeputusan.setuju,
      );

      expect(hasil, hasLength(2));
      expect(
        hasil.every((p) => p.keputusan?.kelompokId == 'kg-uji'),
        isTrue,
        reason: 'satu SK untuk seluruh kelompok (§5.5)',
      );
      expect(await repo.antrean(), isEmpty);
    });

    test('kelompok tidak boleh tertulis sebagian', () async {
      // Satu anggota masih menunggu, satunya sudah selesai: tidak ada yang
      // boleh tertulis, karena SK yang separuh adalah jejak yang tidak bisa
      // dijelaskan ke pengguna maupun ke audit.
      final menunggu = _menungguLagi([FixturePengajuan.disetujuiKelompok1]);
      final selesai = FixturePengajuan.disetujuiKelompok2;
      final repo = MockPersetujuanRepository(
        delay: Duration.zero,
        pengajuan: [...menunggu, selesai],
        kelompok: [
          KelompokPersetujuan(
            id: 'kg-uji',
            nomorSk: '421.5/113/SMK-2-SGR/2026',
            tanggal: DateTime(2026, 11, 4),
            jenis: JenisObjekPersetujuan.status,
            anggotaId: [menunggu.first.id, selesai.id],
          ),
        ],
      );

      await expectLater(
        repo.putuskanKelompok(
          kelompokId: 'kg-uji',
          aktor: 'kepala',
          peran: Peran.superAdmin,
          jenis: JenisKeputusan.setuju,
        ),
        throwsA(
          isA<PenyetujuanDitolak>().having(
            (e) => e.penolakan,
            'penolakan',
            PenolakanPenyetuju.sudahSelesai,
          ),
        ),
      );
      expect(repo.keputusanTercatat, isEmpty);
      expect(
        (await repo.pengajuanById(menunggu.first.id))!.menunggu,
        isTrue,
        reason: 'anggota yang lain tidak ikut tertulis',
      );
    });

    test('antrean hanya yang menunggu, urut pengajuan terlama dulu', () async {
      final repo = MockPersetujuanRepository(delay: Duration.zero);
      final antrean = await repo.antrean();

      expect(antrean.every((p) => p.menunggu), isTrue);
      expect(
        antrean.length,
        greaterThan(1),
        reason:
            'fixture harus punya lebih dari satu yang menunggu, kalau '
            'tidak urutan tidak teruji',
      );
      final waktu = [for (final p in antrean) p.diajukanPada];
      expect(
        waktu,
        [...waktu]..sort(),
        reason: 'yang paling lama menunggu tampil lebih dulu (§6.6)',
      );
    });
  });

  group('TemuanRepository', () {
    test('TINGGI hanya bisa diabaikan SUPER_ADMIN, selalu dengan alasan '
        '(§5.12)', () async {
      final repo = MockTemuanRepository(delay: Duration.zero);

      await expectLater(
        repo.abaikan(
          temuanId: FixtureTemuan.tinggiTerbuka.id,
          aktor: 'operator',
          peran: Peran.operatorTu,
          alasan: 'Sudah dipastikan benar menurut KK.',
        ),
        throwsA(isA<PengabaianDitolak>()),
      );
      await expectLater(
        repo.abaikan(
          temuanId: FixtureTemuan.tinggiTerbuka.id,
          aktor: 'operator',
          peran: Peran.superAdmin,
          alasan: '   ',
        ),
        throwsA(isA<PengabaianDitolak>()),
      );

      final hasil = await repo.abaikan(
        temuanId: FixtureTemuan.tinggiTerbuka.id,
        aktor: 'pengawas',
        peran: Peran.superAdmin,
        alasan: 'Sudah dipastikan benar menurut KK.',
      );
      expect(hasil.status, StatusTemuan.diabaikan);
      expect(
        hasil.memblokirAktivasi,
        isFalse,
        reason: 'yang sudah diabaikan tidak lagi menahan aktivasi',
      );
    });

    test('daftar per siswa dan pemblokir konsisten dengan §5.12', () async {
      final repo = MockTemuanRepository(delay: Duration.zero);
      final memblokir = await repo.pemblokir(
        FixtureTemuan.tinggiTerbuka.siswaId,
      );

      expect(memblokir, isNotEmpty);
      expect(memblokir.every((t) => t.memblokirAktivasi), isTrue);
    });
  });

  group('AuditRepository', () {
    test(
      'ADMIN_SEKOLAH tidak melihat entri milik SUPER_ADMIN (§6.7)',
      () async {
        final repo = MockAuditRepository(delay: Duration.zero);
        final penuh = await repo.semua(peran: Peran.superAdmin);
        final terbatas = await repo.semua(peran: Peran.adminSekolah);

        expect(terbatas.length, lessThan(penuh.length));
        expect(terbatas.any((e) => e.peranAktor == Peran.superAdmin), isFalse);
      },
    );

    test('riwayat per siswa hanya berisi entitas siswa (§4.3)', () async {
      final repo = MockAuditRepository(delay: Duration.zero);
      final hasil = await repo.untukSiswa(
        siswaId: 's-001',
        peran: Peran.superAdmin,
      );

      expect(hasil, isNotEmpty);
      expect(hasil.every((e) => e.entitas == 'siswa'), isTrue);
      expect(hasil.every((e) => e.entitasId == 's-001'), isTrue);
    });
  });

  group('Kelas & KlapperRepository', () {
    test('hanya satu tahun ajaran yang aktif (§5.12)', () async {
      final repo = MockKelasRepository(delay: Duration.zero);
      expect((await repo.tahunAjaranAktif()).label, '2026/2027');
    });

    test('riwayat kelas terbaru lebih dulu dan punya hasil yang sah', () async {
      final repo = MockKelasRepository(delay: Duration.zero);
      final riwayat = await repo.riwayatKelas(FixtureSiswa.aktif.id);

      expect(riwayat, isNotEmpty);
      for (var i = 1; i < riwayat.length; i++) {
        expect(
          riwayat[i - 1].mulai.isAfter(riwayat[i].mulai) ||
              riwayat[i - 1].mulai == riwayat[i].mulai,
          isTrue,
        );
      }
    });

    test('versi lama klapper tidak pernah hilang dari daftar (§5.4)', () async {
      final repo = MockKlapperRepository(delay: Duration.zero);
      final versi = await repo.versiAngkatan('2024');

      expect(versi.length, greaterThanOrEqualTo(3));
      expect(
        versi.first.nomorVersi,
        greaterThanOrEqualTo(versi.last.nomorVersi),
      );
      expect(
        versi
            .where((v) => v.jalur == JalurVersiKlapper.koreksi)
            .every((v) => v.menunjukVersiId != null),
        isTrue,
        reason: 'koreksi wajib menunjuk versi yang digantinya (AC-73/74)',
      );
    });
  });

  group('Provider', () {
    test(
      'siswaDetailProvider menghasilkan AsyncData untuk rekaman nyata',
      () async {
        final container = wadahUji();
        addTearDown(container.dispose);

        final rekaman = await _baca(container, FixtureSiswa.aktif.id);
        expect(rekaman, isA<AsyncData<Siswa?>>());
        expect(rekaman.value!.id, FixtureSiswa.aktif.id);
      },
    );

    test('empat keadaan ux.md §14 bisa dipaksa tanpa backend', () async {
      // Satu wadah per keadaan: provider yang sama keepAlive, dan membaca
      // empat keadaan dari satu element menguji reaksi watch, bukan keempat
      // keadaan itu sendiri.
      Future<AsyncValue<Siswa?>> bacaDengan(KeadaanPaksa paksa) async {
        final container = wadahUji();
        addTearDown(container.dispose);
        container.read(keadaanPaksaProvider.notifier).pilih(paksa);
        return _baca(container, 's-001');
      }

      expect(
        (await bacaDengan(KeadaanPaksa.galat)).error,
        isA<KeadaanGalatDipaksa>(),
      );

      final kosong = await bacaDengan(KeadaanPaksa.kosong);
      expect(kosong, isA<AsyncData<Siswa?>>());
      expect(
        kosong.value,
        isNull,
        reason: 'rekaman yang tidak ada = keadaan kosong, bukan galat',
      );

      expect((await bacaDengan(KeadaanPaksa.data)).value!.id, 's-001');

      // `muat` tidak diuji di sini: ia sengaja ditahan tanpa pernah selesai,
      // dan itu hanya aman di dalam widget (lihat uji 'Loading' pada
      // detail_siswa_test).
    });

    test(
      'aksi status membatalkan cache rekaman setelah tertulis (§5.9)',
      () async {
        final container = wadahUji();
        addTearDown(container.dispose);
        final repo = MockSiswaRepository(delay: Duration.zero);
        final wadahAksi = wadahUji(siswa: repo);
        addTearDown(wadahAksi.dispose);

        final sebelum = await wadahAksi.read(
          siswaDetailProvider(FixtureSiswa.aktif.id).future,
        );
        final mula = sebelum!.statusRiwayat.length;

        await wadahAksi
            .read(pengajuanStatusAksiProvider.notifier)
            .ajukan(
              siswaId: FixtureSiswa.aktif.id,
              dari: SiswaStatus.aktif,
              ke: SiswaStatus.cuti,
              tanggalEfektif: DateTime(2026, 12, 1),
              alasan: 'Sakit — surat dokter terlampir.',
            );

        final sesudah = await wadahAksi.read(
          siswaDetailProvider(FixtureSiswa.aktif.id).future,
        );
        expect(
          sesudah!.statusRiwayat.length,
          mula + 1,
          reason: 'provider membaca ulang setelah event diusulkan',
        );
        expect(
          sesudah.status,
          SiswaStatus.aktif,
          reason: 'yang diusulkan belum efektif (§5.9)',
        );
      },
    );

    test(
      'sesi menentukan peran yang dibaca provider turunan (§11.1)',
      () async {
        final container = wadahUji();
        addTearDown(container.dispose);

        expect(container.read(sesiProvider).peran, Peran.operatorTu);
        container.read(sesiProvider.notifier).gantiPeran(Peran.superAdmin);
        expect(container.read(sesiProvider).peran, Peran.superAdmin);
      },
    );
  });
}

/// Membaca provider keluarga dengan pendengar aktif. Tanpa pendengar,
/// element dibuang di tengah muat dan yang muncul adalah StateError Riverpod,
/// bukan keadaan yang sedang diuji.
Future<AsyncValue<Siswa?>> _baca(ProviderContainer container, String id) async {
  final sub = container.listen(siswaDetailProvider(id), (_, _) {});
  addTearDown(sub.close);
  var nilai = sub.read();
  while (nilai.isLoading) {
    await Future<void>.delayed(Duration.zero);
    nilai = sub.read();
  }
  return nilai;
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:klapper_mobile/core/serialisasi.dart';
import 'package:klapper_mobile/features/audit/data/fixture_audit.dart';
import 'package:klapper_mobile/features/audit/models/audit.dart';
import 'package:klapper_mobile/features/kelas/data/fixture_kelas.dart';
import 'package:klapper_mobile/features/kelas/models/kelas.dart';
import 'package:klapper_mobile/features/klapper/data/fixture_klapper.dart';
import 'package:klapper_mobile/features/klapper/models/klapper.dart';
import 'package:klapper_mobile/features/persetujuan/data/fixture_pengajuan.dart';
import 'package:klapper_mobile/features/persetujuan/models/pengajuan.dart';
import 'package:klapper_mobile/features/siswa/data/fixture_siswa.dart';
import 'package:klapper_mobile/features/siswa/models/siswa.dart';
import 'package:klapper_mobile/features/temuan/data/fixture_temuan.dart';
import 'package:klapper_mobile/features/temuan/models/temuan.dart';

/// Penegak kedua dari keputusan "tanpa codegen": setiap baris fixture harus
/// kembali identik setelah satu kali jalan lewat JSON.
///
/// Yang diuji bukan `toJson` dan `fromJson` secara terpisah, melainkan
/// perjalanannya: nama kunci yang salah ketik, enum yang ditulis sebagai
/// label Indonesia, angka yang terselip sebagai string, dan `DateTime` yang
/// dikirim apa adanya (tidak bisa di-`jsonEncode`) semuanya jatuh di sini.
void main() {
  group('roundtrip JSON', () {
    tuntun<Siswa>(
      nama: 'Siswa',
      contoh: FixtureSiswa.semua,
      encode: (x) => x.toJson(),
      decode: Siswa.fromJson,
    );

    tuntun<DefinisiAtribut>(
      nama: 'DefinisiAtribut',
      contoh: FixtureAtribut.definisi,
      encode: (x) => x.toJson(),
      decode: DefinisiAtribut.fromJson,
    );

    tuntun<TahunAjaran>(
      nama: 'TahunAjaran',
      contoh: FixtureKelas.tahunAjaran,
      encode: (x) => x.toJson(),
      decode: TahunAjaran.fromJson,
    );

    tuntun<Rombel>(
      nama: 'Rombel',
      contoh: FixtureKelas.rombel,
      encode: (x) => x.toJson(),
      decode: Rombel.fromJson,
    );

    tuntun<Penempatan>(
      nama: 'Penempatan',
      contoh: FixtureKelas.penempatan,
      encode: (x) => x.toJson(),
      decode: Penempatan.fromJson,
    );

    tuntun<KlapperBaris>(
      nama: 'KlapperBaris',
      contoh: [for (final v in FixtureKlapper.semua) ...v.baris],
      encode: (x) => x.toJson(),
      decode: KlapperBaris.fromJson,
    );

    tuntun<VersiKlapper>(
      nama: 'VersiKlapper',
      contoh: FixtureKlapper.semua,
      encode: (x) => x.toJson(),
      decode: VersiKlapper.fromJson,
    );

    tuntun<Pengajuan>(
      nama: 'Pengajuan',
      contoh: FixturePengajuan.semua,
      encode: (x) => x.toJson(),
      decode: Pengajuan.fromJson,
    );

    tuntun<KeputusanPersetujuan>(
      nama: 'KeputusanPersetujuan',
      contoh: [
        for (final p in FixturePengajuan.semua)
          if (p.keputusan != null) p.keputusan!,
      ],
      encode: (x) => x.toJson(),
      decode: KeputusanPersetujuan.fromJson,
    );

    tuntun<KelompokPersetujuan>(
      nama: 'KelompokPersetujuan',
      contoh: FixturePengajuan.semuaKelompok,
      encode: (x) => x.toJson(),
      decode: KelompokPersetujuan.fromJson,
    );

    tuntun<Temuan>(
      nama: 'Temuan',
      contoh: FixtureTemuan.semua,
      encode: (x) => x.toJson(),
      decode: Temuan.fromJson,
    );

    tuntun<PerubahanAudit>(
      nama: 'PerubahanAudit',
      contoh: [for (final e in FixtureAudit.semua) ...e.perubahan],
      encode: (x) => x.toJson(),
      decode: PerubahanAudit.fromJson,
    );

    tuntun<AuditEntry>(
      nama: 'AuditEntry',
      contoh: FixtureAudit.semua,
      encode: (x) => x.toJson(),
      decode: AuditEntry.fromJson,
    );

    test('nomor klapper bertahan sebagai teks, termasuk sisipan', () {
      final v = FixtureKlapper.v2024_2;
      final kembali = VersiKlapper.fromJson(
        jsonDecode(jsonEncode(v.toJson())) as PetaJson,
      );
      expect(kembali.baris.map((b) => b.nomor), v.baris.map((b) => b.nomor));
      expect(kembali.baris.map((b) => b.nomor), contains('15a'));
    });

    test('NISN berawalan nol bertahan', () {
      final s = FixtureSiswa.aktif;
      expect(s.nisn, startsWith('0'));
      final kembali = Siswa.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as PetaJson,
      );
      expect(kembali.nisn, s.nisn);
      expect(kembali.nik, s.nik);
    });

    test('tanggal kalender tidak bergeser, cap waktu kembali UTC', () {
      final s = FixtureSiswa.aktif;
      final kembali = Siswa.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as PetaJson,
      );
      // Tanggal kalender: yang dipertahankan adalah komponennya, karena
      // itulah `dd MMMM yyyy` yang tampil di layar (§15).
      expect(kembali.tanggalLahir.day, s.tanggalLahir.day);
      expect(kembali.tanggalLahir.month, s.tanggalLahir.month);
      expect(kembali.tanggalLahir.year, s.tanggalLahir.year);
      expect(kembali.statusEfektifSejak, s.statusEfektifSejak);

      // Cap waktu: yang dipertahankan adalah instannya, dan ia datang kembali
      // sebagai UTC — bukan zona lokal tempat test ini berjalan.
      final audit = AuditEntry.fromJson(
        jsonDecode(jsonEncode(FixtureAudit.revealNik.toJson())) as PetaJson,
      );
      expect(audit.waktu.isUtc, isTrue);
      expect(audit.waktu, FixtureAudit.revealNik.waktu);
    });

    test('decode(encode) pada baris tanpa nilai opsional', () {
      // Baris minimal: semua kolom opsional null. Kalau `fromJson` membaca
      // satu kunci wajib dari tempat yang salah, ledaknya terjadi di sini.
      final tipis = Siswa(
        id: 's-900',
        nama: 'Uji Tipis',
        nis: '261199',
        nisn: '0099999999',
        tempatLahir: 'Singosari',
        tanggalLahir: DateTime(2011, 1, 3), // Senin
        jenisKelamin: 'Perempuan',
        status: SiswaStatus.calon,
        statusEfektifSejak: DateTime(2026, 7, 13), // Senin
      );
      final kembali = Siswa.fromJson(
        jsonDecode(jsonEncode(tipis.toJson())) as PetaJson,
      );
      expect(kembali, tipis);
      expect(kembali.alamat, isEmpty);
      expect(kembali.statusRiwayat, isEmpty);
      expect(kembali.nisLama, isEmpty);
    });

    test('data rusak gagal keras, tidak berubah menjadi kosong', () {
      final json = FixtureSiswa.aktif.toJson();
      json['tanggalLahir'] = '2027-02-30';
      expect(
        () => Siswa.fromJson(json),
        throwsA(isA<FormatException>()),
        reason:
            'tanggal yang tidak ada di kalender tidak boleh jadi nilai null',
      );

      final salahEnum = FixtureSiswa.aktif.toJson()..['status'] = 'aktifkan';
      expect(() => Siswa.fromJson(salahEnum), throwsA(isA<FormatException>()));

      final hilangKunci = FixtureKlapper.v2024_1.toJson()
        ..remove('hashKontenSha256');
      expect(
        () => VersiKlapper.fromJson(hilangKunci),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

/// Satu kali jalan pulang-pergi lewat teks JSON, untuk setiap baris [contoh].
void tuntun<T>({
  required String nama,
  required List<T> contoh,
  required PetaJson Function(T) encode,
  required T Function(PetaJson) decode,
}) {
  test(nama, () {
    expect(contoh, isNotEmpty, reason: '$nama tidak punya baris untuk diuji');
    for (final (i, baris) in contoh.indexed) {
      final teks = jsonEncode(encode(baris));
      final kembali = decode(jsonDecode(teks) as PetaJson);
      expect(
        kembali,
        equals(baris),
        reason:
            '$nama[$i] berubah setelah satu kali JSON — cek nama kunci, '
            'cara menulis enum, atau tipe yang tidak bisa di-encode',
      );
    }
  });
}

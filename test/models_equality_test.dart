import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:klapper_mobile/core/peran.dart';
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

/// Penegak keputusan "model ditulis tangan, tanpa codegen" (CONTRIBUTING.md).
///
///freezed menjamin `==`/`hashCode`/`copyWith` dengan generator. Tanpa itu,
/// field yang lupa dimasukkan ke `operator ==` tidak menghasilkan error apa
/// pun — ia hanya membuat dua baris yang berbeda dianggap sama, dan bug itu
/// baru terlihat di layar yang salah. Test ini menutup celah itu dengan
/// tiga tuntutan per model:
///
/// 1. setiap kunci JSON punya varian — tidak ada field yang tidak diuji;
/// 2. varian hanya boleh berbeda pada satu kunci — kalau `copyWith` ikut
///    mengubah field lain, test menangkapnya;
/// 3. varian tidak boleh setara dengan dasar, dan `hashCode`-nya harus
///    berbeda — field yang hilang dari `==` atau dari `hashCode` gagal di
///    sini.
void main() {
  group('kesetaraan model', () {
    group('TahunAjaran', () {
      permodel(
        dasar: FixtureKelas.ta2627,
        json: FixtureKelas.ta2627.toJson(),
        varian: {
          'mulai': () => FixtureKelas.ta2627.copyWith(mulai: 2020),
          'selesai': () => FixtureKelas.ta2627.copyWith(selesai: 2030),
          'ditutup': () => FixtureKelas.ta2627.copyWith(ditutup: true),
        },
      );
    });

    group('Rombel', () {
      final dasar = FixtureKelas.rombel.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'r-lain'),
          'nama': () => dasar.copyWith(nama: 'X TKR 9'),
          'jurusan': () => dasar.copyWith(jurusan: 'TKRO'),
          'tahunAjaran': () => dasar.copyWith(tahunAjaran: FixtureKelas.ta2627),
        },
      );
    });

    group('Penempatan', () {
      final dasar = FixtureKelas.penempatan.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'pn-900'),
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'rombelId': () => dasar.copyWith(rombelId: 'r-2627-x-tkr3'),
          'mulai': () => dasar.copyWith(mulai: DateTime(2026, 7, 13)),
          'hasil': () => dasar.copyWith(hasil: HasilKenaikan.tinggal),
          'selesai': () => dasar.copyWith(selesai: DateTime(2027, 6, 30)),
        },
      );
    });

    group('KlapperBaris', () {
      final dasar = FixtureKlapper.v2024_2.baris.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'nomor': () => dasar.copyWith(nomor: '15b'),
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'nis': () => dasar.copyWith(nis: '241199'),
          'nisn': () => dasar.copyWith(nisn: '0070000001'),
          'nama': () => dasar.copyWith(nama: 'Bagas Alfarizi Santoso'),
          'jurusanMasuk': () => dasar.copyWith(jurusanMasuk: 'TKRO'),
          'status': () => dasar.copyWith(status: SiswaStatus.cuti),
        },
      );
    });

    group('VersiKlapper', () {
      final dasar = FixtureKlapper.v2024_2;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'kl-x'),
          'angkatan': () => dasar.copyWith(angkatan: '2025'),
          'mode': () => dasar.copyWith(mode: ModeKlapper.abjad),
          'nomorVersi': () => dasar.copyWith(nomorVersi: 9),
          'keadaan': () => dasar.copyWith(keadaan: KeadaanVersiKlapper.draf),
          'jalur': () => dasar.copyWith(jalur: JalurVersiKlapper.baru),
          'hashKontenSha256': () => dasar.copyWith(hashKontenSha256: 'a' * 64),
          'baris': () => dasar.copyWith(baris: [dasar.baris.first]),
          'huruf': () => dasar.copyWith(huruf: 'B'),
          'nomorNaskah': () => dasar.copyWith(nomorNaskah: '421.5/000/x'),
          'hashBerkasSha256': () => dasar.copyWith(hashBerkasSha256: 'b' * 64),
          'menunjukVersiId': () =>
              dasar.copyWith(menunjukVersiId: 'kl-2024-v9'),
          'diajukanOleh': () => dasar.copyWith(diajukanOleh: 'lain@smds'),
          'diajukanPada': () =>
              dasar.copyWith(diajukanPada: DateTime.utc(2026)),
          'disahkanOleh': () => dasar.copyWith(disahkanOleh: 'lain2@smds'),
          'disahkanPada': () =>
              dasar.copyWith(disahkanPada: DateTime.utc(2026)),
        },
      );
    });

    group('KeputusanPersetujuan', () {
      final dasar = FixturePengajuan.disetujuiKelompok1.keputusan!;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'jenis': () => dasar.copyWith(jenis: JenisKeputusan.tolak),
          'aktor': () => dasar.copyWith(aktor: 'super.admin@smds'),
          'waktu': () => dasar.copyWith(waktu: DateTime.utc(2027, 1, 1)),
          'catatan': () => dasar.copyWith(catatan: 'satu catatan'),
          'kelompokId': () => dasar.copyWith(kelompokId: 'kg-002'),
        },
      );
    });

    group('PengajuanStatus', () {
      final dasar = FixturePengajuan.disetujuiKelompok1;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        turunan: {'jenis'},
        varian: {
          'id': () => dasar.copyWith(id: 'pg-900'),
          'pembuat': () => dasar.copyWith(pembuat: 'admin.sekolah@smds'),
          'diajukanPada': () =>
              dasar.copyWith(diajukanPada: DateTime.utc(2027)),
          'keputusan': () =>
              dasar.copyWith(keputusan: dasar.keputusan!.copyWith(aktor: 'x')),
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'dari': () => dasar.copyWith(dari: SiswaStatus.aktif),
          'ke': () => dasar.copyWith(ke: SiswaStatus.pindahKeluar),
          'tanggalEfektif': () =>
              dasar.copyWith(tanggalEfektif: DateTime(2027)),
          'alasan': () => dasar.copyWith(alasan: 'alasan lain'),
          'nomorDokumen': () => dasar.copyWith(nomorDokumen: '421.5/999/x'),
        },
      );
    });

    group('PengajuanKlapper', () {
      final dasar = FixturePengajuan.klapperDikoreksi;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        turunan: {'jenis', 'keputusan'},
        varian: {
          'id': () => dasar.copyWith(id: 'pg-901'),
          'pembuat': () => dasar.copyWith(pembuat: 'admin.sekolah@smds'),
          'diajukanPada': () =>
              dasar.copyWith(diajukanPada: DateTime.utc(2027)),
          'versiId': () => dasar.copyWith(versiId: 'kl-2024-v9'),
          'angkatan': () => dasar.copyWith(angkatan: '2025'),
          'jalur': () => dasar.copyWith(jalur: JalurVersiKlapper.suplemen),
        },
      );
    });

    group('PengajuanKenaikan', () {
      final dasar = FixturePengajuan.kenaikan;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        turunan: {'jenis', 'keputusan'},
        varian: {
          'id': () => dasar.copyWith(id: 'pg-902'),
          'pembuat': () => dasar.copyWith(pembuat: 'admin.sekolah@smds'),
          'diajukanPada': () =>
              dasar.copyWith(diajukanPada: DateTime.utc(2027)),
          'dariTahunAjaran': () =>
              dasar.copyWith(dariTahunAjaran: FixtureKelas.ta2425),
          'keTahunAjaran': () =>
              dasar.copyWith(keTahunAjaran: FixtureKelas.ta2526),
          'anggota': () => dasar.copyWith(anggota: [dasar.anggota.first]),
        },
      );
    });

    group('KenaikanAnggota', () {
      final dasar = FixturePengajuan.kenaikan.anggota.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'dariRombelId': () => dasar.copyWith(dariRombelId: 'r-2526-xi-tkr3'),
          'keRombelId': () => dasar.copyWith(keRombelId: 'r-2627-x-tkr3'),
          'hasil': () => dasar.copyWith(hasil: HasilKenaikan.tinggal),
        },
      );
    });

    group('KelompokPersetujuan', () {
      final dasar = FixturePengajuan.kelompok;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'kg-900'),
          'nomorSk': () => dasar.copyWith(nomorSk: '421.5/999/x'),
          'tanggal': () => dasar.copyWith(tanggal: DateTime(2027, 1, 4)),
          'jenis': () => dasar.copyWith(jenis: JenisObjekPersetujuan.klapper),
          'anggotaId': () => dasar.copyWith(anggotaId: ['pg-099']),
        },
      );
    });

    group('Temuan', () {
      final dasar = FixtureTemuan.tinggiTerbuka;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'tm-900'),
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'field': () => dasar.copyWith(field: 'nis'),
          'prioritas': () => dasar.copyWith(prioritas: PrioritasTemuan.sedang),
          'status': () => dasar.copyWith(status: StatusTemuan.diperbaiki),
          'sumber': () => dasar.copyWith(sumber: 'validasi aktivasi'),
          'nilaiSekarang': () => dasar.copyWith(nilaiSekarang: 'x'),
          'nilaiUsulan': () => dasar.copyWith(nilaiUsulan: 'y'),
          'ditemukanPada': () =>
              dasar.copyWith(ditemukanPada: DateTime.utc(2027)),
          'alasanAbaikan': () => dasar.copyWith(alasanAbaikan: 'karena alasan'),
          'diabaikanOleh': () =>
              dasar.copyWith(diabaikanOleh: 'super.admin@smds'),
        },
      );
    });

    group('PerubahanAudit', () {
      final dasar = FixtureAudit.gantiAlamat.perubahan.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'field': () => dasar.copyWith(field: 'wilayah'),
          'sensitif': () => dasar.copyWith(sensitif: true),
          'sebelum': () => dasar.copyWith(sebelum: 'nol'),
          'sesudah': () => dasar.copyWith(sesudah: 'nol juga'),
          'versiEnkripsi': () => dasar.copyWith(versiEnkripsi: 4),
        },
      );
    });

    group('AuditEntry', () {
      final dasar = FixtureAudit.gantiAlamat;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'ad-900'),
          'waktu': () => dasar.copyWith(waktu: DateTime.utc(2027)),
          'aktor': () => dasar.copyWith(aktor: 'super.admin@smds'),
          'peranAktor': () => dasar.copyWith(peranAktor: Peran.adminSekolah),
          'entitas': () => dasar.copyWith(entitas: 'klapper_versi'),
          'entitasId': () => dasar.copyWith(entitasId: 'kl-2024-v2'),
          'aksi': () => dasar.copyWith(aksi: AksiAudit.unduh),
          'perubahan': () => dasar.copyWith(perubahan: const []),
          'alasan': () => dasar.copyWith(alasan: 'karena alasan'),
          'nomorDokumen': () => dasar.copyWith(nomorDokumen: '421.5/999/x'),
        },
      );
    });

    group('Wali', () {
      final dasar = FixtureSiswa.aktif.wali.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'nama': () => dasar.copyWith(nama: 'Bambang Priyanto'),
          'hubungan': () => dasar.copyWith(hubungan: 'Wali'),
          'nik': () => dasar.copyWith(nik: '3507120503780099'),
          'berbagiDengan': () => dasar.copyWith(berbagiDengan: 7),
        },
      );
    });

    group('StatusEvent', () {
      final dasar = FixtureSiswa.aktif.statusRiwayat.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'nomor': () => dasar.copyWith(nomor: 9999),
          'status': () => dasar.copyWith(status: SiswaStatus.cuti),
          'tanggalEfektif': () =>
              dasar.copyWith(tanggalEfektif: DateTime(2027)),
          'aktor': () => dasar.copyWith(aktor: 'admin.sekolah@smds'),
          'alasan': () => dasar.copyWith(alasan: 'alasan lain'),
          'nomorDokumen': () => dasar.copyWith(nomorDokumen: '421.5/999/x'),
          'keadaan': () => dasar.copyWith(keadaan: EventKeadaan.pending),
          'digantikanOleh': () => dasar.copyWith(digantikanOleh: 1),
        },
      );
    });

    group('Alamat', () {
      final dasar = FixtureSiswa.aktif.alamat.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'al-900'),
          'siswaId': () => dasar.copyWith(siswaId: 's-002'),
          'mulai': () => dasar.copyWith(mulai: DateTime(2027, 1, 4)),
          'detailJalan': () => dasar.copyWith(detailJalan: 'Jl. Lain No. 1'),
          'wilayah': () => dasar.copyWith(wilayah: 'Kecamatan Lawang'),
          'selesai': () => dasar.copyWith(selesai: DateTime(2030, 6, 30)),
        },
      );
    });

    group('DefinisiAtribut', () {
      final dasar = FixtureAtribut.definisi.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 'at-900'),
          'label': () => dasar.copyWith(label: 'Keterangan'),
          'sensitif': () => dasar.copyWith(sensitif: true),
          'versiAktif': () => dasar.copyWith(versiAktif: 9),
        },
      );
    });

    group('NilaiAtribut', () {
      final dasar = FixtureSiswa.aktif.atribut.first;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'definisiId': () => dasar.copyWith(definisiId: 'at-002'),
          'versi': () => dasar.copyWith(versi: 9),
          'nilai': () => dasar.copyWith(nilai: 'Indonesia'),
        },
      );
    });

    group('Siswa', () {
      final dasar = FixtureSiswa.aktif;
      permodel(
        dasar: dasar,
        json: dasar.toJson(),
        varian: {
          'id': () => dasar.copyWith(id: 's-900'),
          'nama': () => dasar.copyWith(nama: 'Nayla Nurhaliza P'),
          'alias': () => dasar.copyWith(alias: 'Nayla'),
          'nis': () => dasar.copyWith(nis: '241199'),
          'nisn': () => dasar.copyWith(nisn: '0070000001'),
          'nik': () => dasar.copyWith(nik: '3507124503100099'),
          'tempatLahir': () => dasar.copyWith(tempatLahir: 'Lawang'),
          'tanggalLahir': () =>
              dasar.copyWith(tanggalLahir: DateTime(2011, 1, 3)),
          'jenisKelamin': () => dasar.copyWith(jenisKelamin: 'Laki-laki'),
          'status': () => dasar.copyWith(status: SiswaStatus.cuti),
          'statusEfektifSejak': () =>
              dasar.copyWith(statusEfektifSejak: DateTime(2026)),
          'rombelKini': () => dasar.copyWith(rombelKini: 'XII TKR 2'),
          'tahunAjaranKini': () => dasar.copyWith(tahunAjaranKini: '2027/2028'),
          'nomorKlapper': () => dasar.copyWith(nomorKlapper: '15b'),
          'angkatan': () => dasar.copyWith(angkatan: '2025'),
          'terverifikasi': () => dasar.copyWith(terverifikasi: false),
          'keadaan': () => dasar.copyWith(keadaan: KeadaanRekaman.anonim),
          'survivorId': () => dasar.copyWith(survivorId: 's-002'),
          'hashNis': () => dasar.copyWith(hashNis: 'c' * 64),
          'nisLama': () => dasar.copyWith(nisLama: const ['999999']),
          'wali': () => dasar.copyWith(wali: [dasar.wali.first]),
          'alamat': () => dasar.copyWith(alamat: [dasar.alamat.first]),
          'atribut': () => dasar.copyWith(atribut: [dasar.atribut.first]),
          'statusRiwayat': () =>
              dasar.copyWith(statusRiwayat: [dasar.statusRiwayat.first]),
        },
      );
    });
  });
}

/// Tuntutan 1–3 di header file. [turunan] adalah kunci yang ditulis
/// `toJson` tetapi tidak bisa diubah lewat `copyWith` — bentuk diskriminator
/// union (`jenis`) dan field yang hanya terisi lewat keputusan (`keputusan`)
/// pada pengajuan yang masih menunggu. Keduanya sengaja tidak punya varian;
/// test roundtrip tetap membacanya.
void permodel({
  required Object dasar,
  required PetaJson json,
  required Map<String, Object Function()> varian,
  Set<String> turunan = const {},
}) {
  test('cakupan kunci', () {
    expect(
      varian.keys.toSet(),
      json.keys.toSet().difference(turunan),
      reason:
          'setiap kunci JSON harus punya varian equality, dan tidak boleh '
          'ada varian untuk kunci yang tidak ditulis',
    );
  });

  for (final nama in varian.keys) {
    final ubahan = varian[nama]!();
    test(nama, () {
      expect(
        ubahan,
        isNot(equals(dasar)),
        reason:
            'perbedaan pada $nama saja sudah cukup untuk membuat dua '
            'instance tidak setara — field ini hilang dari operator ==',
      );
      expect(
        ubahan.hashCode,
        isNot(equals(dasar.hashCode)),
        reason:
            'field $nama tidak masuk hashCode — dua objek berbeda bisa '
            'saling menimpa di Map/Set',
      );
      final beda = _bedaDari(json, ubahan);
      expect(
        beda,
        equals([nama]),
        reason: 'varian $nama mengubah lebih dari satu field: $beda',
      );
    });
  }
}

/// Kunci yang nilainya berbeda antara [json] dasar dan hasil [ubahan].
List<String> _bedaDari(PetaJson json, Object ubahan) {
  final lain = switch (ubahan) {
    final TahunAjaran t => t.toJson(),
    final Rombel t => t.toJson(),
    final Penempatan t => t.toJson(),
    final KlapperBaris t => t.toJson(),
    final VersiKlapper t => t.toJson(),
    final KeputusanPersetujuan t => t.toJson(),
    final PengajuanStatus t => t.toJson(),
    final PengajuanKlapper t => t.toJson(),
    final PengajuanKenaikan t => t.toJson(),
    final KenaikanAnggota t => t.toJson(),
    final KelompokPersetujuan t => t.toJson(),
    final Temuan t => t.toJson(),
    final PerubahanAudit t => t.toJson(),
    final AuditEntry t => t.toJson(),
    final Wali t => t.toJson(),
    final StatusEvent t => t.toJson(),
    final Alamat t => t.toJson(),
    final DefinisiAtribut t => t.toJson(),
    final NilaiAtribut t => t.toJson(),
    final Siswa t => t.toJson(),
    _ => throw StateError('model tanpa toJson di test equality: $ubahan'),
  };
  final kunci = {...json.keys, ...lain.keys};
  return [
    for (final k in kunci)
      if (jsonEncode(json[k]) != jsonEncode(lain[k])) k,
  ]..sort();
}

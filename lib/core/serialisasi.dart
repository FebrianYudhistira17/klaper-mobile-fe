/// Kodek JSON untuk model domain (Fase 2).
///
/// Dokumen membedakan dua jenis `DateTime`, dan kodek ini membedakan keduanya:
///
/// - **Tanggal kalender** (`tanggalLahir`, `tanggalEfektif`, tanggal SK) tidak
///   punya zona. Ia dikodekan `yyyy-MM-dd` dari komponennya sendiri dan dibaca
///   kembali sebagai tengah malam pada zona yang sama. Mengodekannya sebagai
///   stempel UTC penuh akan menggeser tanggal lahir satu hari di zona WIB —
///   pelanggaran ux.md §15 yang justru tidak terlihat di mesin berzona UTC.
/// - **Cap waktu** ("kapan ini terjadi") memang instan: disimpan UTC
///   (ux.md §15 "simpan UTC, tampil WIB") dan dibaca kembali sebagai UTC.
///
/// Kesetaraan `DateTime` di Dart membandingkan instan, bukan komponen, jadi
/// `decode(encode(x)) == x` tetap berlaku untuk keduanya — tetapi hanya
/// tanggal kalender yang menjaga `.day`-nya.
library;

typedef PetaJson = Map<String, Object?>;

String kodeTanggal(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String kodeWaktu(DateTime d) => d.toUtc().toIso8601String();

DateTime tanggalDariKode(String kode) {
  final bagian = kode.split('-');
  if (bagian.length != 3) {
    throw FormatException('tanggal kalender harus yyyy-MM-dd', kode);
  }
  final tahun = int.parse(bagian[0]);
  final bulan = int.parse(bagian[1]);
  final hari = int.parse(bagian[2]);
  final hasil = DateTime(tahun, bulan, hari);
  if (hasil.day != hari || hasil.month != bulan || hasil.year != tahun) {
    throw FormatException('tanggal tidak ada di kalender', kode);
  }
  return hasil;
}

DateTime waktuDariKode(String kode) => DateTime.parse(kode).toUtc();

/// Pembaca yang gagal keras. `fromJson` tidak boleh menutupi data rusak
/// dengan nilai default — fixture yang salah kunci harus meledak di test,
/// bukan tampil kosong di layar.
String teksWajib(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai is! String) {
    throw FormatException('"$kunci" wajib teks, dapat $nilai');
  }
  return nilai;
}

String? teksOpsional(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai == null) return null;
  if (nilai is! String) {
    throw FormatException('"$kunci" harus teks, dapat $nilai');
  }
  return nilai;
}

int angkaWajib(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai is! int) {
    throw FormatException('"$kunci" wajib angka, dapat $nilai');
  }
  return nilai;
}

int? angkaOpsional(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai == null) return null;
  if (nilai is! int) {
    throw FormatException('"$kunci" harus angka, dapat $nilai');
  }
  return nilai;
}

bool flag(PetaJson m, String kunci, {bool bawaan = false}) {
  final nilai = m[kunci];
  if (nilai == null) return bawaan;
  if (nilai is! bool) {
    throw FormatException('"$kunci" harus bool, dapat $nilai');
  }
  return nilai;
}

DateTime tanggalWajib(PetaJson m, String kunci) =>
    tanggalDariKode(teksWajib(m, kunci));

DateTime? tanggalOpsional(PetaJson m, String kunci) {
  final nilai = teksOpsional(m, kunci);
  return nilai == null ? null : tanggalDariKode(nilai);
}

DateTime waktuWajib(PetaJson m, String kunci) =>
    waktuDariKode(teksWajib(m, kunci));

DateTime? waktuOpsional(PetaJson m, String kunci) {
  final nilai = teksOpsional(m, kunci);
  return nilai == null ? null : waktuDariKode(nilai);
}

List<T> daftarObjek<T>(PetaJson m, String kunci, T Function(PetaJson) bangun) {
  final nilai = m[kunci];
  if (nilai == null) return const [];
  if (nilai is! List) {
    throw FormatException('"$kunci" harus daftar, dapat $nilai');
  }
  return [for (final bagian in nilai) bangun(bagian as PetaJson)];
}

/// Daftar id — `anggotaId` pada kelompok persetujuan, misalnya. Elemen yang
/// bukan teks dibiarkan gagal, tidak dibungkam dengan `toString()`.
List<String> daftarTeks(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai == null) return const [];
  if (nilai is! List) {
    throw FormatException('"$kunci" harus daftar, dapat $nilai');
  }
  return [
    for (final bagian in nilai)
      bagian is String
          ? bagian
          : throw FormatException('"$kunci" berisi $bagian'),
  ];
}

T enumDariKode<T extends Enum>(String kode, List<T> pilihan) {
  for (final nilai in pilihan) {
    if (nilai.name == kode) return nilai;
  }
  throw FormatException(
    '"$kode" bukan salah satu ${pilihan.map((e) => e.name)}',
  );
}

/// Enum yang boleh absen — `hasil` pada penempatan yang tahun ajarannya belum
/// selesai, misalnya. Kunci dengan nilai null dan kunci yang tidak ada diperlakukan
/// sama, karena fixture menulis keduanya secara bergantian.
T? enumOpsional<T extends Enum>(PetaJson m, String kunci, List<T> pilihan) {
  final kode = teksOpsional(m, kunci);
  return kode == null ? null : enumDariKode(kode, pilihan);
}

PetaJson petaObjek(PetaJson m, String kunci) {
  final nilai = m[kunci];
  if (nilai == null) return const {};
  if (nilai is! Map) {
    throw FormatException('"$kunci" harus objek, dapat $nilai');
  }
  return nilai.cast<String, Object?>();
}

/// Lokalisasi tanggal Indonesia — UX.md §15: `dd MMMM yyyy`, zona WIB.
library;

const bulanPenuh = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String tanggalIndonesia(DateTime d) =>
    '${d.day} ${bulanPenuh[d.month - 1]} ${d.year}';

/// Nama hari singkat untuk grid kalender (indeks 0 = Senin, mengikuti
/// `DateTime.weekday`). Data locale, sama seperti [bulanPenuh].
const hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

/// Membaca tampilan `dd MMMM yyyy` — format yang sama dengan [tanggalIndonesia]
/// (§15). Mengembalikan null bila teks tidak sah, termasuk tanggal yang
/// melompat ke bulan lain (30 Februari).
DateTime? tanggalDariTeks(String teks) {
  final bagian = teks.trim().split(RegExp(r'\s+'));
  if (bagian.length != 3) return null;
  final hari = int.tryParse(bagian[0]);
  final tahun = int.tryParse(bagian[2]);
  if (hari == null || tahun == null) return null;
  final bulan = bulanPenuh.indexWhere(
    (b) => b.toLowerCase() == bagian[1].toLowerCase(),
  );
  if (bulan < 0) return null;
  final hasil = DateTime(tahun, bulan + 1, hari);
  if (hasil.day != hari || hasil.month != bulan + 1 || hasil.year != tahun) {
    return null;
  }
  return hasil;
}

/// Jam menit untuk cap cetak — §15 hanya mendefinisikan format tanggal,
/// jadi waktu ditulis `HH:mm` dua digit, zona WIB seperti tampilan lain.
String waktuWIB(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Baris "Cetak …" pada kaki dokumen A4 (§7.7). Tanggalnya memakai format
/// kanonik §15 — spesimen web menyingkat bulan ("12 Jan 2026"), dokumen tidak
/// mengenal singkatan bulan, jadi format UI yang dipakai.
String capCetak(DateTime d) => 'Cetak ${tanggalIndonesia(d)}, ${waktuWIB(d)}';

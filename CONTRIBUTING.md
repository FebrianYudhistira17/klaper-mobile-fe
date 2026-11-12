# CONTRIBUTING — cara mengubah repo ini

Dokumen otoritatif desain: `../referensi-design/DESIGN.md` (Edisi III.1,
mobile-only) dan `../referensi-design/ux.md` (Edisi II). Keduanya menang dari
kode, dari komentar, dan dari preferensi siapa pun — termasuk preferensi AI.
Kalau kode dan dokumen bertabrakan, yang benar adalah **membetulkan salah satu
dan mencatatnya**, bukan membiarkan keduanya hidup.

## Gate

```bash
bash tool/verify.sh
```

`custom_lint` (aturan token desain) → `flutter analyze` (gagal termasuk pada
`info`) → `flutter test`. Semua harus hijau sebelum commit. Tidak ada jalan
pintas: `--no-verify` bukan opsi di repo ini.

## Aturan yang ditegakkan mesin, bukan oleh review

| Aturan | Penegak |
| --- | --- |
| Tidak ada `Color(0xFF…)`, gradien, glass, shadow inline, angka desain literal di parameter widget | `packages/klapper_lints` via `custom_lint` |
| Komponen berubah bentuk → golden gagal | `test/golden_components_test.dart` (104 PNG) |
| Target sentuh < 48dp yang benar-benar bisa diketuk | `test/a11y_audit_test.dart` (mengukur `RenderBox.size`) |
| Tooltip ikon tidak sampai ke pembaca layar | `test/a11y_audit_test.dart` (membaca `SemanticsData`) |
| Teks 1,3×/2,0× memangkas hal yang utuh di 1,0× | `test/text_scale_test.dart` |
| Kontras < WCAG pada pasangan warna mana pun | `test/palette_test.dart` |

Prinsip di baliknya satu: **kalau sebuah aturan hanya diuji dengan membaca
parameter, aturan itu tidak diuji.** Test per-komponen pernah lolos sambil
membawa tombol 40dp, karena yang diassert adalah token `touchTarget`, bukan
kotak yang dilayout. Audit mengukur yang kedua.

## Keputusan stack data (Fase 2)

### State management: Riverpod 3 (`flutter_riverpod`)

Dipilih dari tiga kandidat (Riverpod / Bloc / ValueNotifier) karena satu alasan
yang bisa diukur: setiap layar di aplikasi ini punya **empat keadaan**
(rangka / kosong / galat / data — ux.md §14, dan galeri sudah punya komponennya
untuk itu). `AsyncValue` adalah satu-satunya kandidat yang membuat empat
keadaan itu jadi tipe, bukan konvensi: `loading` / `error` / `data` dipaksa
ditangani di tempat, dan `when()` gagal compile kalau ada cabang yang dilupakan.

- ValueNotifier: nol dependensi, tapi empat keadaan harus dijahit tangan di
  setiap layar — dan layar yang lupa cabang `error` tetap compile.
- Bloc: cocok untuk tim besar dengan event log eksplisit; di aplikasi
  baca-tulis dengan ~9 tujuan, ceremony-nya lebih besar dari nilainya.
- Riverpod: provider = titik injeksi repository, jadi mengganti mock dengan API
  nyata adalah satu perubahan di satu file, bukan 20 panggilan konstruktor.

Yang dipakai: `NotifierProvider` / `AsyncNotifierProvider` / `Provider`, dan
widget `ConsumerWidget` / `ConsumerStatefulWidget` — di Riverpod 3 semuanya,
termasuk `ProviderScope`, diekspor dari `package:flutter_riverpod` biasa
(diperiksa ke `flutter_riverpod-3.3.2/lib/flutter_riverpod.dart`, bukan dari
ingatan). Yang legacy dan **jangan** dipakai: `StateNotifierProvider` dan
`ChangeNotifierProvider` — keduanya memang ada di
`package:riverpod/legacy.dart` dan tidak akan berkembang lagi.

Satu sifat Riverpod 3 yang mudah terlewat: provider **keepAlive secara default**
dan **mencoba ulang bacaan yang gagal secara senyap** (default
`ProviderContainer.defaultRetry`: sampai 10x backoff, dan selama itu
state-nya `AsyncLoading`, bukan `AsyncError`). Keduanya sudah dinetralkan di
`lib/app/kebijakan_ulang.dart` dan dipasang di `ProviderScope` aplikasi maupun
wadah uji; kalau sebuah test membuat `ProviderContainer` sendiri, `retry:`
harus ikut dibawa, kalau tidak keadaan galat tidak pernah teruji.

### Routing: `go_router` dengan struktur nested

Bukan pilihan bebas — `plan.md` Fase 2 menyebutnya, dan peta rute ux.md §4.2
sudah menuliskan strukturnya (termasuk nested `/siswa/:id/wali`,
`/klapper/:angkatan`). Bottom nav lima tujuan (ux.md §12) dibungkus
`StatefulShellRoute.indexedStack` supaya cabang menjaga statenya; rute di luar
lima tujuan itu dibuka tanpa baris nav, karena §12 mengunci lima tujuan global
dan tidak lebih. **Nama tujuan hanya dari glosarium** — bukan dari nama folder,
dan `test/router_test.dart` membandingkan pohon rute terpasang dengan salinan
daftar §4.2 agar keduanya tidak bercerai diam-diam.

### Model data: ditulis tangan, tanpa codegen

`plan.md` menyebut `freezed` atau `dart_mappable`. Keduanya tidak dipakai, dan
alasanya bukan selera:

1. **Dart 3 sudah memberi yang paling kita butuhkan.** `sealed class` +
   `switch` ekshaustif menutup kasus yang dulu alasan utama codegen (union
   type). Untuk keadaan seperti "pengajuan: tunggal / kelompok / ditolak",
   compiler sudah memaksa semua cabang ditangani tanpa generator.
2. **Codegen menambah satu cara untuk curang.** `.g.dart` yang basi tetap
   compile. Di repo tanpa VCS yang bisa menahan manusia (dan dengan AI sebagai
   kontributor tetap), "generate dulu, baru percaya" adalah aturan yang mudah
   dilanggar diam-diam.
3. **Gate harus tetap jujur dan cepat.** `build_runner` menambah 1–2 menit per
   jalan dan satu langkah yang bisa gagal karena alasan yang tidak ada
   hubungannya dengan perubahan Anda.

Yang hilang dari freezed kita ganti dengan test, bukan dengan doa:
`test/models_equality_test.dart` menuntut, untuk **setiap field** di setiap
model, bahwa dua instance yang berbeda hanya di field itu tidak boleh setara —
ini menangkap field yang lupa dimasukkan ke `==`/`hashCode`. Dan
`test/models_roundtrip_test.dart` menuntut `decode(encode(x)) == x` untuk
setiap baris fixture, yang menangkap salah ketik nama kunci JSON.

Reversibel: kalau nanti codegen terbukti lebih murah, yang berubah hanya
deklarasi model — test equality/roundtrip di atas tetap menjadi gerbangnya.

## Aturan data yang berasal dari dokumen

- **Simpan UTC, tampil WIB** (ux.md §15). Model menyimpan `DateTime` UTC;
  yang boleh dilihat pengguna hanya lewat format `dd MMMM yyyy`. Jangan pernah
  membandingkan tanggal dengan string.
- **NISN 10 digit, NIS sesuai format sekolah** — dan keduanya `String`, bukan
  angka. NISN boleh berawalan 0; `int` akan menghapusnya.
- **Nomor klapper tidak pernah `int`.** `15a`, `15b` adalah nomor yang sah dan
  ditampilkan apa adanya, tidak dinormalisasi (ux.md §3).
- **Status bukan kolom yang diedit.** Riwayat status adalah timeline event;
  koreksi = event baru yang menunjuk event lama (`SUPERSEDED`), bukan menimpa
  (ux.md §3, §5.6).
- **Anonim ≠ arsip.** Anonim tetap tampil dengan pseudonim dan tetap dihitung;
  arsip tidak tampil dan tidak dihitung (ux.md §3, AC-52). Dua-duanya harus
  bisa diuji terpisah.
- **Copy tidak boleh dikarang.** Semua string UI berasal dari ux.md §10/§15;
  kalau kalimat yang dibutuhkan belum ada, itu pertanyaan untuk pemilik produk,
  bukan kesempatan menulis sendiri.

## Cara menambah layar

1. Baca dulu bagian yang relevan di ux.md (§4.2 rute, §6 layar, §9 status) dan
   DESIGN.md §6/§11. Tidak ada layar yang dimulai dari widget.
2. Tambah rute di `lib/app/router.dart` sesuai peta §4.2 — bukan rute baru yang
   tidak ada di dokumen.
3. Data lewat provider; layar tidak memanggil repository langsung. Untuk
   daftar yang bisa difilter, **satu provider yang `watch` state filternya**,
   bukan `family` per nilai filter: family membuat provider baru tiap ketikan,
   jadi nilai lama tidak pernah tertinggal dan §13 ("daftar tidak dikosongkan
   saat hasil baru dihitung") tidak bisa diuji sama sekali — cabang
   `AsyncLoading(hasValue: true)`-nya mati tanpa ada yang sadar.
4. Empat keadaan wajib ada dan wajib diuji.
5. Tambah contoh ke `lib/gallery/klapper_gallery_cases.dart` kalau ada varian
   komponen baru — golden, audit a11y, dan uji teks mengambil dari daftar yang
   sama, jadi "tambah ke galeri" otomatis berarti "ikut semua QA".
6. Kalau layar itu ada di daftar wajib uji DESIGN.md §11 (Login, Beranda,
   Daftar siswa, Profil siswa, Import, Klapper, Persetujuan), daftarkan ke
   `test/text_scale_test.dart`. Uji teks di level layar bukan formalitas: ia
   menemukan pemangkasan yang tidak terlihat di level komponen.

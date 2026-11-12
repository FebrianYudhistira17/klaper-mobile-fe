# AGENTS.md — cara bekerja di repo ini untuk sesi AI

Repo ini punya dokumen desain yang lebih otoritatif dari kode, dan Anda
(Fase 4) adalah kontributor tetap di dalamnya. Aturan di bawah ini bukan gaya
penulisan; setiap butir adalah tempat sesi sebelumnya kehilangan waktu atau
salah keputusan.

`CONTRIBUTING.md` = aturan stack dan cara menegakkan desain. File ini = cara
bekerja. Kalau keduanya bertabrakan, `CONTRIBUTING.md` menang.

## 1 · Urutan baca, sebelum menyentuh kode

1. `../referensi-design/ux.md` (Edisi II) — alur, aturan bisnis, copy.
2. `../referensi-design/DESIGN.md` (Edisi III.1) — token, komponen, geometri.
3. `../plan.md` — fase, status, dan keputusan yang sudah diambil.
4. `docs/pilot-audit.md` — celah dokumen; bagian **B** adalah yang **belum**
   boleh Anda putuskan sendiri.
5. `CONTRIBUTING.md` — gate, aturan Riverpod/model/routing.

Tidak ada tugas yang mulai dari widget. Mulai dari nomor §.

## 2 · Empat hal yang tidak boleh dikarang

| Jangan dikarang | Karena |
| --- | --- |
| Copy UI (label, headline, pesan galat/empty) | ux.md §10/§15 adalah daftar kanonik; kalimat yang belum ada = pertanyaan untuk pemilik produk, bukan kesempatan menulis |
| Aturan bisnis (transisi status, siapa boleh apa, urutan daftar) | ux.md §5/§7/§11; tabel transisi bahkan belum ada (B1) — menebaknya berarti membangun validasi yang akan dibuang |
| Skema data yang tidak terdaftar di dokumen | sudah terjadi lima kali; hasilnya B13. Bentuknya: simpan selektif (`String`, bukan enum yang mengarang himpunan) dan daftarkan celahnya |
| Nilai token desain | `packages/klapper_lints` menolak warna/angka literal, dan palet §2 sudah terbukti lolos kontras — angka baru = risiko yang tidak perlu |

## 3 · Cara mencatat ketidaksepakatan dengan dokumen

Pilih salah satu, dan tulis:

- **(A) kami putuskan + implementasikan** → `docs/pilot-audit.md` bagian A,
  dengan tabel keputusan kalau itu menyangkut nilai visual, plus baris di
  bagian E.
- **(B) kami tidak bisa putuskan** → bagian B, dengan apa yang ada di dokumen
  dan apa yang tidak. B1–B15 adalah preseden: formatnya
  *apa yang ditanyakan · apa yang ada di dokumen · keputusan sementara*.

Yang tidak boleh: membiarkan kode dan dokumen hidup berdampingan tanpa catatan.
Itu cara satu-satunya sesi berikutnya mengulang kesalahan yang sama.

## 4 · Gate

```bash
bash tool/verify.sh
```

Jalankan **sesudah setiap perubahan nyata**, bukan "nanti di akhir".
`flutter analyze` di repo ini gagal bahkan untuk `info`, jadi lint kecil bukan
dekorasi. Tidak ada `--no-verify` dan tidak ada pengecualian inline tanpa
alasan yang bisa dibaca manusia tiga bulan lagi.

## 5 · Konvensi yang membuat diff tetap kecil

- **`dart format` hanya pada file yang Anda ubah.** Menjalankannya di seluruh
  `lib/` pernah mengubah 41 file dan memunculkan 10 `info` baru
  (`curly_braces_in_flow_control_structures`) yang tidak ada hubungannya dengan
  tugas sedang.
- **Identifier, komentar, dan nama test berbahasa Indonesia.** Nama test
  dibaca sebagai kalimat perilaku (`'reveal dua langkah: konfirmasi menyebut
  aktor, waktu, audit'`), bukan sebagai label teknis.
- **Setiap aturan yang ditegakkan kode menyebut § atau AC-nya** di komentar
  dekat penegaknya, bukan di commit message.
- **Tidak ada git di direktori ini.** Yang bisa rusak tidak bisa dikembalikan.
  Jangan hapus/replace massal tanpa membaca dulu isinya; kalau ragu, salin,
  jangan timpa.

## 6 · Peta tempat

| Tempat | Isi |
| --- | --- |
| `lib/app/` | `router.dart` (peta §4.2), `repositories.dart` (satu-satunya yang tahu datanya buatan), `sesi.dart`, `keadaan_uji.dart`, `kebijakan_ulang.dart`, `placeholder_layar.dart` |
| `lib/design_system/tokens/` | palet, tipografi, spacing, radii, theme — sumber tunggal nilai |
| `lib/design_system/components/` | 25 komponen; tidak ada layar di sini |
| `lib/design_system/patterns/` | komposisi lintas komponen (bottom nav, content bounds) |
| `lib/features/<domain>/{models,data,screens}` | model + repository + provider + layar domain |
| `lib/gallery/` | daftar spesimen komponen; ikut golden, a11y, dan uji teks |
| `test/support/penyedia_uji.dart` | `scopeUji` / `bungkusUji` / `wadahUji` / `repositoriUji` |
| `test/support/semantik.dart` | `pohonSemantik()` — `SemanticsData` hasil layout, bukan parameter widget |
| `tool/verify.sh` | gerbang |

## 7 · Kalau menambah layar

Ikuti `CONTRIBUTING.md` §"Cara menambah layar". Yang paling sering terlewat
di sini:

1. Empat keadaan ux.md §14 bukan pekerjaan tambahan — `AsyncValue` + `switch`
   ekshaustif sudah memaksanya; yang harus Anda tulis hanya uji tiap cabang.
2. Uji keadaan `muat` di level widget (`tester.pump()`, bukan
   `pumpAndSettle`), bukan di container: `muatTahan` sengaja tidak pernah
   selesai, dan loop `isLoading` di atas wadah murni akan menggantung sampai
   `TimeoutException`.
3. `pumpAndSettle` BUKAN cara melewatkan timer repository: ia berhenti begitu
   tidak ada frame dijadwalkan, dan `Future.delayed` mock tidak menjadwalkan
   frame. Pompa durasi yang sebenarnya dulu
   (`await tester.pump(const Duration(milliseconds: 200))`), baru settle —
   kalau tidak, uji selesai dengan timer aktif dan gagal dengan
   "A Timer is still pending".
4. Kalau layar baru termasuk daftar wajib uji DESIGN.md §11 (Login, Beranda,
   Daftar siswa, Profil siswa, Import, Klapper, Persetujuan), daftarkan juga
   di `test/text_scale_test.dart` — daftarnya ada di dokumen, dan uji itu
   menemukan pelanggaran nyata pada hari ia ditulis (hint field search
   terpotong pada 2,0×; lihat pilot-audit B17).
5. Untuk membaca pohon semantik pakai `pohonSemantik()`
   (`test/support/semantik.dart`), jangan menulis ulang jalannya.
   `tester.ensureSemantics()` harus ditutup **di dalam badan test**: verifikasi
   akhir flutter_test berjalan sebelum `tearDown`, jadi handle yang dibuang
   lewat `addTearDown` tetap membuat test gagal.

## 8 · Status hari ini

Fase 0–2 selesai (token → komponen → QA → model, fixture, repository, provider,
routing). Fase 3 adalah dokumen kerja AI. Fase 4 berjalan: **4a Daftar & Cari
Siswa** selesai, 375 test hijau; Login, Beranda, Klapper, Absensi, Persetujuan,
Pengaturan belum. Yang menahan layar tertentu bukan kode, tapi keputusan
pemilik: B1 (tabel transisi), B3 (jumlah tab mobile), B11 (bottom nav 200%),
B12 (font golden), B13/B14 (skema kolom), B15 (copy placeholder), B16 (chip
filter lanjutan + toleransi salah ketik + paginasi), B17 (field satu baris vs
teks 2,0×).

# Pilot Audit — Detail Siswa (Fase 0)

Tanggal: 2026-11-03 · Layar pilot: **Detail Siswa** · Klien: Flutter (Mobile)
Dokumen yang diaudit: `referensi-design/DESIGN.md` (Edisi III) dan
`referensi-design/ux.md` (Edisi I), diverifikasi terhadap
PRD — Aplikasi Klapper Siswa (SMKN 2 Singosari).

Metode: bukan membaca ulang — token → komponen → layar → test. Yang di bawah
ini adalah tempat eksekusi berhenti karena dokumen tidak menjawab, dibagi
menjadi **(A) sudah kami putuskan + implementasikan** dan **(B) butuh keputusan
Anda**.

---

## 0 · Hasil eksekusi

| Item | Status |
| --- | --- |
| Token layer (palette, typography, spacing, theme) | jadi, 4 file |
| Komponen pilot | 8 + 2 (`KlapperStatusMap`, `KlapperMaskedField`) + 1 pattern (`KlapperContentBounds`) |
| Layar Detail Siswa | jadi — 4 keadaan, 2 tab, reveal sensitif, pengajuan status |
| Fixture + mock repository | jadi — 4 siswa, tanpa backend |
| Audit kontras WCAG otomatis | `test/palette_test.dart` — 10 pasangan, **semua lolos** |
| Widget test perilaku | 10 test — masking, gate peran, reveal, SUPERSEDED, empty, error, AC-38 |
| Golden test 3 breakpoint × 2 theme | 8 golden di `test/goldens/` |
| `flutter analyze` | bersih, 0 issue |

Palet DESIGN.md §2.4 **terbukti**: semua pasangan teks yang kami pakai ≥ 4,89:1
dan pasangan kunci (ink/bone 15,3:1) lolos. Ini bukan temuan baru — ini konfirmasi
bahwa bagian dokumen yang paling terukur memang bisa dieksekusi apa adanya.

---

## A · Celah yang sudah kami tutup di kode (dan harus masuk dokumen)

### A1. Berat 650 tidak bisa dinyatakan `FontWeight`, tapi bisa lewat `FontVariation`
DESIGN.md §3 menspesifikasikan berat **650** untuk Page title, Sheet title, dan
Overline. `FontWeight` Flutter hanya menyediakan w100…w900 dan konstruktornya
privat — `FontWeight.w650` dan `const FontWeight(650)` keduanya gagal kompilasi.
**Kami putuskan:** `fontVariations: [FontVariation('wght', 650)]` dengan
`fontWeight: FontWeight.w700` sebagai fallback untuk font non-variabel. Font kami
variable (Inter, DM Sans, JetBrains Mono diunduh sebagai sumbu `wght`), jadi
650 **tercapai persis** — tidak ada kompromi. Dokumen §10 perlu mencatat resep
ini, karena tanpa itu AI akan diam-diam turun ke 600 atau 700.

### A2. Overline 11,5px bertabrakan dengan floor 12px — di dalam DESIGN.md sendiri
§3 menulis overline 11.5; §1.8/§13 melarang apa pun di bawah 12px.
**Kami putuskan:** 12px, `letterSpacing` dinaikkan ke 0,84 agar +0,07em tetap
terasa sama. Dokumen perlu mencatat konversi ini, bukan membiarkannya kontradiksi.

### A3. `textCase` tidak ada di `TextStyle` Flutter
§3 mensyaratkan overline kapital. CSS punya `text-transform`; Flutter tidak.
**Kami putuskan:** kapitalisasi dilakukan di tempat pemakaian. Dokumen §10
(pemetaan Flutter) perlu menyebutnya, karena ini persis tipe hal yang "diisi
Material default" kalau tidak dispesifikasikan (§1.10).

### A4. Enam level badge tidak punya tripel warna konkret
§5 mendefinisikan level lewat *nama* (solid/outline/inverse/struck/quiet/soft)
dan menyatakan setiap badge = **fill + border + glyph**. Tiga level (quiet,
outline, struck) memakai fill transparan — tripel itu tidak terpenuhi apa adanya.
**Kami putuskan** (perlu disahkan):

| Level | Fill | Border | Teks |
| --- | --- | --- | --- |
| solid | hue status / tinta | warna sama, 1,5px | putih / on-ink |
| outline | transparan | hue status, 1,5px | hue status |
| inverse | tinta (mode malam: bone) | warna sama | paper / night |
| struck | transparan | hue @ 55%, 1px | hue, dicoret |
| quiet | transparan | tinta, 1,5px | warna teks normal |
| soft | hue @ 10% | hue @ 45% | hue |

`inverse` untuk "sedang dilihat" ambigu di layar detail — status yang ditampilkan
*adalah* status yang sedang dilihat. Kami tafsirkan: badge status pada header
detail = fill tinta.

### A5. Tiga glyph status tidak ada di font mana pun; sisanya cuma ada di Inter

Kami ukur cakupan font yang kami bundle sendiri (`fc-query`), bukan asumsi:

| Font | U+25CF ● | U+25CB ○ | U+2713 ✓ | U+2298 ⊘ | U+2192 → | U+2020 † | U+23F8 ⏸ | U+271D ✝ | U+231B ⌛ |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Inter | ya | ya | ya | ya | ya | ya | **tidak** | **tidak** | **tidak** |
| DM Sans | tidak | tidak | tidak | tidak | ya | ya | tidak | tidak | tidak |
| JetBrains Mono | ya | tidak | tidak | tidak | ya | ya | tidak | tidak | tidak |

Dua masalah konkret:

1. **⏸ (Putus sekolah), ✝ (Meninggal dunia), ⌛ (Cuti — pemetaan baru ux.md §9.1)
   tidak ada di ketiganya.** Di device glyph ini jatuh ke font fallback sistem
   (Noto di Android) — tampil, tapi dengan wajah asing; di layar tanpa fallback
   ia jadi tofu. §1.4 "tidak ada hue keempat" punya padanan tipografi yang belum
   dinyatakan: tidak ada glyph keempat.
2. **Yang tersedia pun hanya tersedia di Inter**, sementara §3 menetapkan teks
   label badge memakai DM Sans. Badge yang sah secara dokumen menuntut pergantian
   font per span — hal yang tidak pernah diizinkan maupun dilarang.

**Kami putuskan:** glyph dirender lewat fallback sistem dan **tidak pernah**
menjadi pembawa makna tunggal — label Indonesia + `Semantics` selalu ada, glyph
dibungkus `ExcludeSemantics` agar screen reader tidak membacanya dua kali.
**Dokumen harus memilih:** ganti tiga glyph yang tak tertutup (mis. ⏸ → ‖,
✝ → †,  → ◷ atau cukup label "Cuti"), atau nyatakan Material Icons sebagai
pembawa glyph resmi dan petakan kode nomornya satu per satu.

### A6. Sheet vs dialog pada 480–1023dp — dua dokumen saling meniadakan
§7: "sheet < 480dp, dialog tengah ≥ 480". §11: "480–1023dp … sheet maks 560dp".
Jadi form pada 700dp: sheet atau dialog?
**Kami putuskan:** mengikuti §7 (dialog tengah, maks 420dp) dan `KlapperSheet`
tetap membatasi diri 560dp bila dipakai di rentang itu. Dokumen harus memilih
salah satu aturan dan menghapus yang lain.

### A7. Lebar konten 480–1023dp tidak dibatasi
§11 memberi cap 1040dp hanya untuk ≥1024. Golden 700dp pertama kami memperlihatkan
form melebar penuh. **Kami putuskan:** `KlapperContentBounds` — cap 1040 pada
≥1024; rentang medium dibiarkan mengisi (butuh keputusan, lihat B4).

### A8. Bayangan spec tidak bisa dinyatakan lewat `elevation` Flutter
§4 menspesifikasikan `0 16px 40px −16px navy@45%`. `ThemeData.elevation`
menghasilkan bayangan Material (hitam, umbra+penumbra) — bukan itu.
**Kami putuskan:** `BoxShadow` eksplisit di palet (`sheetShadow`) dan `elevation`
hanya sebagai sinyal urutan. Dokumen §4/§10 harus mengatakan: *jangan pakai
`elevation` untuk spec ini; pakai `BoxShadow` literal.*

### A9. Pemetaan §10 tidak menutup komponen yang dibutuhkan pilot
§10 memetakan bone/paper/ink/hairline/status, tetapi tidak memetakan: App Bar
(64dp), TabBar (underline tinta 2px), Tooltip, SnackBar/Toast, Date Picker,
Skeleton. Semua itu hari ini jatuh ke default Material — persis yang §1.10
larang. **Kami putuskan:** App bar & TabBar kami tema manual di layar;
Date picker **masih default Material** (lihat B6).

### A10. Ikon: "navy-500/400 hanya non-teks" — tapi yang mana?
§2.1 membatasi navy-500/400 ke ikon/meter tanpa menyebut ikon mana.
**Kami putuskan:** ikon struktural = tinta (`onSurface`); navy-500 untuk meter.
Perlu satu kalimat di dokumen.

### A11. Input kata sandi tidak ada di daftar komponen yang ada (ditemukan Fase 4c)
`KlapperInput` (DESIGN.md §6) tidak punya varian obscured, dan login butuh
field yang sandinya tidak tampil. `KlapperMaskedField` bukan kandidat: ia
untuk reveal data sensitif dua langkah, bukan input.
**Kami putuskan:** komponen baru `KlapperPasswordField` — geometri, border,
label, dan pesan inline persis `KlapperInput` (lewat `KlapperFieldShell` +
`klapperFieldDecoration`), ditambah `obscureText` dan ikon tampil/sembunyikan
yang tooltip-nya [kata kerja]+[objek] dengan objek = label field (pola ux.md §5
yang sama dengan `KlapperMaskedField`). Ikut galeri (golden + a11y + uji teks
otomatis); **baseline golden belum dibuat** — menunggu `flutter test
--update-goldens` di lingkungan yang punya Flutter (B12 soal font berlaku).

---

## B · Yang tidak bisa kami putuskan sendiri — butuh keputusan Anda

### B1. Tabel transisi status tidak ada di mana pun
UX.md §5.9: "Transisi divalidasi terhadap tabel transisi status — transisi ilegal
tidak pernah sampai ke pengajuan." Tabel itu tidak ada di ux.md dan tidak kami
temukan di bagian PRD yang bisa dibaca. Pilot kami menebak: operator boleh
mengusulkan 7 status dari status aktif, dan status final (Lulus, Pindah keluar,
Mengundurkan diri, Dikeluarkan, Putus sekolah, Meninggal dunia) tidak punya
tombol ajukan. **Ini blokade untuk Fase 2** — tanpa tabel, validasi transisi
tidak bisa diimplementasikan, hanya bisa dikira-kira.

### B2. "Maksimal satu badge per baris" vs timeline event
DESIGN.md §5 membatasi satu badge per baris. UX.md §9.2 menuntut baris timeline
menampilkan **status event** (PENDING/disetujui/ditolak/SUPERSEDED) — pada baris
yang juga membawa status siswa. Pilot kami memilih: badge keadaan menggantikan
badge status, sehingga status event tidak terlihat. Dua-duanya melanggar salah
satu dokumen. Perlu keputusan: kecualikan timeline, atau definisikan badge
sekunder.

### B3. Tujuh tab profil siswa di layar 6 inci
UX.md §4.3 menetapkan 7 tab (Ringkasan · Wali · Alamat · Riwayat Kelas · Riwayat
Status · Atribut · Perubahan). §12.3 membatasi mobile ke "baca siswa" tanpa
mengatakan bagaimana 7 tab muat di satu jempol. Pilot kami: 2 tab — Ringkasan
(dengan wali folded ke dalamnya) dan Riwayat Status. Alamat, Riwayat Kelas,
Atribut, dan Perubahan **belum punya tempat**. Ini keputusan arsitektur
informasi mobile, bukan detail visual.

### B4. Klien Flutter pada ≥1024dp
DESIGN.md §7: desktop memakai side rail 240dp. PRD §2.4: mobile = baca +
persetujuan, dan mobile *adalah* klien Flutter. Jadi ketika Flutter dijalankan
di desktop/web, ia harus jadi "mobile yang dilebarkan" atau "web yang
dikecilkan"? Tidak ada yang memutuskan. Golden desktop kami sekarang
menampilkan layar ponsel yang disenter — sah secara §11, tapi tidak menjelaskan
diri (§1.11).

### B5. Reveal: per field atau per peristiwa?
AC-69 "tepat satu entri audit baca sensitif". §7.4 tidak menyebut apakah membuka
NIK lalu NIK wali = satu peristiwa atau dua. Pilot: per field, satu entri per
field. Auto-mask juga tidak dispesifikasikan untuk navigasi keluar (kami
biarkan timer mati bersama widget).

### B6. Date picker belum sesuai §6
§6 mensyaratkan "grid mono; hari terpilih fill tinta; tanpa rentang berwarna".
`showDatePicker` Material 3 tidak bisa mencapai itu lewat theme saja. Butuh
komponen sendiri — masuk daftar Fase 1, dan dokumen perlu menyebut apakah
`KlapperDatePicker` mengganti widget Material atau membungkusnya.

### B7. Pesan galat untuk kegagalan transport
§8.3 memetakan 15 kode bisnis — tidak ada baris untuk "jaringan mati / 500".
Pilot kami mengarang: "Data siswa gagal dimuat · periksa koneksi · Coba ulang".
Satu baris perlu ditambahkan, termasuk untuk 401 sesi berakhir (idle 30 menit,
§5.14) yang di mobile justru sering terjadi.

### B8. KK tidak punya tempat
UX.md §11.1 dan §5.1 memperlakukan KK sebagai identifier sensitif yang
menyamar/tidak dirender, tetapi tidak satu pun layar mendefinisikan di mana KK
tampil. Model pilot tidak memuat KK karena tidak ada tempat menunjukkannya.

### B9. Temuan TINGGI pada layar detail
§7.6: gate kelengkapan harus "menautkan langsung ke daftar temuan yang gagal".
Detail Siswa mobile tidak menampilkan indikator temuan sama sekali hari ini.
Perlu diputuhkan: banner di header, baris di Ringkasan, atau tab sendiri.

### B10. Pengajuan yang belum disetujui — apa yang berubah di header?
Setelah operator mengajukan, pilot menampilkan event PENDING di riwayat dan
**mempertahankan** badge header pada status efektif kini. §5.9 tidak mengatakan
apakah header boleh menampilkan "menunggu". Ini tempat persis UI bisa
membohongkan keadaan.

### B11. §11 200% tidak bisa dipenuhi label bottom nav (ditemukan Minggu 3)
§7 mengunci lima tujuan, §11 mengunci ponsel <600dp → 78dp per butir.
"Persetujuan" butuh **89,4dp pada 1,3×** dan 134,8dp pada 2,0× (DMSans 12px,
diukur). Satu kata tidak punya tempat wrap; 12px sudah lantai §1.8 sehingga
tidak boleh dikecilkan. §11 menuntut "kontrol tumbuh tanpa ellipsis baru" —
yang bisa dipenuhi hanya dengan salah satu dari: (a) ellipsis dan terima
§11 dilanggar di butir itu, (b) ganti label jadi kata yang muat (mis.
"Periksa" — tapi §12 ux.md mengunci namanya), (c) empat tujuan, (d) izinkan
nav bar tumbuh dan pecah dua baris untuk semua label. Hari ini (a), didaftar
eksplisit di `_pangkasDarurat` `test/text_scale_test.dart` dan test gagal
kalau entri itu tidak lagi terpakai.

### B12. Golden dirender box-test font, uji teks dirender font bundel
Dua alat ukur, dua font — dan itu tidak bisa dibiarkan diam-diam. Uji teks
harus pakai Inter/DMSans/JetBrainsMono karena invarian §11 adalah invarian
lebar teks (dengan box-test font: 13 "pelanggaran", semuanya palsu). Golden
masih box-test: 104 PNG baseline sudah dibangun di atasnya, dan memindahkannya
ke font bundel berarti regenerasi total + baseline yang bisa dibaca manusia. Yang terakhir itu argumen kuat untuk
pindah. Butuh keputusan: regenerasi golden
dengan font bundel (disarankan), atau dua keluarga pengukuran tetap resmi
berbeda.

### B13. Skema data yang tidak pernah didaftar dokumen (ditemukan Fase 2)
Model penuh memaksa tiap kolom dinyatakan, dan lima di antaranya tidak punya
sumber di DESIGN.md/ux.md/PRD. Semua disimpan selektif mungkin — `String`,
bukan enum — supaya tidak mengarang nilai yang nanti harus dipakai layar:

| Yang ditanyakan | Yang ada di dokumen | Keputusan sementara |
|---|---|---|
| Subfield alamat (RT/RW/kelurahan/kecamatan/kode pos) | hanya "detail jalan" (§5.8) dan "wilayah" (§5.11) | dua kolom itu + periode `mulai`/`selesai` |
| Tipe atribut dinamis (teks/angka/tanggal/ya-tidak) | §5.9 mendefinisikan label, `sensitif`, dan versi, tidak pernah tipe | `nilai` = teks mentah |
| Himpunan `sumber` temuan | §5.2 menyebut empat jalur lahir (BARU/PERBARUIAN/DUPLICATE/KOREKSI), tidak menutup daftar | `String` |
| Himpunan `entitas` audit | §7.3 mendaftar peristiwa baca sensitif, bukan daftar entitas | `String` |
| Siapa yang boleh mengabaikan temuan SEDANG/RENDAH | §5.12 hanya mengatur TINGGI + `SUPER_ADMIN` + alasan wajib | `penolakanAbaikan` hanya menegakkan yang tertulis |

Tiga yang pertama mengubah bentuk form (kolom teks vs angka vs tanggal vs
switch); dua yang terakhir mengubah validasi. Butuh keputusan pemilik sebelum
Fase 4 membangun layar master data.

### B14. Anonimisasi: field mana yang *bersih* per kategori §5.8
§5.8 mendaftar kategori A/B/C dan field yang *boleh* dibersihkan, tetapi tidak
memberi matriks hasil akhir. Baris `FixtureSiswa.anonim` memakai bentuk minimum
yang disebut eksplisit: pseudonim `SISWA-000123` menggantikan `nama`,
`nis`/`nisn`/`tempatLahir` dikosongkan, dan `hashNis` dipertahankan supaya
verifikasi dokumen lama tetap bisa dilakukan tanpa menyimpan NIS-nya. Tanpa
matriks itu, "sudah dianonimkan" tidak bisa diverifikasi siapa pun — termasuk
pengawas audit.

### B15. Copy placeholder "layar belum dibangun" tidak ada di §10 (ditemukan 2e)

Peta rute §4.2 mendaftar 19 rute; hanya satu yang punya layar hari ini. Rute
lainnya diarahkan ke `KlapperPlaceholderScreen` yang menampilkan: nama tujuan,
pernyataan bahwa layarnya belum dibangun, dan rujukan bagian dokumen yang
mendefinisikannya. Teks itu **bukan** copy §10 — §10 mendaftar copy empty state
produk, dan tidak mengatakan apa pun tentang keadaan "belum dibangun", karena
dokumen mengasumsikan semua rutenya punya layar.

Butuh keputusan pemilik, dua-duanya sah:

- **B15a** placeholder memang ikut rilis (mis. fitur yang di-backlog-kan per
  peran) → copy-nya harus masuk §10, dan `KlapperContentBounds`/§14 keadaan
  menyertainya.
- **B15b** placeholder hanya alat bangun (kemungkinan besar) → rute-nya jangan
  terdaftar sampai layarnya ada, dan `router_test` kehilangan pembanding
  "peta §4.2 = rute terpasang" yang hari ini menjaga keduanya tetap sama.

### B16. Filter lanjutan §5.11 tidak punya semantik (ditemukan 4a)

§5.11 mendaftar tujuh chip (angkatan, rombel, jurusan, status, jenis kelamin,
rentang tanggal lahir, wilayah) dan §6.2 menetapkan tampilannya ("chip filter
aktif = fill tinta"), tetapi tidak ada satu pun § yang menetapkan:

- apa yang dihitung tiap chip (angkatan = `siswa.angkatan`, atau angkatan
  kelas yang pernah diampu? rombel = rombel kini, atau rombel periode aktif?),
- bagaimana chip digabung (AND antar kelompok, OR dalam kelompok — atau
  sebaliknya),
- apa yang terjadi pada arsip/anonim ketika filter status menunjuk status yang
  bukan status kini,
- bagaimana filter berinteraksi dengan kueri bebas (§5.11 hanya menyebut
  "satu kolom + chip").

Membangun chip hari ini berarti memilih empat aturan itu sendiri-sendiri, dan
itu aturan bisnis, bukan preferensi UI. **Layar Cari hari ini sengaja hanya
memasang kolom** — tidak ada chip yang di-render lalu diam-diam memakai aturan
tebakan.

Dua aturan §5.11 lain yang juga belum bisa diuji jujur:

- **"Toleran salah ketik & variasi ejaan"** tidak menyebut algoritma maupun
  ambang (edit distance 1? 2? normalisasi ejaan daerah?). Tanpa angka,
  "toleran" tidak bisa diloloskan oleh test.
- **"Sort & paginasi server-side"** (§10) — mock mengembalikan seluruh baris
  dan layar me-render semuanya. Ukuran halaman, urutan halaman, dan perilaku
  scroll-ke-atas saat kueri berganti tidak ditetapkan di mana pun.

### B17. Field satu baris §6 tidak bisa menuruti 2,0× §11 (ditemukan 4a)

§11 melarang pemangkasan baru saat teks sistem 200%; §6 mengunci tinggi field
(`inputHeight`) dan search field adalah input satu baris — teks yang lebih
panjang dari lebarnya tidak punya tempat untuk tumbuh. Uji teks 2,0×
menangkapnya di layar Cari: hint `Ketik nama, NIS, atau NISN` terpotong.

Yang dilakukan hari ini: hint di layar itu dikosongkan dan label §5.11
("Cari nama, NIS, NISN") yang membawa makna. Itu bukan keputusan bebas —
**tidak ada satu pun dokumen yang mendaftar copy hint/placeholder**, jadi
menulis hint baru untuk memperbaikinya sama dengan mengarang copy (B15 untuk
field).

Butuh keputusan pemilik, dan ini menimpa komponen, bukan satu layar:

- **B17a** hint/placeholder dilarang di field satu baris; label + keterangan
  di bawah field yang bertanggung jawab (§8 sudah menspesifikasi pesan inline).
- **B17b** field boleh tumbuh jadi dua baris pada 2,0× (tinggi terkunci §6
  jadi minimum, bukan tetap).
- **B17c** hint boleh terpotong pada 2,0× dan §11 diberi pengecualian
  eksplisit untuk teks bayangan (placeholder), karena isinya selalu redundan
  dengan label.

### B18. Tiga dari empat penolakan guard tidak punya kalimat UI (ditemukan 4b)

`PenolakanPenyetuju` punya empat nilai dan model sengaja tidak membawa kalimat
("§5.5 sudah menulis kalimatnya, layar mengambilnya dari sana"). Yang tertulis
di dokumen hanya satu: pembuat ≠ penyetuju. Tiga lainnya tidak:

- **`catatanWajib`** — hari ini tidak bisa terjadi di layar karena tombol
  "Tolak dengan catatan" terkunci sampai kolom catatan terisi (aturan model
  `catatanLengkap` ditegakkan sebelum kirim). Kalau repository menolak lebih
  dulu, tidak ada kalimat untuk itu.
- **`bukanSuperAdmin`** — hari ini tidak bisa terjadi karena aksinya tidak
  dirender (§4.1). Lihat B20.
- **`sudahSelesai`** — **bisa** terjadi: dua SUPER_ADMIN membuka antrean yang
  sama, yang satu memutuskan lebih dulu. Yang dilakukan layar sekarang bukan
  mengarang kalimat, tetapi membaca antrean ulang sehingga kartu itu hilang dan
  keadaan yang tampil adalah keadaan sebenarnya.

Butuh satu baris copy per penolakan di §5.5/§10. Catatan: §7.5 menuntut "setiap
409 punya tombol jalan keluar yang spesifik", dan `sudahSelesai` adalah
konflik versi yang belum dipetakan ke §8.3 sama sekali.

### B19. "Satu primary per layar" vs "satu jempol per kartu" (ditemukan 4b)

DESIGN.md §6 mengunci **satu** tombol primary per layar. ux.md §6.6 + §12
menjadikan **kartu** unit keputusan: setiap butir antrean punya "Setujui"-nya
sendiri, tanpa dialog dan tanpa seleksi dulu. Pada antrean tiga butir, dua
aturan ini tidak bisa sama-sama benar.

Yang dipakai 4b: primary per kartu ("Setujui" / "Setujui kelompok" =
`KlapperButtonVariant.primary`; "Tolak dengan catatan" = secondary), karena
satu primary untuk seluruh layar berarti hanya satu butir yang bisa diputuskan
tanpa berpindah layar — §6.6 "tidak ada yang macet tanpa terlihat" gagal oleh
layout, bukan oleh data.

Butuh satu kalimat pengecualian di DESIGN.md §6 (mis. "satu primary per unit
keputusan"), atau aturan lain untuk layar antrean.

### B20. `/persetujuan` ada di bottom nav untuk peran yang tidak boleh
memasukkannya (ditemukan 4b)

§12 mengunci lima tujuan nav global — "Persetujuan" salah satunya — dan §4.2
mendaftarkan rutenya. §4.1 menulis matriks: Persetujuan = SUPER_ADMIN, `—`
untuk ADMIN_SEKOLAH dan OPERATOR_TU, dengan aturan "menu yang tidak boleh
dipakai **tidak dirender**, bukan dirender lalu ditolak". Dua-duanya tidak bisa
berlaku: baris nav lima tujuan tidak bisa kehilangan satu butir tanpa melanggar
§12 (dan itu sudah sesak — lihat B11), atau tetap ada dan membawa peran lain ke
layar yang tidak untuk mereka.

Yang dibangun hari ini: rutenya tetap ada, kartunya dibaca, **aksinya tidak
dirender** untuk peran tanpa hak memutuskan. Alternatif yang perlu dipilih
pemilik: (a) itu memang jawabannya, dan §4.1 perlu menyebut bahwa tujuan nav
bisa muncul dalam mode baca; (b) baris nav per peran (melanggar §12 dan B11);
(c) `—` di §4.1 berarti "layar kosong + penjelasan", yang sampai hari ini tidak
punya copy di §10.

### B21. Rute `/login` tidak ada di peta §4.2 (ditemukan Fase 4c)

Peta rute yang terpasang di `lib/app/router.dart` mendaftar lima tujuan nav dan
rute non-tujuan (`/import`, `/temuan`, `/laporan`, `/audit`, `/verifikasi/:token`)
— tidak ada `/login`, dan `router_test` menggantung pada salinan peta itu.
`sesi.dart` menyebut "Login belum dibangun (§5.14 semantik sesi/step-up)".

**Layar login dibangun standalone** (widget + uji, tanpa pemasangan rute),
karena `router.dart`/`router_test.dart` dibekukan lintas tim untuk sesi ini.
Perlu keputusan: `/login` masuk ke peta §4.2 sebagai layar pra-nav, atau
layar ini digantung di tempat lain yang didaftarkan dokumen.

### B22. Copy layar login tidak ada di ux.md §10 (ditemukan Fase 4c)

ux.md §10 adalah daftar kanonik copy; tidak ada satu kalimat pun untuk layar
login yang bisa dikutip (judul layar, label dua field, tombol masuk, pesan
wajib diisi, pesan kredensial salah, pesan galat transport). Dokumentasinya
juga tidak tersedia di lingkungan kerja ini.

Semua string layar login ditulis `<COPY BELUM ADA: …>` (pola
`docs/prompts/layar-baru.md`) dan didaftarkan sebagai celah ini — bukan
dikarang. Satu-satunya "copy" yang tidak placeholder adalah tooltip ikon
tampil/sembunyikan sandi, yang mengikuti pola ux.md §5 yang sudah teruji di
kode ("Tampilkan {label}" / "Sembunyikan {label}", seperti `KlapperMaskedField`).
Galat transport ikut pola B7: kalimat transport belum ada di §8.3.

### B23. Lockout & sesi 30 menit tidak dibangun (ditemukan Fase 4c)

PRD dirujuk lewat FR-AUTH-04 (lockout akun) dan FR-AUTH-10 (sesi berakhir
setelah idle 30 menit — B7 sudah menyebut 401 sesi berakhir), tetapi aturannya
tidak ada di dokumen yang bisa dibaca (ux.md §5.14 juga tidak tersedia).

Guard mock login hanya menegakkan yang tertulis: kredensial cocok / tidak
cocok. Lockout, percobaan maksimal, dan sesi 30 menit sengaja TIDAK dibuat —
membangunnya berarti memilih angka dan perilaku yang belum diputuskan pemilik.
Tanpa keputusan ini, "galat login" hanya dua: kredensial salah dan kegagalan
transport.

### B24. Empat keadaan ux.md §14 tidak semuanya berlaku untuk form login

§14 mensyaratkan rangka/kosong/galat/data. Layar login bukan daftar: tidak ada
"kosong" yang bermakna (form kosong = keadaan awalnya sendiri), dan "muat"
bukan rangka karena tidak ada data yang dibaca — hanya pengiriman.

Yang dibangun: "muat" = tombol `KlapperButton.busy` (submit ganda tertahan,
diuji); "galat" terbagi dua — kredensial salah → toast galat (pola guard,
B18) dan kegagalan transport → `KlapperErrorState` + "Coba ulang" (yang
mengembalikan form dengan nilai lama); "data" = form itu sendiri. Perlu
keputusan: apakah pengecualian ini diterima, atau §14 mewajibkan rangka/kosong
untuk form juga.

---

## C · Apakah AI bisa mengeksekusi dari dokumen ini?

**Sebagian besar ya, dan itu kabar baik.** Bagian yang terukur (heks warna,
rasio kontras, radius, ketebalan border, target sentuh 48dp, breakpoint)
dihasilkan identik tanpa negosiasi — audit kontras kami lolos tanpa satu pun
penyesuaian.

Bagian yang menyimpang, dan sebabnya selalu sama: **dokumen menyebut hasil CSS,
bukan resep Flutter.**

| Simpul | Penyebab |
| --- | --- |
| Berat 650 | nilai CSS, bukan `FontWeight` |
| Overline kapital | `text-transform`, tidak ada di `TextStyle` |
| Bayangan `0 16px 40px −16px` | sintaks CSS box-shadow, bukan `elevation` |
| Glyph ● ✓ ⊘ ✝  | font web fallback, tidak dipetakan ke font aset |
| Floor 12 vs 11,5 | dua aturan dalam satu dokumen |

Rekomendasi: tambah satu subbagian **§10.1 "Nilai CSS → resep Flutter"** yang
memetakan tiap bentuk CSS ke konstruk Flutter-nya. Sekali ditulis, hilangkan
lima kelas penyimpangan sekaligus.

Bagian yang benar-benar **tidak bisa** dieksekusi AI bukan soal gaya tapi soal
isi yang belum ada: tabel transisi (B1), jumlah tab mobile (B3), aturan badge
timeline (B2). Dokumen Anda kuat di kulit, belum lengkap di kerangka.

---

## D · Catatan proses untuk Fase 1

1. **Golden test di `flutter test` memakai font kotak.** Teks tidak terbaca di
   `test/goldens/*.png` — geometri, warna, border, spasi tervalidasi, tipografi
   tidak. Screenshot workflow yang direncanakan (§ "Hari ke-1 Minggu 4")
   **memerlukan device atau desktop target**, bukan `flutter test`.
2. **Lint anti-hardcode (§1 Minggu 1) akan menangkap lebih dari warna.** Pilot
   ini menemukan `fontWeight: FontWeight.w650` dan `letterSpacing` sebagai nilai
   yang juga harus lewat token. Perluas daftar larangan.
3. **`KlapperStatusMap` bukan komponen, dia jembatan domain→visual.** Sebaiknya
   resmi masuk `design_system/` di Fase 1, karena sepuluh status dipakai ulang
   di hampir semua layar.
4. **Mock repository kami menaruh toggle "keadaan uji" di app bar layar.**
   Berguna untuk pilot; harus pindah ke harness debug tersendiri sebelum
   produksi, agar tidak ikut ter-render di layar pengguna.

---

## E · Ringkasan keputusan yang kami ambil atas nama dokumen

| # | Keputusan pilot | Kalau salah, ubah di |
| --- | --- | --- |
| A1 | 650 lewat `FontVariation('wght', 650)`, fallback w700 | DESIGN.md §3 / §10 |
| A2 | overline 12px, ls 0,84 | DESIGN.md §3 |
| A4 | tripel badge per level (tabel di atas) | DESIGN.md §5 |
| A5 | glyph dekoratif + `ExcludeSemantics` | DESIGN.md §3 + §5 |
| A6 | ≥480dp → dialog tengah | DESIGN.md §7 vs §11 |
| A7 | cap konten 1040 hanya ≥1024 | DESIGN.md §11 |
| A8 | `BoxShadow` literal, bukan `elevation` | DESIGN.md §4 |
| B5 | reveal per field, 1 entri audit | ux.md §7.4 |
| B10 | header tetap status efektif | ux.md §5.9 |
| pilot | 2 tab, wali folded | ux.md §4.3 + §12.3 |
| 2e | "Akun" §12 dipetakan ke `/pengaturan`; rute non-tujuan dibuka tanpa baris nav; rute tanpa layar → placeholder berrujukan | ux.md §4.2 + §12 (lihat B15) |
| 4a | `/siswa` = **daftar** tempat pencarian menempel, bukan halaman hasil; barisnya persis transformasi tabel→daftar (NIS mono + Nama (+alias) / rombel + badge, terverifikasi jadi ikon trailing); NISN tidak ditampilkan karena ia kolom yang dicari, bukan yang didaftar; hint field search dikosongkan | ux.md §4.2 + §6.2 + §5.11, DESIGN.md §11 (lihat B16, B17) |
| 4b | kartu keputusan = satu butir antrean: pengajuan tunggal atau seluruh kelompok pada satu SK; isi kartu diambil dari field yang didaftar alurnya (§5.9 alasan/tanggal efektif/nomor dokumen; §5.4 angkatan/jalur; §6.6 nomor SK + tanggal + jumlah event) **plus identitas siswa**, karena §6.6 tidak mendaftar kolom kartunya sendiri; kenaikan kelas massal ikut bagian "Event status/mutasi" karena §6.6 hanya mendaftar dua bagian; menolak membuka kolom catatan di kartu yang sama, tombol terkunci sampai terisi; peran tanpa hak tidak melihat aksi | ux.md §6.6 + §5.5 + §12 + §4.1, DESIGN.md §6 (lihat B18, B19, B20) |
| 4c | login: layar standalone tanpa rute (B21); semua copy placeholder `<COPY BELUM ADA: …>` (B22); mock guard cocok/tidak cocok saja — lockout & sesi 30 menit tidak dibangun (B23, FR-AUTH-04/10); komponen `KlapperPasswordField` baru, golden menyusul (A11); galat = toast kredensial / halaman galat transport (B24) | ux.md §4.2 + §10 + §14, DESIGN.md §6 + §11, PRD FR-AUTH-04/FR-AUTH-10 (lihat B21–B24) |

# Screenshot workflow (Fase 3, belum bisa dijalankan di mesin ini)

Rencana awal (`plan.md` Fase 1/3) menyimpan screenshot galeri komponen dan
layar pilot di `docs/references/`, tiga breakpoint × dua theme. Hari ini
**tidak ada satu pun screenshot di sana, dan itu bukan kelalaian yang bisa
ditambal dengan `flutter test`.**

## Kenapa `flutter test` tidak menghasilkan screenshot yang sah

Golden test di repo ini (`test/goldens/*.png`) dirender dengan **font kotak
(ahem)**: teks di sana tidak terbaca, dan tidak ada yang salah dengan itu —
geometri, warna, border, dan spasi memang yang diuji. Tapi screenshot untuk
menilai *tampilan* menuntut target yang memuat Inter/DM Sans/JetBrains Mono
dari `assets/fonts/`. Sampai font bundel masuk ke renderer, setiap
"verifikasi visual" yang dihasilkan `flutter test` adalah verifikasi rangka.

Ini celah yang sama dengan **B12**, dan sampai B12 diputuskan, satu-satunya
bukti tipografi yang jujur datang dari device/desktop target.

## Yang terverifikasi di mesin ini (2026-11-06)

| Hal | Status |
| --- | --- |
| `flutter build apk --debug` | berhasil — artefak APK nyata |
| Device terpasang | tidak ada; `flutter devices` hanya mendaftar Linux desktop |
| Target Linux | tidak bisa dijalankan: proyek tidak punya scaffolding `linux/` (`flutter build linux` menolak dengan "No Linux desktop project configured") |
| `docs/references/*.png` | tidak ada — belum pernah dirender dari target nyata |

Menambah scaffolding `linux/` (`flutter create --platforms=linux .`) adalah
jalan terdekat di mesin ini dan itu **keputusan pemilik**, bukan langkah
rutin: ia mengubah scaffolding proyek, dan `docs/definition-of-done.md` §E
menyebutnya secara eksplisit. Kalau Anda menyetujui, langkahnya:

## Prosedur ketika sudah ada target

```bash
# 0. target: android device (adb devices) atau linux (setelah scaffolding)
flutter devices

# 1. jalankan dalam mode dev, aplikasi terbuka pada pilot Detail Siswa
flutter run -d <device>

# 2. untuk tiap kombinasi, atur lalu tangkap:
#    breakpoint  → ubah lebar jendela (390 / 700 / 1000 dp) atau putar device
#    theme       → toggle sistem terang/gelap
#    skala teks  → 1,0 / 1,3 / 2,0 (setting aksesibilitas device)
# 3. simpan dengan nama yang menyebut ketiganya:
#    docs/references/<layar>-<lebar>dp-<theme>-<skala>.png
```

Galeri komponen (`lib/gallery/`) adalah sumber spesimen yang sama dipakai
golden, a11y, dan uji teks — jadi screenshot galeri otomatis menutupi semua
varian yang sudah diuji mesin, dan sisanya (font, ligatur, rastering ikon)
yang tidak.

## Definition of done untuk file ini

Workflow ini selesai kalau `docs/references/` berisi screenshot yang bisa
ditunjuk orang dan dikatakan: "ini yang benar-benar dilihat pengguna".
Sampai itu ada, kalimat yang benar di laporan adalah "belum diverifikasi
secara visual", bukan "lulus QA".

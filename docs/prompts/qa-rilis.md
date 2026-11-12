# QA rilis — jalan penuh sebelum menyebut sesuatu selesai

```
Jalankan QA untuk <nama layar/komponen> dan laporkan apa yang TIDAK terbukti,
bukan hanya apa yang hijau.

1. Gerbang: bash tool/verify.sh
   (custom_lint → flutter analyze, gagal termasuk info → flutter test)

2. Yang diukur mesin, dan apa yang sebenarnya diukur:
   - test/palette_test.dart — pasangan kontras WCAG. Kalau Anda menambah
     warna/pasangan teks baru, pasangnya harus ikut daftar ini.
   - test/a11y_audit_test.dart — RenderBox.size target sentuh dan
     SemanticsData tooltip/ikon. Ini mengukur hasil layout, bukan parameter.
   - test/text_scale_test.dart — 1,3× dan 2,0×; memangkas hal yang utuh di
     1,0× adalah gagal, kecuali terdaftar di _pangkasDarurat dengan alasan,
     dan entri yang tidak lagi terpakai juga membuat test gagal.
   - test/golden_*_test.dart — tiga breakpoint × dua theme.
   - test/models_equality_test.dart + models_roundtrip_test.dart — pengganti
     codegen: field yang lupa masuk ==/hashCode, kunci JSON salah ketik.
   - test/router_test.dart — peta rute terpasang == salinan ux.md §4.2.
   - test/data_lapisan_test.dart — aturan §/AC di repository (bukan di widget):
     AC-03, §5.9, §5.5/AC-22, §6.6, §5.12, §6.7, AC-69.

3. Yang TIDAK terbukti di lingkungan ini — tulis apa adanya:
   - golden dirender font kotak: tipografi tidak terverifikasi (B12).
   - screenshot workflow butuh target nyata. Yang ada hari ini hanya
     `android/` (APK debug ter-build) tanpa device terpasang; `flutter
     devices` mendaftar Linux, tapi proyek ini tidak punya scaffolding
     `linux/`, jadi target itu tidak bisa dijalankan. Artinya tidak ada
     bukti visual dari layar sungguhan — jangan mengaku melihat sesuatu yang
     tidak dirender.
   - tidak ada backend: aturan yang bergantung data nyata (konflik SK,
     snapshot) baru diuji terhadap fixture.

4. Sebutan angka yang jujur: jumlah test sebelum/sesudah, dan apa yang
   membuat selisih itu.
```

## Kenapa pembatasan ini ada

Angka hijau bukan arti. Test per-komponen pernah lolos sambil membawa tombol
40dp karena yang diassert adalah token `touchTarget`, bukan kotaknya; dan
keadaan galat pernah "teruji" di `testWidgets` sambil tidak pernah teruji di
aplikasi sungguhan, karena waktu palsu `pumpAndSettle` membakar backoff retry
Riverpod dalam beberapa frame. Daftar di atas menuliskan **apa yang masing-masing
testReally ukur**, supaya klaim selesai bisa dibaca, bukan dipercaya.

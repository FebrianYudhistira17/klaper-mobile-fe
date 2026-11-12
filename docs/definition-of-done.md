# Definition of done — yang harus bisa Anda centang sendiri

Setiap butir punya **bukti**, bukan opini. Kalau bukti tidak ada dan tidak ada
alasan tertulis, butir itu belum selesai.

## A · Untuk semua perubahan kode

- [ ] `bash tool/verify.sh` hijau. Ini termasuk `custom_lint` (analyzier biasa
      tidak memuat plugin, jadi jalan `flutter analyze` seorang diri **bukan**
      bukti), `flutter analyze` tanpa `info` sama sekali, dan seluruh test.
- [ ] Tidak ada string UI baru yang di luar ux.md §10/§15. Kalau kalimat yang
      dibutuhkan belum ada: daftarkan sebagai B-item, jangan tulis sendiri.
- [ ] Setiap aturan yang ditegakkan kode menyebut § atau AC-nya di dekat
      penegaknya (komentar), bukan di pesan commit.
- [ ] Nilai visual lewat token (`KlapperSpacing`, `KlapperPalette`,
      `KlapperTypography`, `KlapperRadii`, `KlapperBorders`). Hijau-nya
      `custom_lint` = buktinya.
- [ ] `plan.md` diperbarui: status fase di header, jumlah test, dan baris
      tabel timeline. Satu tempat, bukan dua.
- [ ] Kalau Anda menemukan celah dokumen: masuk ke `docs/pilot-audit.md`
      (bagian A = sudah diputuskan dan diimplementasikan; bagian B = butuh
      keputusan pemilik) dan, kalau itu keputusan, satu baris di tabel bagian E.

## B · Untuk layar baru

- [ ] Rutenya ada di peta ux.md §4.2 — tidak ada rute karangan.
      `test/router_test.dart` membandingkan pohon rute terpasang dengan salinan
      daftar §4.2; test itu hijau = buktinya.
- [ ] Empat keadaan ux.md §14 dirender dan diuji: rangka, kosong, galat, data.
      Keadaan `muat` diuji di level widget (`tester.pump()`), bukan di
      `ProviderContainer` — `muatTahan` sengaja tidak pernah selesai.
- [ ] Data dibaca lewat provider; layar tidak menyentuh repository.
      `lib/app/repositories.dart` tetap satu-satunya yang tahu datanya buatan.
- [ ] tepat satu heading `h1` per layar; `Section heading` = `h2`
      (DESIGN.md §3, ux.md §14).
- [ ] Label semantik: badge = `[label] — [konteks]`, ikon-tombol =
      kata kerja + objek (`Tampilkan NIK`, bukan ikon mata); glyph dekoratif
      dibungkus `ExcludeSemantics`.
- [ ] Hasil 1,3× dan 2,0× tidak memangkas yang utuh di 1,0×. Kalau terpaksa
      memangkas, entri ada di `_pangkasDarurat` `test/text_scale_test.dart`
      dengan alasannya — dan test gagal kalau entri itu tidak terpakai.
- [ ] Golden untuk tiga breakpoint × dua theme, atau catatan eksplisit kenapa
      belum (dan apa yang menahan: mis. B12 soal font).
- [ ] Keadaan empty/galat memakai `KlapperEmptyState` / `KlapperErrorState`,
      bukan `Column` karangan.

## C · Untuk komponen design system baru

- [ ] Masuk `lib/gallery/klapper_gallery_cases.dart` dengan semua variannya —
      daftar itu adalah satu sumber untuk golden, audit a11y, dan uji teks, jadi
      "ikut galeri" otomatis berarti "ikut semua QA".
- [ ] Baseline golden diregenerasi dan **dibaca matanya**:
      `flutter test --update-goldens test/golden_components_test.dart`,
      lalu buka PNG-nya. Geometri boleh benar sementara tipografi salah, dan
      tidak ada test yang menangkap itu di `flutter test` (font kotak — B12).
- [ ] Target sentuh yang benar-benar bisa diketuk ≥ 48dp diukur lewat
      `test/a11y_audit_test.dart` (`RenderBox.size`), bukan lewat token.
- [ ] `SemanticsData` tooltip/ikon diperiksa (audit yang sama).

## D · Untuk perbaikan celah dokumen

- [ ] Kutipan bagian dokumen yang relevan ada di laporan (nomor § + satu
      kalimat), supaya pembaca lain tidak perlu membuka dua file.
- [ ] Kalau dua bagian dokumen saling meniadakan: sebutkan keduanya dan mana
      yang dipilih — jangan diam-diam menghapus satu.
- [ ] Ada test yang gagal kalau keputusan itu dicabut. Tanpa test, "sudah
      diputuskan" hanya bertahan sampai sesi berikutnya.

## E · Yang secara eksplisit bukan bagian dari done

- Menambah rute/layar/tujuan nav yang tidak ada di dokumen.
- Menebak tabel transisi status (B1), jumlah tab mobile (B3), atau skema kolom
  yang belum didaftar (B13/B14).
- Mempercantik angka kontras, radius, atau spacing "sedikit" di luar token.
- Mengaktifkan platform baru (linux/ios/web) tanpa diminta — itu mengubah
  scaffolding proyek, bukan kode fitur.

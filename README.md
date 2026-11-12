# klapper_mobile

Klien Mobile Klapper Siswa — SMKN 2 Singosari. Baca data siswa + alur
persetujuan. Roadmap proyek ada di `../plan.md`; spesifikasi desain ada di
`../referensi-design/DESIGN.md` dan `ux.md`.

Status: Fase 0 (pilot layar Detail Siswa) dan Fase 1 Minggu 1 (token layer +
penegakan) selesai. Minggu 2–3 menunggu keputusan dokumen yang masih terbuka.

## Struktur

```
lib/
├── design_system/
│   ├── tokens/       palette, typography, spacing, radii, elevation,
│   │                 motion, responsive, privacy, theme
│   ├── components/   9 komponen pilot — hanya membaca token
│   └── patterns/     batas konten per breakpoint
├── features/siswa/   layar Detail Siswa + repository fixture lokal
└── main.dart
packages/klapper_lints/   plugin custom_lint: aturan anti-desain-bocor
test/                     kontras WCAG, hex §2, widget, golden, responsive
```

## Aturan besi

Komponen tidak boleh memuat nilai desain. Warna, ukuran, radius, durasi, dan
tipografi diambil dari `KlapperPalette` / `KlapperTypography` /
`KlapperSpacing` / `KlapperRadii` / `KlapperElevation` / `KlapperMotion` /
`KlapperResponsive`. Detail aturan dan scope per file:
`docs/design-lints.md`.

## Gerbang verifikasi

```bash
bash tool/verify.sh
```

Menjalankan `dart run custom_lint` → `flutter analyze` → `flutter test` dan
berhenti pada kegagalan pertama. `flutter analyze` seorang diri **tidak**
cukup: Flutter 3.38 tidak memuat plugin analyzer saat analyze, jadi warna
hardcoded bisa lolos sambil analyzer tetap hijau.

Prasyarat: Flutter 3.38.x / Dart 3.10.x (`flutter --version`), lalu
`flutter pub get`.

## Menjalankan di perangkat

```bash
flutter devices          # daftar target yang tersedia
flutter run -d <device>  # butuh perangkat Android atau desktop dengan toolchain
```

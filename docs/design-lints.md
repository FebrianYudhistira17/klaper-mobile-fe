# Penegakan desain (Fase 1 · Minggu 1)

Definisi selesai Fase 1: **"jika Anda menulis `Color(0xFF...)` di widget mana
pun, analyzer harus gagal."** Flutter tidak punya lint untuk itu — `magic_number`
tidak ada lagi di Dart 3.10, dan tidak ada aturan bawaan untuk warna/gradien.
Maka ditegakkan lewat plugin analyzer sendiri.

## Menjalankan

```bash
dart run custom_lint     # gagal (exit 1) kalau desain bocor ke widget
flutter analyze          # set flutter_lints + aturan tambahan
bash tool/verify.sh      # tiga gerbang di atas, sekali jalan, berhenti di kegagalan pertama
```

`flutter analyze` **tidak** menjalankan plugin custom_lint — keduanya harus
dipanggil. Sudah diverifikasi: menaruh `Color(0xFF123456)` di sebuah komponen
membuat `dart run custom_lint` exit 1 sementara `flutter analyze` dan
`dart analyze` tetap bilang "No issues found!". `tool/verify.sh` adalah gerbang
CI yang sebenarnya.

## Aturan

`packages/klapper_lints/lib/klapper_lints.dart`, semuanya severity ERROR:

| Kode | Melarang | Dasar |
| --- | --- | --- |
| `klapper_no_raw_color` | `Color(0x…)`, `Color.fromARGB`, `Colors.<nama>` (kecuali `transparent`), `withOpacity`/`withValues`/`withAlpha` di luar token | §2, aturan besi |
| `klapper_no_gradient_or_glass` | `LinearGradient`, `RadialGradient`, `SweepGradient`, `ui.Gradient.*`, `BackdropFilter` | §1.4, §13 |
| `klapper_no_inline_shadow` | `BoxShadow(` di luar token — bayangan hanya sheet/modal via `KlapperElevation` | §4 |
| `klapper_no_hardcoded_design_value` | angka anonim pada parameter desain (`fontSize`, `letterSpacing`, `width`, `height`, `size`, `radius`, `elevation`, `blurRadius`, `spacing`, `milliseconds`, …) di file widget | §3, §4, §11 |

## Ruang lingkup per aturan

- Tiga aturan pertama berlaku untuk **semua** `lib/**` kecuali
  `lib/design_system/tokens/`.
- `klapper_no_hardcoded_design_value` hanya untuk **file widget**:
  `design_system/components/`, `design_system/patterns/`, `**/screens/`,
  `main.dart`. Data/model/fixture memang boleh memuat angka (NIS, NIK,
  tahun ajaran) — itu isi, bukan gaya.
- `0` dan `1` dikecualikan: keduanya bukan nilai desain, tidak ada token untuk
  itu (`SizedBox(height: 0)`, `opacity ? 1 : x`).

## Token

Satu-satunya tempat nilai mentah: `lib/design_system/tokens/` —
`palette.dart`, `typography.dart`, `spacing.dart`, `radii.dart`,
`elevation.dart`, `motion.dart`, `responsive.dart`, `privacy.dart`,
`theme.dart`.

Yang **tidak** dispesifikasi DESIGN.md tapi tetap dibuat token, dengan alasan
tertulis di file masing-masing: `skeletonCycle`, `toast`, `tooltipWait`
(`motion.dart`); `badgeGap`, `micro`, `iconControl`, `spinnerStroke`, geometri
skeleton (`spacing.dart`); `press`, `softFill`/`softBorder`/`struckBorder`,
`grabHandle`, `disabledOpacity` (`palette.dart`). Ini temuan pilot A4/A9 —
dokumen menyebut hasil, bukan angka.

## Catatan pengembangan plugin

- Entri konfigurasi harus `analyzer: plugins: [custom_lint]` — `plugins:` di
  akar `analysis_options.yaml` diabaikan diam-diam dan hasilnya "No issues
  found!" palsu.
- custom_lint membangun klien sementara yang mengimpor
  `package:<plugin>/<plugin>.dart` dan memanggil `createPlugin()` — nama file
  entry point tidak bisa diubah.
- Severity diset di dalam plugin (`DiagnosticSeverity.ERROR`), bukan lewat
  `analyzer: errors:` — memetakan kode custom_lint di sana memunculkan
  `unrecognized_error_code` pada `flutter analyze`.

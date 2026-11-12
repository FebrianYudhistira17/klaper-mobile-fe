# Komponen design system baru / diperbaiki

```
Tambahkan/perbaiki komponen <nama> di lib/design_system/components/.

Baca dulu:
1. DESIGN.md §<nomor bagian komponen> — bentuk, bukan rasa
2. DESIGN.md §2 (palet), §3 (tipografi), §4 (permukaan/bayangan), §13 checklist
3. CONTRIBUTING.md §"Aturan yang ditegakkan mesin"
4. Satu komponen tetangga yang paling mirip, sebagai contoh struktur file

Aturan kerja:
- Semua nilai lewat token. Angka desain literal akan ditolak custom_lint —
  jangan lawankan lint dengan pengecualian; tambahkan tokennya di file token
  yang tepat dan catat di jawaban kalau token itu memang baru.
- Bayangan memakai BoxShadow literal dari palet, bukan ThemeData.elevation
  (pilot-audit A8).
- Glyph/ikon dekoratif: ExcludeSemantics; makna tidak pernah dibawa glyph
  saja (pilot-audit A5).
- Varaian yang dispesifikasikan dokumen (level badge, keadaan fokus, tema
  terang/gelap) harus ada semuanya, termasuk yang jelek.

Keluaran:
- lib/design_system/components/<nama>.dart (+ token baru bila perlu)
- varian masuk lib/gallery/klapper_gallery_cases.dart
- flutter test --update-goldens test/golden_components_test.dart, lalu
  BUKA PNG-nya dan sebutkan apa yang Anda lihat di sana
- test/patterns_test.dart / test/design_system_test.dart disesuaikan
- bash tool/verify.sh hijau

Jujur soal batas alat: golden di `flutter test` dirender dengan font kotak
(B12). Geometri, warna, border, spasi terverifikasi; tipografi tidak. Kalau
yang Anda ubah tipografi, katakan bahwa golden tidak membuktikannya.
```

## Kenapa pembatasan ini ada

Komponen adalah tempat "sedikit melenceng" menjadi 22 layar yang melenceng.
Golden + galeri ada supaya melenceng itu terlihat oleh mesin, bukan oleh
pendapat. Dan karena golden buta tipografi, pernyataan jujur bahwa ia buta
adalah bagian dari selesai, bukan catatan kaki.

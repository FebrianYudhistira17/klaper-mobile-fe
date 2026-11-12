# Re-sinkron kode setelah dokumen desain direvisi

Ini pekerjaan yang paling sering terjadi di proyek ini: `DESIGN.md` atau
`ux.md` direvisi, dan kode tertinggal satu edisi.

```
Ada revisi di <DESIGN.md|ux.md> bagian <§ ...>. Sesuaikan kode, lalu lanjut
roadmap di ../plan.md.

Langkah 1 — cari jarak, bukan baca ulang:
- bandingkan angka/aturan yang berubah di dokumen terhadap implementasinya:
  token (lib/design_system/tokens/), komponen (lib/design_system/components/),
  pola (lib/design_system/patterns/), layar, dan test.
- mulai dari yang paling terukur: heks warna, px, rasio, nama keadaan,
  nomor rute, nama tujuan nav, copy §10.

Langkah 2 — putuskan arah tiap jarak:
- dokumen salah/tidak bisa dieksekusi di Flutter? → pilot-audit bagian A
  (dengan resep Flutter-nya), kode mengikuti tafsir yang dicatat.
- dokumen tidak menjawab? → bagian B, kode selektif mungkin, jangan mengarang.
- kode yang tertinggal? → betulkan kodenya.

Langkah 3 — ubah, dan buktikan:
- setiap jarak yang ditutup disebut di jawaban: § lama → § baru → file → test.
- test yang mengunci nilai lama ikut diubah; kalau sebuah test dilonggarkan,
  sebutkan apa yang dulu ditegakkannya dan apa yang sekarang ditegakkan.
- regenerasi golden bila geometri/warna berubah; baseline lama tidak berguna
  kalau spesifikasinya berubah.
- bash tool/verify.sh hijau.

Batas: jangan ikut "merapikan" hal yang tidak disentuh revisi. `dart format`
hanya pada file yang Anda ubah — menyapu seluruh lib/ pernah mengubah 41 file
dan memunculkan 10 info analyze baru yang bukan bagian tugas.
```

## Kenapa pembatasan ini ada

Revisi dokumen hampir selalu menyingkap dua hal sekaligus: kode yang ketinggalan
**dan** kalimat dokumen yang ternyata tidak bisa dieksekusi. Kalau keduanya
diperbaiki diam-diam dalam satu diff, tidak ada yang bisa membedakan "kode salah"
dari "dokumen salah" — dan itu persis informasi yang hilang ketika Fase 4
membutuhkan jawabannya.

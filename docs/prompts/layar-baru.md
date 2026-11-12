# Layar baru dari satu bagian dokumen

```
Buatkan layar <nama layar> untuk rute <path dari peta ux.md §4.2>.

Baca dulu, dan kutip nomornya di jawaban Anda:
1. ux.md <<§ mis. 5.5>> (alur + aturan bisnis)
2. ux.md §10 (copy yang boleh dipakai)
3. DESIGN.md §5 (badge/komponen) dan §11 (breakpoint)
4. CONTRIBUTING.md §"Cara menambah layar"
5. docs/pilot-audit.md bagian B — jangan putuskan apa pun yang ada di sana

Aturan kerja:
- Rute harus sudah ada di peta §4.2. Kalau belum ada, berhenti dan laporkan.
- Data hanya lewat provider di lib/features/<domain>/data/*_providers.dart.
- Empat keadaan ux.md §14 harus nyata dan teruji, termasuk galat yang
  menyebut sebab + "Coba ulang".
- Copy: pakai kalimat dokumen. Kalau kalimat yang Anda butuhkan tidak ada di
  §10, tulis <COPY BELUM ADA: ...> dan lanjutkan — jangan ditulis sendiri.
- Aturan yang tidak bisa Anda tegakkan karena tabelnya belum ada (mis. B1
  untuk transisi status): jangan ditebak, jangan dibuat-buat; tulis guards
  yang hanya menegakkan yang tertulis dan catat sisanya.

Keluaran:
- lib/features/<domain>/screens/<layar>.dart (+ provider bila perlu)
- test/<layar>_test.dart — satu uji per keadaan, dan satu uji per aturan §/AC
- perubahan test/router_test.dart hanya kalau rute benar-benar berubah
- bash tool/verify.sh hijau, dan jumlah test dilaporkan apa adanya

Sebelum selesai, centang docs/definition-of-done.md bagian A dan B, dan
tempel daftar yang Anda tinggalkan beserta alasannya.
```

## Kenapa pembatasan ini ada

Sesi yang mulai dari widget selalu menemukan tiga hal yang sama: copy yang
dikarang, keadaan galat yang tidak pernah diuji, dan aturan bisnis yang ditebak.
Ketiganya lolos compile. Yang menangkapnya hanya urutan baca di atas dan
`test/<layar>_test.dart`.

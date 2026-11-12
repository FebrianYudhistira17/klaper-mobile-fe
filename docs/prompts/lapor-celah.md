# Lapor celah dokumen → catatan A atau B

Celah dokumen adalah artefak proyek ini, bukan sisa pekerjaan. Yang tidak
dilaporkan akan diputuskan ulang oleh sesi berikutnya, biasanya dengan cara
yang berbeda.

```
Temuan: <apa yang berhenti karena dokumen tidak menjawab>.

Isi laporan (docs/pilot-audit.md), lengkap dengan:
- nomor § yang dibaca, dan kalimat pendek yang dikutip
- apa yang TIDAK ada di sana (kalau dua § saling meniadakan, sebut keduanya)
- apa yang dikerjakan kode hari ini, dan bentuk selektifnya kalau jawabannya
  belum ada (mis. `String` alih-alih enum yang mengarang himpunan)
- apa yang menahan: fase/layar mana yang tidak bisa dibangun tanpa keputusan

Pilih tempatnya:
- bagian A → kami sudah putuskan dan implementasikan. Perlu: nilai yang
  dipakai, kenapa bentuk Flutter-nya begitu, dan § mana yang harus mencatat.
- bagian B → butuh keputusan pemilik. Perlu: opsi yang sah lebih dari satu,
  dan konsekuensi masing-masing. Jangan ditaruh di A hanya supaya selesai.
- Kalau keputusan A menyangkut nilai visual, tambah satu baris di tabel
  bagian E ("keputusan pilot | kalau salah, ubah di ...").

Lalu:
- tulis test yang gagal kalau keputusan itu dicabut. Tanpa test, "sudah
  diputuskan" hanya bertahan sampai sesi berikutnya.
- jangan menghapus § dokumen atau mengubahnya tanpa diminta; dokumen punya
  pemilik, dan tugas kita hanya melaporkan jaraknya terhadap kode.
```

## Kenapa pembatasan ini ada

Sebagian besar penyimpangan di proyek ini bukan salah baca, tapi dokumen yang
memang diam: tabel transisi status belum ada, subfield alamat tidak pernah
didaftar, tujuh tab tidak pernah dijelaskan muat di mana. Menyembunyikan
keheningan itu di dalam kode membuat produk terlihat selesai sementara
kerangkanya masih tebakan.

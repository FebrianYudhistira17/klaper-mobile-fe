/// Kebijakan ulang bacaan untuk seluruh aplikasi.
///
/// Riverpod 3 mencoba ulang provider yang gagal secara senyap — default
/// `ProviderContainer.defaultRetry` sampai 10x dengan backoff 200 ms…6,4 s —
/// dan selama percobaan berjalan state-nya `AsyncLoading`, bukan
/// `AsyncError`. Dua-duanya bertentangan dengan dokumen:
///
/// - §8.3 ux.md: kegagalan dibaca ditampilkan dengan tombol "Coba ulang".
///   Yang memutuskan percobaan ulang adalah pengguna, bukan provider.
/// - AC-69: baca data sensitif tercatat satu entri. Ulang senyap mencetak
///   entri audit yang tidak diminta siapa pun.
///
/// Ditutup di satu tempat supaya tidak ada provider (atau uji) yang diam-diam
/// mewarisi perilaku ulang ketika repository mock diganti API nyata.
Duration? kebijakanUlang(int retryCount, Object error) => null;

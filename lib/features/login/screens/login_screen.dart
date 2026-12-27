import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/components/klapper_button.dart';
import '../../../design_system/components/klapper_error_state.dart';
import '../../../design_system/components/klapper_input.dart';
import '../../../design_system/components/klapper_password_field.dart';
import '../../../design_system/components/klapper_toast.dart';
import '../../../design_system/patterns/klapper_content_bounds.dart';
import '../../../design_system/patterns/klapper_headings.dart';
import '../../../design_system/tokens/spacing.dart';
import '../data/login_providers.dart';
import '../models/akun.dart';

/// Layar LOGIN — dibangun standalone karena `/login` belum ada di peta §4.2
/// (pilot-audit B21); rute dan perilaku pasca-masuk menyusul setelah keputusan
/// pemilik.
///
/// SEMUA string UI adalah placeholder `<COPY BELUM ADA: …>`: ux.md §10
/// (daftar kanonik copy) tidak bisa dibaca di lingkungan kerja ini, dan
/// menulis kalimat sendiri sama dengan mengarang copy (pilot-audit B22).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identitas = TextEditingController();
  final _kataSandi = TextEditingController();
  final _nodeIdentitas = FocusNode();
  final _nodeKataSandi = FocusNode();

  bool _mengirim = false;
  String? _galatIdentitas;
  String? _galatKataSandi;

  @override
  void dispose() {
    _identitas.dispose();
    _kataSandi.dispose();
    _nodeIdentitas.dispose();
    _nodeKataSandi.dispose();
    super.dispose();
  }

  void _ubahIdentitas(String _) {
    if (_galatIdentitas != null) setState(() => _galatIdentitas = null);
  }

  void _ubahKataSandi(String _) {
    if (_galatKataSandi != null) setState(() => _galatKataSandi = null);
  }

  /// Submit: validasi wajib-isi dulu (§8.1 pesan inline di bawah field), baru
  /// panggil provider. Aturan format lain tidak didaftar dokumen (B22), jadi
  /// tidak ditebak; ringkasan galat §8.1 tidak dipasang karena ambangnya
  /// ≥3 field dan form ini hanya dua field.
  Future<void> _kirim() async {
    final kosongIdentitas = _identitas.text.trim().isEmpty;
    final kosongKataSandi = _kataSandi.text.isEmpty;
    setState(() {
      _galatIdentitas = kosongIdentitas
          ? '<COPY BELUM ADA: kolom ini wajib diisi>'
          : null;
      _galatKataSandi = kosongKataSandi
          ? '<COPY BELUM ADA: kolom ini wajib diisi>'
          : null;
    });
    if (kosongIdentitas || kosongKataSandi) return;

    setState(() => _mengirim = true);
    try {
      await ref.read(loginAksiProvider.notifier).masuk(
        identitas: _identitas.text.trim(),
        kataSandi: _kataSandi.text,
      );
      if (!mounted) return;
      setState(() {
        _galatIdentitas = null;
        _galatKataSandi = null;
        _kataSandi.clear();
      });
    } on KredensialSalah {
      // Pasangan kredensial yang salah adalah kegagalan pada saat kirim, bukan
      // galat format field — pola guard → toast (antrean persetujuan, B18).
      if (!mounted) return;
      setState(() {
        _galatKataSandi = null;
        _kataSandi.clear();
      });
      showKlapperToast(
        context,
        '<COPY BELUM ADA: kredensial salah>',
        level: KlapperToastLevel.error,
      );
    } on LoginGagalDibaca {
            // Galat transport sudah tersimpan di provider sebagai AsyncError;
                  // build() menampilkan KlapperErrorState, jadi tidak dilempar lagi.
                      } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  /// Kembali ke form setelah kegagalan transport: refresh provider aksi
  /// (build-nya nol, bukan bacaan repository) supaya keadaan galat bersih —
  /// nilai yang sudah diketik tetap ada di controller.
  void _bacaUlang() => ref.invalidate(loginAksiProvider);

  @override
  Widget build(BuildContext context) {
    final aksi = ref.watch(loginAksiProvider);

    // Galat transport (ux.md §14): halaman galat menggantikan form. Galat
    // kredensial TIDAK lewat sini — ia ditangkap di [_kirim].
    if (aksi.hasError && aksi.error is! KredensialSalah) {
      return Scaffold(
        body: KlapperContentBounds(
          child: KlapperErrorState(
            headline: '<COPY BELUM ADA: login gagal dimuat>',
            // Kode teknis boleh tampil sebagai detail sekunder (§7.5),
            // bukan kalimat utama — pola antrean `500 READ_FAILED`.
            detail: '<COPY BELUM ADA: periksa koneksi>',
            statusCode: '500 LOGIN_FAILED',
            onRetry: _bacaUlang,
          ),
        ),
      );
    }

    return Scaffold(
      body: KlapperContentBounds(
        child: ListView(
          padding: const EdgeInsets.all(KlapperSpacing.screenPadding),
          children: [
            // Tepat satu h1 per layar (§3) — api pola KlapperPageHeading.
            const KlapperPageHeading(
              label: '<COPY BELUM ADA: judul layar login>',
            ),
            const SizedBox(height: KlapperSpacing.s24),
            KlapperInput(
              // Label field not yet in ux.md §10 (B22).
              label: '<COPY BELUM ADA: label field identitas>',
              controller: _identitas,
              focusNode: _nodeIdentitas,
              error: _galatIdentitas,
              enabled: !_mengirim,
              onChanged: _ubahIdentitas,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: KlapperSpacing.s12),
            KlapperPasswordField(
              label: '<COPY BELUM ADA: label kata sandi>',
              controller: _kataSandi,
              focusNode: _nodeKataSandi,
              error: _galatKataSandi,
              enabled: !_mengirim,
              onChanged: _ubahKataSandi,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _kirim(),
            ),
            const SizedBox(height: KlapperSpacing.s16),
            KlapperButton(
              label: '<COPY BELUM ADA: tombol masuk>',
              expanded: true,
              busy: _mengirim,
              onPressed: _kirim,
            ),
          ],
        ),
      ),
    );
  }
}
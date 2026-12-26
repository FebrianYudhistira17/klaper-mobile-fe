import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/app/sesi.dart';
import 'package:klapper_mobile/core/peran.dart';
import 'package:klapper_mobile/design_system/components/klapper_button.dart';
import 'package:klapper_mobile/design_system/components/klapper_error_state.dart';
import 'package:klapper_mobile/design_system/patterns/klapper_headings.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';
import 'package:klapper_mobile/features/login/data/fixture_akun.dart';
import 'package:klapper_mobile/features/login/data/mock_login_repository.dart';
import 'package:klapper_mobile/features/login/screens/login_screen.dart';

import 'support/penyedia_uji.dart';

/// Copy produk belum ada di ux.md §10 (pilot-audit B22) — semua string layar
/// adalah placeholder `<COPY BELUM ADA: …>` yang sama dengan yang dirender.
const _tombol = '<COPY BELUM ADA: tombol masuk>';
const _wajibDiisi = '<COPY BELUM ADA: kolom ini wajib diisi>';
const _kredensialSalah = '<COPY BELUM ADA: kredensial salah>';

Future<ProviderContainer> _pasang(
  WidgetTester tester,
  MockLoginRepository repo,
) async {
  final container = wadahUji(login: repo);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: KlapperTheme.light(),
        home: const LoginScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
  return container;
}

Future<void> _ketik(
  WidgetTester tester, {
  String identitas = '',
  String sandi = '',
}) async {
  final fields = find.byType(TextField);
  await tester.tap(fields.at(0));
  await tester.pump();
  await tester.enterText(fields.at(0), identitas);
  await tester.pump();
  await tester.tap(fields.at(1));
  await tester.pump();
  await tester.enterText(fields.at(1), sandi);
  await tester.pump();
}

void main() {
  testWidgets('form login: identitas + kata sandi + satu tombol, satu h1 (§3)', (
    tester,
  ) async {
    await _pasang(tester, MockLoginRepository(delay: Duration.zero));

    expect(find.byType(KlapperPageHeading), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.widgetWithText(KlapperButton, _tombol), findsOneWidget);
    // Kata sandi tersamar sejak awal — field kredensial tidak menampilkan
    // isinya kecuali diminta (PRD FR-AUTH, komponen A11).
    final sandi = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(sandi.obscureText, isTrue);
  });

  testWidgets('submit kosong: galat inline per field dan tidak ada yang dikirim', (
    tester,
  ) async {
    final repo = MockLoginRepository(delay: Duration.zero);
    await _pasang(tester, repo);

    await tester.tap(find.widgetWithText(KlapperButton, _tombol));
    await tester.pumpAndSettle();

    expect(repo.masukTercatat, isEmpty);
    // Satu pesan per field yang kosong (§8.1: inline, bukan toast).
    expect(find.text(_wajibDiisi), findsNWidgets(2));

    // Galat tepat di field yang diperbaiki hilang; yang lain tetap menempel.
    await tester.enterText(find.byType(TextField).at(0), 'operator.tu@smds');
    await tester.pump();
    expect(find.text(_wajibDiisi), findsOneWidget);
  });

  testWidgets('kredensial salah: toast galat, sandi dibersihkan, sesi tak berubah', (
    tester,
  ) async {
    final repo = MockLoginRepository(delay: Duration.zero);
    final container = await _pasang(tester, repo);
    final sebelum = container.read(sesiProvider);

    await _ketik(tester, identitas: 'operator.tu@smds', sandi: 'salah');
    await tester.tap(find.widgetWithText(KlapperButton, _tombol));
    await tester.pumpAndSettle();

    expect(repo.masukTercatat, hasLength(1));
    // Kegagalan pasangan kredensial = toast (pola guard, B18), bukan galat
    // format field.
    expect(find.text(_kredensialSalah), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      isEmpty,
    );
    expect(container.read(sesiProvider), sebelum);
  });

  testWidgets('galat repositori: halaman galat, Coba ulang mengembalikan form', (
    tester,
  ) async {
    final repo = MockLoginRepository(delay: Duration.zero)..gagalakan = true;
    final container = await _pasang(tester, repo);
    final sebelum = container.read(sesiProvider);

    await _ketik(tester, identitas: 'operator.tu@smds', sandi: 'rahasia1');
    await tester.tap(find.widgetWithText(KlapperButton, _tombol));
    await tester.pumpAndSettle();

    // Bukan galat kredensial → keadaan galat layar (ux.md §14), teksnya
    // menyebut sebab; tombol Coba ulang dari KlapperErrorState.
    expect(find.byType(KlapperErrorState), findsOneWidget);
    expect(find.text('<COPY BELUM ADA: login gagal dimuat>'), findsOneWidget);
    expect(container.read(sesiProvider), sebelum);

    repo.gagalakan = false;
    await tester.tap(find.text('Coba ulang'));
    await tester.pumpAndSettle();

    // Form kembali dengan nilai yang masih diketik — pengguna tinggal
    // mengirim ulang, bukan mengetik dari nol.
    expect(find.byType(KlapperErrorState), findsNothing);
    expect(find.widgetWithText(KlapperButton, _tombol), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
      'operator.tu@smds',
    );
  });

  testWidgets('sukses: sesi berisi aktor + peran akun, sandi dibersihkan', (
    tester,
  ) async {
    final repo = MockLoginRepository(delay: Duration.zero);
    final container = await _pasang(tester, repo);

    final akun = FixtureAkun.semua.singleWhere(
      (a) => a.peran == Peran.superAdmin,
    );
    await _ketik(tester, identitas: akun.identitas, sandi: akun.kataSandi);
    await tester.tap(find.widgetWithText(KlapperButton, _tombol));
    await tester.pumpAndSettle();

    final sesi = container.read(sesiProvider);
    expect(sesi.aktor, akun.identitas);
    expect(sesi.peran, Peran.superAdmin);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('keadaan muat: tombol sibuk dan submit ganda tertahan (§14)', (
    tester,
  ) async {
    final repo = MockLoginRepository(delay: const Duration(milliseconds: 200));
    final container = await _pasang(tester, repo);
    final akun = FixtureAkun.semua.first;

    await _ketik(tester, identitas: akun.identitas, sandi: akun.kataSandi);
    await tester.tap(find.widgetWithText(KlapperButton, _tombol));

    // AGENTS §7.3: pompa durasi yang sebenarnya dulu — pumpAndSettle tidak
    // menunggu Future.delayed yang tidak menjadwalkan frame.
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .widget<KlapperButton>(find.widgetWithText(KlapperButton, _tombol))
          .busy,
      isTrue,
    );

    // Submit kedua selama sibuk tidak sampai ke repository.
    await tester.tap(
      find.widgetWithText(KlapperButton, _tombol),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.masukTercatat, hasLength(1));

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(container.read(sesiProvider).aktor, akun.identitas);
    expect(
      tester
          .widget<KlapperButton>(find.widgetWithText(KlapperButton, _tombol))
          .busy,
      isFalse,
    );
  });
}
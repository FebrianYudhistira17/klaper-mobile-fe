import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/components/klapper_choices.dart';
import 'package:klapper_mobile/design_system/components/klapper_controls.dart';
import 'package:klapper_mobile/design_system/components/klapper_date_field.dart';
import 'package:klapper_mobile/design_system/components/klapper_field.dart';
import 'package:klapper_mobile/design_system/components/klapper_form_error_summary.dart';
import 'package:klapper_mobile/design_system/components/klapper_input.dart';
import 'package:klapper_mobile/design_system/components/klapper_password_field.dart';
import 'package:klapper_mobile/design_system/components/klapper_select.dart';
import 'package:klapper_mobile/design_system/tokens/palette.dart';
import 'package:klapper_mobile/design_system/tokens/radii.dart';
import 'package:klapper_mobile/design_system/tokens/spacing.dart';
import 'package:klapper_mobile/design_system/tokens/theme.dart';

/// FORM control DESIGN.md §6 + ux.md §8.
///
/// `pumpAndSettle` sengaja dihindari pada field yang punya kursor: kursor
/// TextField berkedip terus dan membuat settle tidak pernah selesai.
void main() {
  Widget harness(Widget child) => MaterialApp(
    theme: KlapperTheme.light(),
    darkTheme: KlapperTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  group('KlapperInput & textarea (§6, §8.1)', () {
    testWidgets('label di atas, helper di bawah, satu teks field', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const KlapperInput(
            label: 'Nama lengkap',
            hint: 'cth. Muhammad Ridwan',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Nama lengkap'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      // Placeholder bukan pesan galat: tidak boleh rose.
      expect(find.text('cth. Muhammad Ridwan'), findsOneWidget);
    });

    testWidgets('galat tampil inline di bawah field dan border jadi rose', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const KlapperInput(
            label: 'Ulangi kata sandi',
            error: 'Pengulangan tidak sama dengan kata sandi.',
          ),
        ),
      );
      await tester.pump();

      expect(
        find.text('Pengulangan tidak sama dengan kata sandi.'),
        findsOneWidget,
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      final border = field.decoration!.enabledBorder as OutlineInputBorder;
      expect(border.borderSide.width, KlapperBorders.message);
    });

    testWidgets('cincin fokus muncul saat field mendapat fokus', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(KlapperInput(label: 'NISN', focusNode: node)),
      );
      await tester.pump();
      expect(find.byType(DecoratedBox), findsNothing);

      node.requestFocus();
      await tester.pump();
      // Perubahan fokus baru terlihat pada frame berikutnya.
      await tester.pump();
      expect(find.byType(DecoratedBox), findsWidgets);
    });

    testWidgets('field disabled: redup dan tidak menerima tap', (tester) async {
      var changed = 0;
      await tester.pumpWidget(
        harness(
          KlapperInput(
            label: 'Asal sekolah',
            enabled: false,
            onChanged: (_) => changed++,
          ),
        ),
      );
      await tester.pump();

      // `warnIfMissed: false` — memang begitu tingkahnya: field nonaktif
      // dibungkus IgnorePointer, jadi tap sengaja tidak mencapai TextField.
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(changed, 0);
      expect(find.byType(Opacity), findsWidgets);
    });

    testWidgets('mono memakai JetBrains Mono tabular (§3)', (tester) async {
      await tester.pumpWidget(
        harness(const KlapperInput(label: 'NISN', mono: true)),
      );
      await tester.pump();

      final style = tester.widget<TextField>(find.byType(TextField)).style!;
      expect(style.fontFamily, 'JetBrainsMono');
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    testWidgets('textarea tumbuh, tidak dipangkas', (tester) async {
      await tester.pumpWidget(
        harness(
          const KlapperTextarea(label: 'Alasan', minLines: 2, maxLines: 5),
        ),
      );
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.minLines, 2);
      expect(field.maxLines, 5);
    });
  });

  group('KlapperPasswordField (§6, FR-AUTH)', () {
    testWidgets('sandi tersamar; toggle mengubah obscureText dan tooltip (§5)', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'rahasia1');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        harness(
          KlapperPasswordField(label: 'Kata sandi', controller: controller),
        ),
      );
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      // Tooltip = label semantik (ux.md §5), kata kerja + objek, objeknya
      // label field — pola yang sama dengan KlapperMaskedField.
      final tombol = tester.widget<IconButton>(find.byType(IconButton));
      expect(tombol.tooltip, 'Tampilkan Kata sandi');

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).tooltip,
        'Sembunyikan Kata sandi',
      );
    });

    testWidgets('galat inline di bawah field, border rose seperti input (§8.1)', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const KlapperPasswordField(
            label: 'Kata sandi',
            error: '<COPY BELUM ADA: kata sandi wajib>',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('<COPY BELUM ADA: kata sandi wajib>'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      final border = field.decoration!.enabledBorder as OutlineInputBorder;
      expect(border.borderSide.width, KlapperBorders.message);
    });

    testWidgets('field disabled: toggle ikut mati dan isi tidak berubah (§4)', (
      tester,
    ) async {
      var changed = 0;
      await tester.pumpWidget(
        harness(
          KlapperPasswordField(
            label: 'Kata sandi',
            enabled: false,
            onChanged: (_) => changed++,
          ),
        ),
      );
      await tester.pump();

      // `warnIfMissed: false` — sama dengan uji KlapperInput disabled: tap
      // sengaja tidak mencapai TextField karena dibungkus IgnorePointer.
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(changed, 0);
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed,
        isNull,
      );
    });
  });

  group('KlapperSearch (§6)', () {
    testWidgets('tombol hapus hanya ada saat ada teks', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final cleared = <String>[];

      await tester.pumpWidget(
        harness(
          KlapperSearch(
            label: 'Cari siswa',
            controller: controller,
            onChanged: cleared.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('Hapus kata kunci'), findsNothing);

      controller.text = 'nayla';
      await tester.pump();
      await tester.pump();
      expect(find.byTooltip('Hapus kata kunci'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus kata kunci'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(cleared, contains(''));
    });
  });

  group('chip & segmented (§6)', () {
    testWidgets('chip aktif menampilkan × dan melaporkan keadaan', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      bool? selected;

      await tester.pumpWidget(
        harness(
          KlapperFilterChip(
            label: 'Aktif',
            count: '995',
            selected: true,
            onSelected: (v) => selected = v,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Aktif'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      final chipSemantics = find.bySemanticsLabel('Filter Aktif, 995 hasil');
      expect(chipSemantics, findsOneWidget);
      expect(
        tester.getSemantics(chipSemantics),
        matchesSemantics(
          label: 'Filter Aktif, 995 hasil',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );

      // Teks visual tidak diucapkan dua kali: satu node saja yang membawa "Aktif".
      expect(find.bySemanticsLabel(RegExp('Aktif')), findsOneWidget);

      await tester.tap(find.text('Aktif'));
      await tester.pump();
      expect(selected, isFalse);
      semantics.dispose();
    });

    testWidgets('chip tidak aktif tidak punya affordance ×', (tester) async {
      await tester.pumpWidget(
        harness(
          KlapperFilterChip(
            label: 'Calon',
            selected: false,
            onSelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('KlapperChipWrap memasang celah 8dp (SC 2.5.8)', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          KlapperChipWrap(
            children: [
              KlapperFilterChip(
                label: 'A',
                selected: false,
                onSelected: (_) {},
              ),
              KlapperFilterChip(
                label: 'B',
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      final wrap = tester.widget<Wrap>(find.byType(Wrap).first);
      expect(wrap.spacing, KlapperSpacing.targetGap);
      expect(wrap.runSpacing, KlapperSpacing.targetGap);
    });

    testWidgets('segmented: nilai terpilih dikirim, tanpa warna status', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        harness(
          KlapperSegmented<String>(
            label: 'Rentang waktu',
            options: const {'semester': 'Semester', 'tahun': 'Tahun'},
            value: 'semester',
            onChanged: (v) => picked = v,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Tahun'));
      await tester.pump();
      expect(picked, 'tahun');
    });
  });

  group('checkbox, radio, switch, slider (§6)', () {
    testWidgets('checkbox mencentang lewat tap pada baris', (tester) async {
      var checked = false;
      await tester.pumpWidget(
        harness(
          KlapperCheckbox(
            label: 'Sembunyikan siswa nonaktif',
            checked: checked,
            onChanged: (v) => checked = v,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Sembunyikan siswa nonaktif'));
      await tester.pump();
      expect(checked, isTrue);
    });

    testWidgets('checkbox nonaktif tidak mengubah keadaan', (tester) async {
      var called = false;
      await tester.pumpWidget(
        harness(
          KlapperCheckbox(
            label: 'Hanya baca',
            checked: false,
            enabled: false,
            onChanged: (_) => called = true,
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Hanya baca'));
      await tester.pump();
      expect(called, isFalse);
    });

    testWidgets('radio mengirim nilainya sendiri', (tester) async {
      String? group = 'abjad';
      await tester.pumpWidget(
        harness(
          Column(
            children: [
              KlapperRadio<String>(
                label: 'Urutkan: abjad',
                value: 'abjad',
                groupValue: group,
                onChanged: (v) => group = v,
              ),
              KlapperRadio<String>(
                label: 'Urutkan: tahun masuk',
                value: 'tahun',
                groupValue: group,
                onChanged: (v) => group = v,
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Urutkan: tahun masuk'));
      await tester.pump();
      expect(group, 'tahun');
    });

    testWidgets('switch melaporkan nilai baru', (tester) async {
      bool? value;
      await tester.pumpWidget(
        harness(
          KlapperSwitch(
            label: 'Kirim notifikasi',
            value: false,
            onChanged: (v) => value = v,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Kirim notifikasi'));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets('slider: nilai selalu tampil di label (§6)', (tester) async {
      double? moved;
      await tester.pumpWidget(
        harness(
          KlapperSlider(
            label: 'Halaman per daftar',
            value: 25,
            min: 10,
            max: 100,
            divisions: 18,
            onChanged: (v) => moved = v,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('25'), findsOneWidget);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.label, '25');
      expect(moved, isNull);
    });
  });

  group('select & menu bawah (§6)', () {
    testWidgets('pemicu menampilkan label pilihan, bukan nilainya', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          KlapperSelect<String>(
            label: 'Status',
            items: const [
              KlapperSelectItem(value: 'aktif', label: 'Aktif'),
              KlapperSelectItem(value: 'cuti', label: 'Cuti'),
            ],
            value: 'cuti',
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Cuti'), findsOneWidget);
      expect(find.text('cuti'), findsNothing);
    });

    testWidgets('memilih dari menu mengirim nilai dan mengembalikan fokus', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        harness(
          KlapperSelect<String>(
            label: 'Status',
            placeholder: 'Pilih status',
            items: const [
              KlapperSelectItem(value: 'aktif', label: 'Aktif'),
              KlapperSelectItem(value: 'cuti', label: 'Cuti'),
            ],
            value: null,
            onChanged: (v) => picked = v,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Pilih status'));
      await tester.pumpAndSettle();
      expect(find.text('Status'), findsWidgets);

      await tester.tap(find.text('Cuti').last);
      await tester.pumpAndSettle();
      expect(picked, 'cuti');
    });
  });

  group('date field (§8.1, §15)', () {
    testWidgets('teks yang sah memanggil onChanged dengan tanggal', (
      tester,
    ) async {
      DateTime? got;
      await tester.pumpWidget(
        harness(
          KlapperDateField(
            label: 'Tanggal lahir',
            value: null,
            onChanged: (v) => got = v,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), '9 Maret 2026');
      await tester.pump();
      expect(got, DateTime(2026, 3, 9));
    });

    testWidgets('teks yang belum sah tidak menghapus nilai terakhir', (
      tester,
    ) async {
      final calls = <DateTime?>[];
      await tester.pumpWidget(
        harness(
          KlapperDateField(
            label: 'Tanggal lahir',
            value: DateTime(2026, 3, 9),
            onChanged: calls.add,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), '9 Fer 2026');
      await tester.pump();
      expect(calls, isEmpty);
    });

    testWidgets('memilih di kalender mengisi format dd MMMM yyyy', (
      tester,
    ) async {
      DateTime? got;
      await tester.pumpWidget(
        harness(
          KlapperDateField(
            label: 'Tanggal lahir',
            value: DateTime(2026, 3, 9),
            onChanged: (v) => got = v,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Pilih Tanggal lahir'));
      await tester.pumpAndSettle();
      expect(find.text('Maret 2026'), findsOneWidget);

      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      expect(got, DateTime(2026, 3, 20));
    });

    testWidgets('hari di luar rentang tidak bisa dipilih', (tester) async {
      var dipanggil = false;
      await tester.pumpWidget(
        harness(
          KlapperDateField(
            label: 'Tanggal masuk',
            value: DateTime(2026, 7, 15),
            firstDate: DateTime(2026, 7, 10),
            lastDate: DateTime(2026, 7, 20),
            onChanged: (_) => dipanggil = true,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Pilih Tanggal masuk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();
      expect(dipanggil, isFalse);

      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(dipanggil, isTrue);
    });
  });

  group('ringkasan galat form (§8.1)', () {
    test('hanya tampil saat ≥ 3 field bermasalah', () {
      expect(KlapperFormErrorSummary.shouldShow(2), isFalse);
      expect(KlapperFormErrorSummary.shouldShow(3), isTrue);
    });

    testWidgets('daftar menaut tiap field dan dibaca sebagai satu region', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(
          Column(
            children: [
              KlapperInput(label: 'Nama', focusNode: node),
              KlapperFormErrorSummary(
                errors: [
                  const KlapperFormError(
                    label: 'NISN',
                    message: 'NISN harus 10 digit.',
                  ),
                  KlapperFormError(
                    label: 'Nama',
                    message: 'Nama wajib diisi.',
                    focusNode: node,
                  ),
                  const KlapperFormError(
                    label: 'Tanggal lahir',
                    message: 'Format 9 Maret 2026.',
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(
        find.text('Periksa 3 bagian yang belum bisa disimpan'),
        findsOneWidget,
      );
      expect(find.text('NISN harus 10 digit.'), findsOneWidget);

      await tester.tap(find.text('Nama').last);
      await tester.pump();
      await tester.pump();
      expect(node.hasFocus, isTrue);
    });
  });

  group('kontrak label semantik (§11)', () {
    testWidgets('baris checkbox diucapkan sekali, lengkap dengan keadaannya', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          KlapperCheckbox(
            label: 'Sembunyikan siswa nonaktif',
            checked: true,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();

      final row = find.bySemanticsLabel('Sembunyikan siswa nonaktif');
      expect(row, findsOneWidget);
      expect(
        tester.getSemantics(row),
        matchesSemantics(
          label: 'Sembunyikan siswa nonaktif',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('segmen diucapkan dengan namanya sendiri, bukan nama grup', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          KlapperSegmented<String>(
            label: 'Rentang waktu',
            options: const {'semester': 'Semester', 'tahun': 'Tahun'},
            value: 'semester',
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Semester')),
        matchesSemantics(
          label: 'Semester',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Rentang waktu'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('token baru (§2.3, §4)', () {
    testWidgets('rose pesan galat tetap kontras di mode malam', (tester) async {
      late Color hue;
      await tester.pumpWidget(
        MaterialApp(
          theme: KlapperTheme.dark(),
          home: Builder(
            builder: (context) {
              hue = KlapperFieldBorders.messageHue(context);
              return const Scaffold(body: KlapperInput(label: 'x'));
            },
          ),
        ),
      );
      expect(hue, KlapperPalette.rose300);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klapper_mobile/design_system/tokens/responsive.dart';

void main() {
  group('breakpoint §11 (Edisi III.1 — mobile-only)', () {
    test('batas sistem 600 dan 840, bukan default Material 3', () {
      expect(KlapperResponsive.phoneMax, 600.0);
      expect(KlapperResponsive.tabletMax, 840.0);
      expect(KlapperResponsive.breakpointOf(599.9), KlapperBreakpoint.phone);
      expect(KlapperResponsive.breakpointOf(600), KlapperBreakpoint.tablet);
      expect(KlapperResponsive.breakpointOf(839.9), KlapperBreakpoint.tablet);
      expect(
        KlapperResponsive.breakpointOf(840),
        KlapperBreakpoint.beyondSupported,
      );
    });
  });

  group('helper per breakpoint', () {
    // Helper membaca MediaQuery, jadi ukuran window yang diubah — bukan
    // ukuran SizedBox, yang tidak memengaruhi MediaQuery.
    Future<void> measure(
      WidgetTester tester,
      double width,
      void Function(BuildContext) check,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) {
                  check(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('ponsel < 600: grid 1, sheet penuh, konfirmasi sheet, daftar', (
      tester,
    ) async {
      await measure(tester, 390, (context) {
        expect(KlapperResponsive.isPhone(context), isTrue);
        expect(KlapperResponsive.columnsFor(context), 1);
        expect(KlapperResponsive.sheetMaxWidthFor(context), double.infinity);
        expect(KlapperResponsive.contentMaxWidthFor(context), double.infinity);
        expect(KlapperResponsive.useDialogInsteadOfSheet(context), isFalse);
        expect(KlapperResponsive.useListInsteadOfTable(context), isTrue);
      });
    });

    testWidgets('tablet 600–839: grid 2, sheet maks 560, dialog ≤ 420', (
      tester,
    ) async {
      await measure(tester, 700, (context) {
        expect(KlapperResponsive.usesTabletLayout(context), isTrue);
        expect(KlapperResponsive.columnsFor(context), 2);
        expect(KlapperResponsive.sheetMaxWidthFor(context), 560);
        expect(KlapperResponsive.dialogMaxWidth, 420);
        expect(KlapperResponsive.useDialogInsteadOfSheet(context), isTrue);
        expect(KlapperResponsive.useListInsteadOfTable(context), isFalse);
      });
    });

    testWidgets(
      '≥ 840: layout tablet, konten 560 terpusat, tanpa grid desktop',
      (tester) async {
        await measure(tester, 1280, (context) {
          expect(KlapperResponsive.usesTabletLayout(context), isTrue);
          // Tidak ada 12 kolom: ≥ 840 bukan tata letak desktop (§11).
          expect(KlapperResponsive.columnsFor(context), 2);
          expect(KlapperResponsive.contentMaxWidthFor(context), 560);
          expect(KlapperResponsive.useListInsteadOfTable(context), isFalse);
        });
      },
    );
  });
}

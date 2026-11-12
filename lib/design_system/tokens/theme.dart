import 'package:flutter/material.dart';

import 'elevation.dart';
import 'focus.dart';
import 'motion.dart';
import 'palette.dart';
import 'radii.dart';
import 'responsive.dart';
import 'spacing.dart';
import 'typography.dart';

/// Status color extension — DESIGN.md §10:
/// emerald/amber/rose masuk `ThemeExtension<KlapperStatusColors>`,
/// BUKAN `ColorScheme.secondary`.
@immutable
class KlapperStatusColors extends ThemeExtension<KlapperStatusColors> {
  const KlapperStatusColors({
    required this.validText,
    required this.waitingText,
    required this.rejectText,
    required this.validFill,
    required this.waitingFill,
    required this.rejectFill,
    required this.onFill,
  });

  final Color validText;
  final Color waitingText;
  final Color rejectText;
  final Color validFill;
  final Color waitingFill;
  final Color rejectFill;
  final Color onFill;

  static const light = KlapperStatusColors(
    validText: KlapperPalette.emerald700,
    waitingText: KlapperPalette.amber700,
    rejectText: KlapperPalette.rose700,
    validFill: KlapperPalette.emerald700,
    waitingFill: KlapperPalette.amber700,
    rejectFill: KlapperPalette.rose700,
    onFill: KlapperPalette.onStatusFill,
  );

  static const dark = KlapperStatusColors(
    validText: KlapperPalette.emerald300,
    waitingText: KlapperPalette.amber300,
    rejectText: KlapperPalette.rose300,
    validFill: KlapperPalette.emerald700,
    waitingFill: KlapperPalette.amber700,
    rejectFill: KlapperPalette.rose700,
    onFill: KlapperPalette.onStatusFill,
  );

  @override
  KlapperStatusColors copyWith({
    Color? validText,
    Color? waitingText,
    Color? rejectText,
    Color? validFill,
    Color? waitingFill,
    Color? rejectFill,
    Color? onFill,
  }) => KlapperStatusColors(
    validText: validText ?? this.validText,
    waitingText: waitingText ?? this.waitingText,
    rejectText: rejectText ?? this.rejectText,
    validFill: validFill ?? this.validFill,
    waitingFill: waitingFill ?? this.waitingFill,
    rejectFill: rejectFill ?? this.rejectFill,
    onFill: onFill ?? this.onFill,
  );

  @override
  KlapperStatusColors lerp(
    ThemeExtension<KlapperStatusColors>? other,
    double t,
  ) {
    if (other is! KlapperStatusColors) return this;
    return KlapperStatusColors(
      validText: Color.lerp(validText, other.validText, t)!,
      waitingText: Color.lerp(waitingText, other.waitingText, t)!,
      rejectText: Color.lerp(rejectText, other.rejectText, t)!,
      validFill: Color.lerp(validFill, other.validFill, t)!,
      waitingFill: Color.lerp(waitingFill, other.waitingFill, t)!,
      rejectFill: Color.lerp(rejectFill, other.rejectFill, t)!,
      onFill: Color.lerp(onFill, other.onFill, t)!,
    );
  }
}

abstract final class KlapperTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  /// Pemetaan resmi DESIGN.md §10.
  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? KlapperPalette.night : KlapperPalette.bone;
    final card = isDark ? KlapperPalette.nightCard : KlapperPalette.paper;
    final inkColor = isDark ? KlapperPalette.nightBone : KlapperPalette.ink;
    // Mode malam: primary = bone (kontras tertinggi milik aksi utama, §10).
    final primary = isDark ? KlapperPalette.nightBone : KlapperPalette.ink;
    final onPrimary = isDark ? KlapperPalette.night : KlapperPalette.paper;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      // secondary/tertiary dibiarkan tidak terpakai (§10 aturan).
      secondary: primary,
      onSecondary: onPrimary,
      tertiary: primary,
      onTertiary: onPrimary,
      error: KlapperPalette.rose700,
      onError: KlapperPalette.onStatusFill,
      surface: bg,
      onSurface: inkColor,
      surfaceContainerHighest: card,
      onSurfaceVariant: isDark
          ? KlapperPalette.mist200
          : KlapperPalette.navy700,
      outlineVariant: KlapperPalette.hairline(brightness),
      scrim: KlapperPalette.scrim(brightness),
    );

    final hairline = KlapperPalette.hairline(brightness);
    final text = KlapperTypography.textTheme(brightness);
    final meta = isDark ? KlapperPalette.mist200 : KlapperPalette.navy600;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: KlapperPalette.divider(brightness),
      splashFactory: InkRipple.splashFactory,
      // Wash hover/fokus Material ikut aturan §9: perubahan warna, bukan
      // angkat. Cincin fokus itu sendiri digambar `KlapperFocusRing` (§4).
      hoverColor: KlapperPalette.rowWash(brightness),
      focusColor: KlapperFocus.ringColor(brightness),
      splashColor: KlapperPalette.press(brightness),
      highlightColor: KlapperPalette.rowWash(brightness, focused: true),
      textSelectionTheme: TextSelectionThemeData(
        // Spesimen `::selection` — bukan biru default Material.
        selectionColor: (isDark ? KlapperPalette.nightBone : KlapperPalette.ink)
            .withValues(alpha: isDark ? 0.22 : 0.16),
        selectionHandleColor: primary,
        cursorColor: primary,
      ),
      textTheme: text,
      fontFamily: KlapperTypography.body,
      // §10 pemetaan lengkap. Item yang belum ada di spec (App bar, TabBar,
      // Tooltip, Toast, DatePicker, Skeleton) dipetakan mengikuti §4/§6/§7 —
      // temuan pilot A9.
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: inkColor,
        elevation: KlapperElevation.flat,
        scrolledUnderElevation: KlapperElevation.flat,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: inkColor, size: KlapperSpacing.s24),
        titleTextStyle: text.titleMedium?.copyWith(color: primary),
        toolbarHeight: KlapperSpacing.appBarHeight,
        shape: Border(
          bottom: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: meta,
        labelStyle: KlapperTypography.tabLabelActive,
        unselectedLabelStyle: KlapperTypography.tabLabelRest,
        indicatorColor: primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: hairline,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStatePropertyAll<Color?>(
          KlapperPalette.press(brightness),
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: KlapperElevation.flat, // kartu inline tanpa bayangan (§4)
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusCard,
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        // Nilai `elevation` hanya lapisan Material; bayangan spec (§4) tidak
        // bisa dinyatakan lewat elevation — lihat tokens/elevation.dart.
        elevation: KlapperElevation.overlay,
        barrierColor: KlapperPalette.scrim(brightness),
        titleTextStyle: text.headlineSmall?.copyWith(color: inkColor),
        contentTextStyle: text.bodyLarge?.copyWith(color: inkColor),
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusOverlay,
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          KlapperSpacing.s16,
          0,
          KlapperSpacing.s16,
          KlapperSpacing.s16,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: KlapperElevation.overlay,
        modalBackgroundColor: card,
        modalBarrierColor: KlapperPalette.scrim(brightness),
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusOverlayTop,
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
        constraints: const BoxConstraints(
          maxWidth: KlapperResponsive.sheetMaxWidth,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: KlapperPalette.divider(brightness),
        thickness: KlapperBorders.dividerThickness,
        space: KlapperBorders.dividerThickness,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: text.bodyMedium,
          minimumSize: const Size.fromHeight(KlapperSpacing.touchTarget),
          shape: const RoundedRectangleBorder(
            borderRadius: KlapperRadii.borderRadiusControl,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: inkColor,
          minimumSize: const Size.square(KlapperSpacing.touchTarget),
          shape: const RoundedRectangleBorder(
            borderRadius: KlapperRadii.borderRadiusControl,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        // Spesimen: pelat tinta, teks bone — tanpa bayangan (§4: tooltip bukan
        // permukaan modal).
        decoration: BoxDecoration(
          color: primary,
          borderRadius: KlapperRadii.borderRadiusDense,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.s8,
          vertical: KlapperSpacing.s4,
        ),
        textStyle: text.labelSmall?.copyWith(
          color: onPrimary,
          fontWeight: FontWeight.w600,
        ),
        waitDuration: KlapperMotion.tooltipWait,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: card,
        contentTextStyle: text.bodyMedium?.copyWith(color: inkColor),
        actionTextColor: primary,
        // Toast bukan permukaan modal (§4 edisi III.1: bayangan hanya sheet,
        // dialog, modal step-up) — jadi elevasi 0, dijamin border hairline.
        elevation: KlapperElevation.flat,
        behavior: SnackBarBehavior.floating,
        // `width` sengaja tidak diset: SnackBar melayang dengan lebar paksa
        // 420dp meluber di layar 390dp. Biarkan margin floating yang mengatur.
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusCard,
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      // Input §6: isi paper, border hairline saat diam, border tinta 1.5px saat
      // fokus, rose 1.5px saat galat. Cincin fokus 12% digambar komponen
      // (`KlapperFocusRing`) karena `InputDecoration` tidak punya celah offset.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.s12,
          vertical: KlapperSpacing.s12,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: meta),
        labelStyle: text.labelMedium,
        floatingLabelStyle: text.labelMedium?.copyWith(color: primary),
        helperStyle: text.labelMedium,
        counterStyle: text.labelMedium,
        prefixIconColor: meta,
        suffixIconColor: meta,
        enabledBorder: OutlineInputBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          borderSide: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          borderSide: KlapperFocus.border(brightness),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          borderSide: BorderSide(
            color: KlapperPalette.rose700,
            width: KlapperBorders.interactive,
          ),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          borderSide: BorderSide(
            color: KlapperPalette.rose700,
            width: KlapperBorders.interactive,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          borderSide: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      // Menu bawah (§6): pemisah memisahkan aksi destruktif; tanpa bayangan
      // karena §4 hanya memberi bayangan pada permukaan modal.
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        elevation: KlapperElevation.flat,
        surfaceTintColor: Colors.transparent,
        iconColor: inkColor,
        textStyle: text.bodyMedium?.copyWith(color: inkColor),
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
          // Garis rambut, bukan border interaktif: menu bukan kontrol (§4).
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color?>(card),
          shadowColor: const WidgetStatePropertyAll<Color?>(Colors.transparent),
          elevation: const WidgetStatePropertyAll<double>(
            KlapperElevation.flat,
          ),
          surfaceTintColor: const WidgetStatePropertyAll<Color?>(
            Colors.transparent,
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.all(KlapperSpacing.s4),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder?>(
            RoundedRectangleBorder(
              borderRadius: KlapperRadii.borderRadiusControl,
              side: BorderSide(color: hairline, width: KlapperBorders.card),
            ),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: primary,
        disabledColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: KlapperElevation.flat,
        shadowColor: Colors.transparent,
        side: BorderSide(color: hairline, width: KlapperBorders.card),
        shape: const RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusControl,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: inkColor),
        secondaryLabelStyle: text.bodyMedium?.copyWith(color: onPrimary),
        checkmarkColor: onPrimary,
        padding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.s12,
          vertical: KlapperSpacing.s4,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        elevation: KlapperElevation.flat,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primary,
        unselectedItemColor: meta,
        selectedLabelStyle: KlapperTypography.navLabelActive,
        unselectedLabelStyle: KlapperTypography.navLabelRest,
        selectedIconTheme: IconThemeData(
          size: KlapperSpacing.iconRow,
          color: primary,
        ),
        unselectedIconTheme: IconThemeData(
          size: KlapperSpacing.iconRow,
          color: meta,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: meta,
        textColor: inkColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KlapperSpacing.s12,
          vertical: 0,
        ),
        shape: const Border(),
        selectedTileColor: KlapperPalette.rowWash(brightness),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: KlapperPalette.meterTrack(brightness),
        refreshBackgroundColor: hairline,
      ),
      // Date picker §6: "grid mono; hari terpilih fill tinta; tanpa rentang
      // berwarna". Tidak ada rentang di sistem ini — karena itu tidak ada
      // `rangePickerBackgroundColor` yang siap dipakai.
      datePickerTheme: DatePickerThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: KlapperElevation.overlay,
        headerBackgroundColor: primary,
        headerForegroundColor: onPrimary,
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary
              : Colors.transparent,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? onPrimary : inkColor,
        ),
        todayForegroundColor: WidgetStatePropertyAll<Color?>(primary),
        todayBackgroundColor: WidgetStateColor.resolveWith(
          (states) => hairline,
        ),
        weekdayStyle: KlapperTypography.tableCellNumeric.copyWith(
          fontWeight: FontWeight.w600,
          color: meta,
        ),
        dayStyle: KlapperTypography.tableCellNumeric,
        yearStyle: KlapperTypography.tableCellNumeric,
        shape: RoundedRectangleBorder(
          borderRadius: KlapperRadii.borderRadiusOverlay,
          side: BorderSide(color: hairline, width: KlapperBorders.card),
        ),
      ),
      extensions: {
        isDark ? KlapperStatusColors.dark : KlapperStatusColors.light,
      },
    );
  }
}

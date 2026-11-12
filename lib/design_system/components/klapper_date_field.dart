import 'package:flutter/material.dart';

import '../../core/tanggal.dart';
import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/responsive.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'klapper_focus_ring.dart';
import 'klapper_focusable.dart';
import 'klapper_input.dart';

/// Field tanggal — ux.md §8.1 "input picker + ketik", §15 `dd MMMM yyyy`.
///
/// Nilai hanya berubah lewat [onChanged] ketika teks terurai sebagai tanggal
/// Indonesia yang sah; teks yang belum sah dibiarkan apa adanya supaya layar
/// yang memvalidasi saat blur (§8.1) bisa memberi pesan inline.
class KlapperDateField extends StatefulWidget {
  const KlapperDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.error,
    this.helper,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
    this.focusNode,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? error;
  final String? helper;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final FocusNode? focusNode;

  @override
  State<KlapperDateField> createState() => _KlapperDateFieldState();
}

class _KlapperDateFieldState extends State<KlapperDateField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
  }

  @override
  void didUpdateWidget(KlapperDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value &&
        _format(widget.value) != _controller.text) {
      _controller.text = _format(widget.value) ?? '';
    }
  }

  static String? _format(DateTime? d) => d == null ? null : tanggalIndonesia(d);

  void _parse(String teks) {
    if (teks.trim().isEmpty) {
      widget.onChanged(null);
      return;
    }
    final parsed = tanggalDariTeks(teks);
    if (parsed != null) widget.onChanged(parsed);
  }

  Future<void> _pick() async {
    final picked = await showKlapperDatePicker(
      context,
      label: widget.label,
      initial: widget.value,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    if (picked == null || !mounted) return;
    _controller.text = tanggalIndonesia(picked);
    widget.onChanged(picked);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KlapperInput(
      label: widget.label,
      controller: _controller,
      focusNode: widget.focusNode,
      hint: 'dd MMMM yyyy',
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      mono: true,
      keyboardType: TextInputType.text,
      onChanged: _parse,
      suffix: IconButton(
        onPressed: widget.enabled ? _pick : null,
        icon: Icon(
          Icons.calendar_today_outlined,
          size: KlapperSpacing.iconRow,
          color: theme.textTheme.bodySmall?.color,
        ),
        tooltip: 'Pilih ${widget.label}',
        // §4: target sentuh 48dp. `compact` memangkas kotak jadi 40dp.
        visualDensity: VisualDensity.standard,
      ),
    );
  }
}

/// Kalender grid — DESIGN.md §6 "grid mono; hari terpilih fill tinta; tanpa
/// rentang berwarna". Tidak ada `rangePicker` karena sistem ini tidak punya
/// pemilihan rentang (lihat `theme.dart`).
Future<DateTime?> showKlapperDatePicker(
  BuildContext context, {
  required String label,
  DateTime? initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = DateTime.now();
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: KlapperPalette.scrim(
      Theme.of(context).colorScheme.brightness,
    ),
    backgroundColor: KlapperPalette.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: KlapperRadii.borderRadiusOverlayTop,
    ),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: KlapperResponsive.sheetMaxWidthFor(sheetContext),
      ),
      child: SafeArea(
        child: _KlapperCalendar(
          initial: initial,
          today: now,
          firstDate: firstDate,
          lastDate: lastDate,
          label: label,
          onPicked: (date) => Navigator.of(sheetContext).pop(date),
        ),
      ),
    ),
  );
}

class _KlapperCalendar extends StatefulWidget {
  const _KlapperCalendar({
    this.initial,
    required this.today,
    required this.label,
    required this.onPicked,
    this.firstDate,
    this.lastDate,
  });

  final DateTime? initial;
  final DateTime today;
  final String label;
  final ValueChanged<DateTime> onPicked;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<_KlapperCalendar> createState() => _KlapperCalendarState();
}

class _KlapperCalendarState extends State<_KlapperCalendar> {
  late DateTime _month = DateTime(
    (widget.initial ?? widget.today).year,
    (widget.initial ?? widget.today).month,
  );

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  bool _inRange(DateTime d) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    if (first != null &&
        d.isBefore(DateTime(first.year, first.month, first.day))) {
      return false;
    }
    if (last != null && d.isAfter(DateTime(last.year, last.month, last.day))) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.colorScheme.brightness;
    final leading = DateTime(_month.year, _month.month).weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var day = 1; day <= daysInMonth; day++)
        DateTime(_month.year, _month.month, day),
    ];
    final rows = <List<DateTime?>>[];
    for (var i = 0; i < cells.length; i += 7) {
      final row = cells.sublist(i, i + 7 > cells.length ? cells.length : i + 7);
      while (row.length < 7) {
        row.add(null);
      }
      rows.add(row);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KlapperSpacing.s16,
        KlapperSpacing.s12,
        KlapperSpacing.s16,
        KlapperSpacing.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(widget.label, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: KlapperSpacing.s12),
          Row(
            children: [
              _CalendarNav(
                icon: Icons.chevron_left,
                semanticLabel: 'Bulan sebelumnya',
                onPressed: () => _shift(-1),
              ),
              Expanded(
                child: Text(
                  '${bulanPenuh[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: KlapperTypography.fieldLabel.copyWith(
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ),
              _CalendarNav(
                icon: Icons.chevron_right,
                semanticLabel: 'Bulan berikutnya',
                onPressed: () => _shift(1),
              ),
            ],
          ),
          const SizedBox(height: KlapperSpacing.s8),
          Row(
            children: [
              for (final hari in hariPendek)
                Expanded(
                  child: Center(
                    child: Text(
                      hari,
                      style: KlapperTypography.calendarWeekday.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: KlapperSpacing.s4),
          for (final row in rows)
            Row(
              children: [
                for (final date in row)
                  Expanded(
                    child: date == null
                        ? const SizedBox(height: KlapperSpacing.s40)
                        : _DayCell(
                            date: date,
                            selected:
                                widget.initial != null &&
                                _sameDay(date, widget.initial!),
                            today: _sameDay(date, widget.today),
                            enabled: _inRange(date),
                            ink: brightness == Brightness.dark
                                ? KlapperPalette.nightBone
                                : KlapperPalette.ink,
                            onInk: brightness == Brightness.dark
                                ? KlapperPalette.night
                                : KlapperPalette.paper,
                            meta:
                                theme.textTheme.bodySmall?.color ??
                                KlapperPalette.navy600,
                            onTap: () => widget.onPicked(date),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.today,
    required this.enabled,
    required this.ink,
    required this.onInk,
    required this.meta,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool today;
  final bool enabled;
  final Color ink;
  final Color onInk;
  final Color meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => KlapperFocusBuilder(
    builder: (context, node, {focused = false}) => Padding(
      padding: const EdgeInsets.all(KlapperSpacing.micro),
      child: KlapperFocusRing(
        focused: focused,
        borderRadius: KlapperRadii.pill,
        child: Material(
          color: selected
              ? ink
              : today
              ? KlapperPalette.panel
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: KlapperRadii.pill,
            side: today && !selected
                ? BorderSide(
                    color: KlapperPalette.hairline(
                      Theme.of(context).colorScheme.brightness,
                    ),
                    width: KlapperBorders.card,
                  )
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            focusNode: node,
            onTap: enabled ? onTap : null,
            child: SizedBox(
              height: KlapperSpacing.paginationItemSize,
              child: Center(
                child: Opacity(
                  opacity: enabled ? 1 : KlapperPalette.disabledOpacity,
                  child: Text(
                    '${date.day}',
                    style: KlapperTypography.calendarDay.copyWith(
                      color: selected ? onInk : meta,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CalendarNav extends StatelessWidget {
  const _CalendarNav({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: KlapperFocusBuilder(
        builder: (context, node, {focused = false}) => KlapperFocusRing(
          focused: focused,
          child: Material(
            color: Colors.transparent,
            shape: const RoundedRectangleBorder(
              borderRadius: KlapperRadii.pill,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: node,
              onTap: onPressed,
              child: SizedBox(
                width: KlapperSpacing.touchTarget,
                height: KlapperSpacing.touchTarget,
                child: Icon(
                  icon,
                  size: KlapperSpacing.iconRow,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

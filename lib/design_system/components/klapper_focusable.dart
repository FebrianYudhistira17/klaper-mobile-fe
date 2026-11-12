import 'package:flutter/material.dart';

/// Memberi cincin fokus (§4) pada kontrol yang bangun sendiri permukaan
/// sentuhnya — chip, segmen, kotak centang, sel kalender.
///
/// Kontrol ini tidak lewat `InputDecorator`, jadi keadaan fokus harus
/// didengar dari `FocusNode`-nya sendiri. Builder menerima node yang sama
/// untuk dipasangkan ke `InkWell`/`GestureDetector` agar satu node melayani
/// tap dan tab (urutan tab = urutan logika, ux.md §14).
class KlapperFocusBuilder extends StatefulWidget {
  const KlapperFocusBuilder({super.key, required this.builder, this.focusNode});

  final Widget Function(BuildContext context, FocusNode node, {bool focused})
  builder;
  final FocusNode? focusNode;

  @override
  State<KlapperFocusBuilder> createState() => _KlapperFocusBuilderState();
}

class _KlapperFocusBuilderState extends State<KlapperFocusBuilder> {
  FocusNode? _internal;
  FocusNode? _listened;

  FocusNode get _node => widget.focusNode ?? (_internal ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _track();
  }

  @override
  void didUpdateWidget(KlapperFocusBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _track();
  }

  void _track() {
    final next = _node;
    if (identical(_listened, next)) return;
    _listened?.removeListener(_onChange);
    _listened = next;
    next.addListener(_onChange);
  }

  void _onChange() => setState(() {});

  @override
  void dispose() {
    _listened?.removeListener(_onChange);
    _internal?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _node, focused: _node.hasFocus);
}

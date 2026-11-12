import 'package:flutter/material.dart';

import '../tokens/responsive.dart';
import '../tokens/spacing.dart';
import 'klapper_button.dart';

/// Dialog tengah — DESIGN.md §4/§6: radius 12, satu-satunya bayangan selain
/// sheet, scrim tanpa blur (disediakan `showDialog` + theme).
/// Pada < 600dp konfirmasi diutamakan lewat sheet (DESIGN.md §6/§11);
/// dialog tetap tersedia untuk peringatan singkat.
Future<T?> showKlapperDialog<T>(
  BuildContext context, {
  required Widget dialog,
}) => showDialog<T>(
  context: context,
  barrierColor: Theme.of(context).colorScheme.scrim,
  builder: (_) => dialog,
);

class KlapperDialog extends StatelessWidget {
  const KlapperDialog({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.icon,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // §11: dialog tengah ≤ 420dp — dibatasi di komponen, bukan di pemanggil.
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: KlapperResponsive.dialogMaxWidth,
      ),
      child: AlertDialog(
        icon: icon == null
            ? null
            : Icon(
                icon,
                size: KlapperSpacing.s24,
                color: theme.colorScheme.onSurface,
              ),
        title: Text(title, style: theme.textTheme.titleMedium),
        content: body,
        actionsPadding: const EdgeInsets.fromLTRB(
          KlapperSpacing.s16,
          0,
          KlapperSpacing.s16,
          KlapperSpacing.s16,
        ),
        actions: actions,
      ),
    );
  }
}

/// Peringatan destruktif standar: judul + isi + batal + aksi berkata-kerja.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim,
    builder: (ctx) => KlapperDialog(
      title: title,
      body: Text(message, style: Theme.of(ctx).textTheme.bodyLarge),
      actions: [
        KlapperButton(
          label: 'Batal',
          variant: KlapperButtonVariant.ghost,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        KlapperButton(
          label: confirmLabel,
          variant: KlapperButtonVariant.danger,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return ok ?? false;
}

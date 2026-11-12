import 'package:flutter/material.dart';

import '../tokens/motion.dart';
import '../tokens/palette.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

/// Skeleton — DESIGN.md §6: meniru geometri baris asli, tanpa spinner.
/// Shimmer berhenti saat `disableAnimations` (prefers-reduced-motion, §9).
class KlapperSkeleton extends StatefulWidget {
  const KlapperSkeleton({super.key, this.lines = 3, this.height, this.width});

  /// Baris teks dalam skeleton; `height`/`width` untuk geometri kartu/baris.
  final int lines;
  final double? height;
  final double? width;

  @override
  State<KlapperSkeleton> createState() => _KlapperSkeletonState();
}

class _KlapperSkeletonState extends State<KlapperSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: KlapperMotion.skeletonCycle,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final highlight = KlapperPalette.hairline(scheme.brightness);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.isAnimating ? _controller.value : 0.0;
        Widget plate(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: KlapperPalette.skeletonTint(base, highlight, t),
            borderRadius: KlapperRadii.borderRadiusDense,
          ),
        );
        if (widget.height != null) {
          return plate(widget.width ?? double.infinity, widget.height!);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(widget.lines, (i) {
            final last = i == widget.lines - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : KlapperSpacing.s8),
              child: plate(
                last ? KlapperSpacing.skeletonTailWidth : double.infinity,
                KlapperSpacing.skeletonLineHeight,
              ),
            );
          }),
        );
      },
    );
  }
}

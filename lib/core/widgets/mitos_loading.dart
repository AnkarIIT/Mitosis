import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight animated cell-division mark for Mitos loading states.
class MitosLoading extends StatefulWidget {
  final String label;
  final double size;
  final bool compact;

  const MitosLoading({
    super.key,
    this.label = 'Loading',
    this.size = 44,
    this.compact = false,
  });

  @override
  State<MitosLoading> createState() => _MitosLoadingState();
}

class _MitosLoadingState extends State<MitosLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _MitosLoaderPainter(
              progress: _controller.value,
              color: Theme.of(context).colorScheme.primary,
              track: Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
        ),
      ),
    );
    if (widget.compact) {
      return Semantics(label: widget.label, liveRegion: true, child: content);
    }
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [content, const SizedBox(height: 10), Text(widget.label)],
      ),
    );
  }
}

class _MitosLoaderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;

  const _MitosLoaderPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final phase = (math.sin(progress * math.pi * 2) + 1) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.21;
    final spread = size.shortestSide * (0.18 + phase * 0.08);
    final left = center.translate(-spread, 0);
    final right = center.translate(spread, 0);
    final stroke = Paint()
      ..color = track
      ..strokeWidth = size.shortestSide * 0.11
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(left, right, stroke);

    final leftPaint = Paint()
      ..color = color.withValues(alpha: 0.68 + phase * 0.25);
    final rightPaint = Paint()..color = color;
    canvas.drawCircle(left, radius * (0.92 + phase * 0.08), leftPaint);
    canvas.drawCircle(right, radius * (1.08 - phase * 0.08), rightPaint);
    canvas.drawCircle(left, radius * 0.37, Paint()..color = track);
    canvas.drawCircle(right, radius * 0.37, Paint()..color = track);
  }

  @override
  bool shouldRepaint(covariant _MitosLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

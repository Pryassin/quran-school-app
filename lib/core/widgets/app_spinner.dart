import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';

/// Turning three-quarter ring that fades from gray to white, as on the
/// Submit button in Figma: 24 px with a 1.6 px line.
class AppSpinner extends StatefulWidget {
  const AppSpinner({super.key});

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: t('Loading'),
      child: RotationTransition(
        turns: _controller,
        child: const CustomPaint(
          size: Size.square(24),
          painter: _RingPainter(),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  static const _width = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_width / 2);
    // Drawn from the bright end on the right, clockwise to the top.
    canvas.drawArc(
      rect,
      0,
      math.pi * 1.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0xFFE0E0E0), Colors.white, Color(0xFF8C8C8C)],
          stops: [0, 0.15, 0.75],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}

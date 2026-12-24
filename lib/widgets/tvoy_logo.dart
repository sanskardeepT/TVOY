import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tvoy_theme.dart';
import 'tvoy_components.dart';

enum LogoConcept { firefly, nightSeal, orbitingFirefly }

class TVOYLogoMark extends StatelessWidget {
  const TVOYLogoMark({
    required this.concept,
    this.size = 72,
    this.color = TVOYColors.gold,
    this.animated = false,
    super.key,
  });

  final LogoConcept concept;
  final double size;
  final Color color;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final motion = animated ? TVOYMotion.maybeOf(context) : null;
    final animation = motion?.animation;
    Widget paintMark(double progress) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _LogoPainter(
          concept: concept,
          color: color,
          progress: progress,
        ),
      ),
    );

    return Semantics(
      container: true,
      label: switch (concept) {
        LogoConcept.firefly => 'Firefly mark',
        LogoConcept.nightSeal => 'Firefly seal',
        LogoConcept.orbitingFirefly => 'Orbiting firefly mark',
      },
      child: animation == null
          ? paintMark(0)
          : AnimatedBuilder(
              animation: animation,
              builder: (context, _) =>
                  paintMark(motion?.enabled == true ? animation.value : 0),
            ),
    );
  }
}

class TVOYWordmark extends StatelessWidget {
  const TVOYWordmark({
    this.concept = LogoConcept.firefly,
    this.markSize = 40,
    this.fontSize = 24,
    this.color = TVOYColors.gold,
    super.key,
  });

  final LogoConcept concept;
  final double markSize;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TVOYLogoMark(concept: concept, size: markSize, color: color),
        const SizedBox(width: 10),
        Text(
          'T V O Y',
          style: TextStyle(
            color: color,
            fontFamily: 'serif',
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.3,
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({
    required this.concept,
    required this.color,
    required this.progress,
  });

  final LogoConcept concept;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 100;
    canvas.save();
    canvas.translate(
      (size.width - size.shortestSide) / 2,
      (size.height - size.shortestSide) / 2,
    );
    canvas.scale(scale);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (concept) {
      case LogoConcept.firefly:
        _drawFirefly(
          canvas,
          fill,
          center: Offset(
            50 + math.sin(progress * math.pi * 2) * 2,
            48 + math.sin(progress * math.pi * 2 + 1) * 3,
          ),
          wing: 0.85,
        );
      case LogoConcept.nightSeal:
        canvas.drawCircle(const Offset(50, 50), 41, stroke);
        canvas.drawCircle(const Offset(50, 50), 34, stroke..strokeWidth = 1.4);
        _drawFirefly(canvas, fill, center: const Offset(50, 48), wing: 0.72);
        canvas.drawCircle(const Offset(50, 78), 2.5, fill);
      case LogoConcept.orbitingFirefly:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(50, 50), radius: 40),
          -2.5,
          4.1,
          false,
          stroke,
        );
        canvas.drawCircle(const Offset(82, 29), 4, fill);
        canvas.drawCircle(const Offset(20, 69), 2.4, fill);
        _drawFirefly(canvas, fill, center: const Offset(50, 50), wing: 0.85);
    }
    canvas.restore();
  }

  void _drawFirefly(
    Canvas canvas,
    Paint fill, {
    required Offset center,
    required double wing,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.22 + math.sin(progress * math.pi * 2) * 0.08);

    final wingBeat = math.sin(progress * math.pi * 36) * 2.4 * wing;
    final wingPaint = Paint()
      ..color = fill.color.withValues(alpha: 0.13)
      ..style = PaintingStyle.fill;
    final wingEdge = Paint()
      ..color = fill.color.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;
    final leftWing = Path()
      ..moveTo(-1.5, -3)
      ..quadraticBezierTo(
        -9 * wing,
        -21 * wing - wingBeat,
        -21 * wing,
        -17 * wing - wingBeat,
      )
      ..quadraticBezierTo(-22 * wing, -10 * wing, -3, 2)
      ..close();
    final rightWing = Path()
      ..moveTo(1.5, -3)
      ..quadraticBezierTo(
        10 * wing,
        -20 * wing + wingBeat,
        21 * wing,
        -15 * wing + wingBeat,
      )
      ..quadraticBezierTo(19 * wing, -8 * wing, 3, 2)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);
    canvas.drawPath(leftWing, wingEdge);
    canvas.drawPath(rightWing, wingEdge);

    final lightCenter = const Offset(0, 12);
    final lightRect = Rect.fromCircle(center: lightCenter, radius: 24 * wing);
    canvas.drawCircle(
      lightCenter,
      24 * wing,
      Paint()
        ..shader = RadialGradient(
          colors: [
            fill.color.withValues(alpha: 0.52),
            fill.color.withValues(alpha: 0.14),
            Colors.transparent,
          ],
          stops: const [0, 0.23, 1],
        ).createShader(lightRect),
    );
    final abdomen = Path()
      ..moveTo(0, -5)
      ..cubicTo(3 * wing, 1, 2.8 * wing, 10 * wing, 0, 17 * wing)
      ..cubicTo(-2.8 * wing, 10 * wing, -3 * wing, 1, 0, -5)
      ..close();
    canvas.drawPath(abdomen, fill);
    canvas.drawCircle(const Offset(0, 15), 2.5 * wing, fill);
    canvas.drawCircle(const Offset(0, -6), 1.8 * wing, fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.concept != concept ||
      oldDelegate.color != color ||
      oldDelegate.progress != progress;
}

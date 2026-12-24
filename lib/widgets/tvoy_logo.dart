import 'package:flutter/material.dart';

import '../theme/tvoy_theme.dart';

enum LogoConcept { mothLantern, nightSeal, orbitingMoth }

class TVOYLogoMark extends StatelessWidget {
  const TVOYLogoMark({
    required this.concept,
    this.size = 72,
    this.color = TVOYColors.gold,
    super.key,
  });

  final LogoConcept concept;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: switch (concept) {
        LogoConcept.mothLantern => 'Moth lantern logo',
        LogoConcept.nightSeal => 'Night seal moth logo',
        LogoConcept.orbitingMoth => 'Orbiting moth logo',
      },
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _LogoPainter(concept: concept, color: color),
        ),
      ),
    );
  }
}

class TVOYWordmark extends StatelessWidget {
  const TVOYWordmark({
    this.concept = LogoConcept.mothLantern,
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
  const _LogoPainter({required this.concept, required this.color});

  final LogoConcept concept;
  final Color color;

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
      case LogoConcept.mothLantern:
        _drawLantern(canvas, stroke, fill);
        _drawMoth(canvas, fill, center: const Offset(50, 43), wing: 12);
      case LogoConcept.nightSeal:
        canvas.drawCircle(const Offset(50, 50), 41, stroke);
        canvas.drawCircle(const Offset(50, 50), 34, stroke..strokeWidth = 1.4);
        _drawMoth(canvas, fill, center: const Offset(50, 48), wing: 19);
        canvas.drawCircle(const Offset(50, 78), 2.5, fill);
      case LogoConcept.orbitingMoth:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(50, 50), radius: 40),
          -2.5,
          4.1,
          false,
          stroke,
        );
        canvas.drawCircle(const Offset(82, 29), 4, fill);
        canvas.drawCircle(const Offset(20, 69), 2.4, fill);
        canvas.drawCircle(const Offset(50, 50), 24, stroke);
        _drawMoth(canvas, fill, center: const Offset(50, 50), wing: 15);
    }
    canvas.restore();
  }

  void _drawLantern(Canvas canvas, Paint stroke, Paint fill) {
    final glass = Path()
      ..moveTo(34, 25)
      ..lineTo(66, 25)
      ..lineTo(70, 37)
      ..lineTo(65, 72)
      ..lineTo(35, 72)
      ..lineTo(30, 37)
      ..close();
    canvas.drawArc(
      const Rect.fromLTWH(37, 8, 26, 24),
      3.14,
      3.14,
      false,
      stroke,
    );
    canvas.drawLine(const Offset(38, 24), const Offset(62, 24), stroke);
    canvas.drawPath(glass, stroke);
    canvas.drawLine(const Offset(37, 78), const Offset(63, 78), stroke);
    canvas.drawLine(const Offset(43, 84), const Offset(57, 84), stroke);
    canvas.drawCircle(
      const Offset(50, 43),
      20,
      Paint()..color = color.withValues(alpha: 0.12),
    );
    canvas.drawCircle(const Offset(50, 43), 3, fill);
  }

  void _drawMoth(
    Canvas canvas,
    Paint fill, {
    required Offset center,
    required double wing,
  }) {
    final leftWing = Path()
      ..moveTo(center.dx - 2, center.dy)
      ..quadraticBezierTo(
        center.dx - wing * 1.8,
        center.dy - wing * 1.3,
        center.dx - wing,
        center.dy + wing * 0.7,
      )
      ..quadraticBezierTo(
        center.dx - wing * 0.4,
        center.dy + wing * 1.2,
        center.dx - 2,
        center.dy + 2,
      )
      ..close();
    final rightWing = Path()
      ..moveTo(center.dx + 2, center.dy)
      ..quadraticBezierTo(
        center.dx + wing * 1.8,
        center.dy - wing * 1.3,
        center.dx + wing,
        center.dy + wing * 0.7,
      )
      ..quadraticBezierTo(
        center.dx + wing * 0.4,
        center.dy + wing * 1.2,
        center.dx + 2,
        center.dy + 2,
      )
      ..close();
    canvas.drawPath(leftWing, fill);
    canvas.drawPath(rightWing, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, 4),
          width: 4,
          height: wing * 1.2,
        ),
        const Radius.circular(3),
      ),
      fill,
    );

    final antenna = Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center.translate(-1, -1),
      center.translate(-5, -wing * 0.45),
      antenna,
    );
    canvas.drawLine(
      center.translate(1, -1),
      center.translate(5, -wing * 0.45),
      antenna,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.concept != concept || oldDelegate.color != color;
}

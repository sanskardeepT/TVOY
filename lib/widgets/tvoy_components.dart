import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tvoy_theme.dart';

enum PreviewMode { sample, loading, empty, error, offline }

extension PreviewModeLabel on PreviewMode {
  String get label => switch (this) {
    PreviewMode.sample => 'Sample',
    PreviewMode.loading => 'Loading',
    PreviewMode.empty => 'Empty',
    PreviewMode.error => 'Error',
    PreviewMode.offline => 'Offline',
  };
}

class NightBackdrop extends StatefulWidget {
  const NightBackdrop({required this.child, super.key});

  final Widget child;

  @override
  State<NightBackdrop> createState() => _NightBackdropState();
}

class _NightBackdropState extends State<NightBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fireflyMotion;
  bool _allowMotion = false;

  @override
  void initState() {
    super.initState();
    _fireflyMotion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowMotion = !MediaQuery.of(context).disableAnimations;
    if (allowMotion == _allowMotion) return;
    _allowMotion = allowMotion;
    if (allowMotion) {
      _fireflyMotion.repeat();
    } else {
      _fireflyMotion
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _fireflyMotion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _fireflyMotion,
            builder: (context, _) => CustomPaint(
              painter: _NightAtmospherePainter(
                progress: _allowMotion ? _fireflyMotion.value : 0,
              ),
            ),
          ),
        ),
        TVOYMotion(
          animation: _fireflyMotion,
          enabled: _allowMotion,
          child: widget.child,
        ),
      ],
    );
  }
}

class TVOYMotion extends InheritedWidget {
  const TVOYMotion({
    required this.animation,
    required this.enabled,
    required super.child,
    super.key,
  });

  final Animation<double> animation;
  final bool enabled;

  static TVOYMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TVOYMotion>();

  @override
  bool updateShouldNotify(TVOYMotion oldWidget) =>
      oldWidget.animation != animation || oldWidget.enabled != enabled;
}

class _NightAtmospherePainter extends CustomPainter {
  const _NightAtmospherePainter({required this.progress});

  final double progress;

  static const _fireflies =
      <(double, double, double, double, int, double, double)>[
        (0.07, 0.17, 1.2, 0.2, 1, 17, 28),
        (0.23, 0.31, 0.85, 1.7, 2, 13, 24),
        (0.82, 0.16, 1.3, 3.1, 1, 19, 30),
        (0.94, 0.43, 1.0, 4.6, 2, 14, 25),
        (0.06, 0.63, 1.1, 2.5, 1, 16, 22),
        (0.28, 0.78, 0.9, 5.2, 2, 12, 19),
        (0.72, 0.83, 1.25, 0.8, 1, 18, 26),
        (0.9, 0.68, 0.9, 4.0, 3, 12, 24),
        (0.49, 0.12, 0.8, 2.2, 2, 11, 18),
        (0.61, 0.47, 1.0, 5.5, 1, 15, 22),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF102019), TVOYColors.night],
          stops: [0, 0.84],
        ).createShader(rect),
    );
    _drawDistantTrees(canvas, size);

    final fireflies = size.shortestSide < 420 ? _fireflies.take(7) : _fireflies;
    for (final (x, y, radius, phase, speed, driftX, driftY) in fireflies) {
      final angle = progress * math.pi * 2 * speed + phase;
      final center = Offset(
        size.width * x +
            math.sin(angle) * driftX +
            math.sin(angle * 2 + phase) * driftX * 0.18,
        size.height * y +
            math.cos(angle * 0.72) * driftY +
            math.sin(angle * 2 + phase) * driftY * 0.14,
      );
      final pulse = 0.46 + math.sin(angle * 2) * 0.24;
      _drawFireflyLight(canvas, center, radius: radius, glow: pulse);
    }

    final mistOffset = math.sin(progress * math.pi * 2) * size.width * 0.025;
    for (final (y, width, alpha) in const [
      (0.61, 0.8, 0.07),
      (0.73, 0.65, 0.045),
    ]) {
      final mistRect = Rect.fromLTWH(
        -size.width * (1 - width) / 2 + mistOffset,
        size.height * y,
        size.width,
        size.height * 0.2,
      );
      canvas.drawRect(
        mistRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFFADC19D).withValues(alpha: alpha),
              Colors.transparent,
            ],
          ).createShader(mistRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NightAtmospherePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

void _drawFireflyLight(
  Canvas canvas,
  Offset center, {
  required double radius,
  required double glow,
}) {
  final glowRadius = 13 * radius;
  final glowRect = Rect.fromCircle(center: center, radius: glowRadius);
  canvas.drawCircle(
    center,
    glowRadius,
    Paint()
      ..shader = RadialGradient(
        colors: [
          TVOYColors.gold.withValues(alpha: glow * 0.38),
          TVOYColors.gold.withValues(alpha: glow * 0.11),
          Colors.transparent,
        ],
        stops: const [0, 0.24, 1],
      ).createShader(glowRect),
  );
  canvas.drawCircle(
    center,
    radius * 1.65,
    Paint()..color = TVOYColors.gold.withValues(alpha: 0.56 + glow * 0.36),
  );
}

void _drawDistantTrees(Canvas canvas, Size size) {
  const trees = [
    (0.015, 0.92, 0.09, -0.08, 0.44),
    (0.105, 0.69, 0.047, 0.12, 0.22),
    (0.19, 0.77, 0.055, -0.1, 0.25),
    (0.82, 0.72, 0.045, 0.08, 0.23),
    (0.91, 0.81, 0.072, -0.1, 0.36),
    (0.99, 0.94, 0.095, 0.06, 0.5),
  ];
  for (final (x, height, width, lean, alpha) in trees) {
    final trunkX = size.width * x;
    final top = size.height * (1 - height);
    final trunkWidth = size.width * width;
    final thickness = math.max(1.0, trunkWidth * 0.13);
    final paint = Paint()
      ..color = const Color(0xFF030906).withValues(alpha: alpha);
    final topX = trunkX + trunkWidth * lean;
    final trunk = Path()
      ..moveTo(trunkX - trunkWidth * 0.44, size.height)
      ..cubicTo(
        trunkX - trunkWidth * 0.12,
        size.height * 0.74,
        topX - trunkWidth * 0.14,
        top + (size.height - top) * 0.28,
        topX,
        top,
      )
      ..cubicTo(
        topX + trunkWidth * 0.22,
        top + (size.height - top) * 0.48,
        trunkX + trunkWidth * 0.38,
        size.height * 0.77,
        trunkX + trunkWidth * 0.56,
        size.height,
      )
      ..close();
    canvas.drawPath(trunk, paint);

    final branches = Paint()
      ..color = const Color(0xFF030906).withValues(alpha: alpha * 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness * 0.7
      ..strokeCap = StrokeCap.round;
    for (final t in [0.3, 0.48, 0.65]) {
      final branchY = top + (size.height - top) * t;
      final reach = trunkWidth * (0.55 + (0.7 - t) * 0.42);
      final path = Path()
        ..moveTo(trunkX - trunkWidth * 0.08, branchY + thickness)
        ..quadraticBezierTo(
          trunkX - reach * 0.6,
          branchY - thickness * 0.15,
          trunkX - reach,
          branchY - thickness * 1.2,
        )
        ..moveTo(trunkX + trunkWidth * 0.08, branchY + thickness * 0.8)
        ..quadraticBezierTo(
          trunkX + reach * 0.55,
          branchY + thickness * 0.1,
          trunkX + reach * 0.9,
          branchY - thickness * 0.8,
        );
      canvas.drawPath(path, branches);
    }
  }
}

class ForestScene extends StatelessWidget {
  const ForestScene({required this.child, this.height = 264, super.key});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final motion = TVOYMotion.maybeOf(context);
    final animation =
        motion?.animation ?? const AlwaysStoppedAnimation<double>(0);
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: animation,
            builder: (context, _) => CustomPaint(
              painter: _ForestScenePainter(
                progress: motion?.enabled == true ? animation.value : 0,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _ForestScenePainter extends CustomPainter {
  const _ForestScenePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.53, size.height * 0.56),
      size.shortestSide * 0.66,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFA8B98A).withValues(alpha: 0.19),
                const Color(0xFF8EA786).withValues(alpha: 0.055),
                Colors.transparent,
              ],
              stops: const [0, 0.37, 1],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.53, size.height * 0.56),
                radius: size.shortestSide * 0.66,
              ),
            ),
    );

    _drawDistantTrees(canvas, size);

    final mistOffset = math.sin(progress * math.pi * 2) * size.width * 0.035;
    for (final (y, alpha) in const [(0.58, 0.12), (0.77, 0.075)]) {
      final mistRect = Rect.fromLTWH(
        -size.width * 0.1 + mistOffset,
        size.height * y,
        size.width * 1.2,
        size.height * 0.24,
      );
      canvas.drawRect(
        mistRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFFADBEA2).withValues(alpha: alpha),
              Colors.transparent,
            ],
          ).createShader(mistRect),
      );
    }

    final fireflies = const [
      (0.08, 0.55, 0.95, 0.4, 1),
      (0.22, 0.32, 0.76, 2.2, 2),
      (0.36, 0.68, 0.7, 4.1, 1),
      (0.58, 0.28, 0.88, 5.3, 3),
      (0.77, 0.5, 1.0, 1.7, 1),
      (0.93, 0.34, 0.74, 3.5, 2),
    ];
    final count = size.width < 390 ? 4 : fireflies.length;
    for (final (x, y, radius, phase, speed) in fireflies.take(count)) {
      final angle = progress * math.pi * 2 * speed + phase;
      final center = Offset(
        size.width * x + math.sin(angle) * 15,
        size.height * y + math.cos(angle * 0.72) * 18,
      );
      final glow = 0.58 + math.sin(angle * 2) * 0.22;
      _drawFireflyLight(canvas, center, radius: radius, glow: glow);
    }
  }

  @override
  bool shouldRepaint(covariant _ForestScenePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class ScreenColumn extends StatelessWidget {
  const ScreenColumn({
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(22, 12, 22, 32),
    super.key,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    required this.title,
    this.subtitle,
    this.eyebrow,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Text(
              eyebrow!.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: TVOYColors.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
          ],
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class PreviewNotice extends StatelessWidget {
  const PreviewNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Semantics(
        label: 'Prototype preview. Sample content only.',
        child: ExcludeSemantics(
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: TVOYColors.gold,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 9),
              const Text(
                'Prototype preview · sample content only',
                style: TextStyle(
                  color: TVOYColors.muted,
                  fontSize: 11,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: child,
    );
  }
}

class PaperCard extends StatelessWidget {
  const PaperCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: TVOYColors.paper,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: TVOYColors.ink, height: 1.55),
        child: child,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: TVOYColors.muted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class GlowChip extends StatelessWidget {
  const GlowChip({
    required this.label,
    required this.color,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.17)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? color : Colors.white.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

class IconCaption extends StatelessWidget {
  const IconCaption({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: TVOYColors.gold.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: TVOYColors.gold, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: IconCaption(icon: icon, title: title, subtitle: subtitle),
        ),
      ),
    );
  }
}

class StatePreview extends StatelessWidget {
  const StatePreview({
    required this.mode,
    required this.screenName,
    required this.onRetry,
    super.key,
  });

  final PreviewMode mode;
  final String screenName;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, title, message, button) = switch (mode) {
      PreviewMode.sample => (
        Icons.auto_awesome_outlined,
        'Preview mode',
        'This screen uses clearly labeled sample content.',
        'Show sample',
      ),
      PreviewMode.loading => (
        Icons.hourglass_top_rounded,
        'Fireflies are on their way',
        'Loading $screenName…',
        'Show sample',
      ),
      PreviewMode.empty => (
        Icons.nights_stay_outlined,
        'No letters yet',
        'The night is patient. This space will fill when something is ready.',
        'Show sample',
      ),
      PreviewMode.error => (
        Icons.cloud_off_outlined,
        'That firefly got lost',
        'Something went wrong while opening $screenName. Try again in a moment.',
        'Try again',
      ),
      PreviewMode.offline => (
        Icons.air_outlined,
        'The wind stopped',
        'Check your connection, then try again. Your draft stays on this device.',
        'Try again',
      ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: GlassCard(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (mode == PreviewMode.loading)
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      color: TVOYColors.gold,
                      strokeWidth: 2.5,
                    ),
                  )
                else
                  Icon(icon, color: TVOYColors.gold, size: 42),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 9),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 22),
                FilledButton(onPressed: onRetry, child: Text(button)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

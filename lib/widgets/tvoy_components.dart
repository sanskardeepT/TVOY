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
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1B2A20), TVOYColors.night],
              stops: [0, 0.72],
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _fireflyMotion,
            builder: (context, _) => CustomPaint(
              painter: _FireflyFieldPainter(
                progress: _allowMotion ? _fireflyMotion.value : 0,
              ),
            ),
          ),
        ),
        _TVOYMotion(
          animation: _fireflyMotion,
          enabled: _allowMotion,
          child: widget.child,
        ),
      ],
    );
  }
}

class _TVOYMotion extends InheritedWidget {
  const _TVOYMotion({
    required this.animation,
    required this.enabled,
    required super.child,
  });

  final Animation<double> animation;
  final bool enabled;

  static _TVOYMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TVOYMotion>();

  @override
  bool updateShouldNotify(_TVOYMotion oldWidget) =>
      oldWidget.animation != animation || oldWidget.enabled != enabled;
}

class _FireflyFieldPainter extends CustomPainter {
  const _FireflyFieldPainter({required this.progress});

  final double progress;

  static const _fireflies = <(double, double, double, double)>[
    (0.10, 0.14, 1.0, 0.2),
    (0.24, 0.31, 0.8, 1.7),
    (0.74, 0.2, 1.1, 3.1),
    (0.91, 0.46, 0.8, 4.6),
    (0.15, 0.66, 0.7, 2.5),
    (0.66, 0.84, 0.9, 5.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, radius, phase) in _fireflies) {
      final angle = progress * math.pi * 2 + phase;
      final center = Offset(
        size.width * x + math.sin(angle) * 8,
        size.height * y + math.sin(angle * 0.72) * 14,
      );
      final glow = 0.5 + math.sin(angle * 0.8) * 0.5;
      canvas.drawCircle(
        center,
        radius * (3 + glow),
        Paint()
          ..color = TVOYColors.gold.withValues(alpha: 0.035 + glow * 0.055)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = TVOYColors.gold.withValues(alpha: 0.16 + glow * 0.16),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FireflyFieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class ForestScene extends StatelessWidget {
  const ForestScene({required this.child, this.height = 264, super.key});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final motion = _TVOYMotion.maybeOf(context);
    final animation =
        motion?.animation ?? const AlwaysStoppedAnimation<double>(0);
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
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
      ),
    );
  }
}

class _ForestScenePainter extends CustomPainter {
  const _ForestScenePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A2B1D), Color(0xFF0D1710)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(size.width * 0.57, size.height * 0.57),
      size.shortestSide * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                TVOYColors.gold.withValues(alpha: 0.17),
                TVOYColors.gold.withValues(alpha: 0.025),
                Colors.transparent,
              ],
              stops: const [0, 0.45, 1],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.57, size.height * 0.57),
                radius: size.shortestSide * 0.42,
              ),
            ),
    );

    final trunks = Paint()
      ..color = const Color(0xFF09120D).withValues(alpha: 0.68);
    for (final x in [0.05, 0.18, 0.84, 0.97]) {
      final baseX = size.width * x;
      final trunk = Path()
        ..moveTo(baseX - 8, size.height)
        ..lineTo(baseX - 3, size.height * 0.23)
        ..quadraticBezierTo(
          baseX,
          size.height * 0.12,
          baseX + 5,
          size.height * 0.2,
        )
        ..lineTo(baseX + 12, size.height)
        ..close();
      canvas.drawPath(trunk, trunks);
    }

    final canopy = Paint()
      ..color = const Color(0xFF243A28).withValues(alpha: 0.48);
    final leaves = Path()
      ..moveTo(0, size.height * 0.18)
      ..quadraticBezierTo(
        size.width * 0.18,
        -size.height * 0.04,
        size.width * 0.4,
        size.height * 0.15,
      )
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.25,
        size.width * 0.77,
        size.height * 0.08,
      )
      ..quadraticBezierTo(
        size.width * 0.91,
        -size.height * 0.02,
        size.width,
        size.height * 0.16,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(leaves, canopy);

    final ground = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.72,
        size.width,
        size.height * 0.83,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      ground,
      Paint()..color = const Color(0xFF0A130D).withValues(alpha: 0.72),
    );

    for (final (x, y, radius, phase) in const [
      (0.11, 0.39, 0.9, 0.4),
      (0.28, 0.24, 0.7, 2.2),
      (0.78, 0.34, 1.0, 4.1),
      (0.91, 0.52, 0.7, 5.3),
    ]) {
      final angle = progress * math.pi * 2 + phase;
      final center = Offset(
        size.width * x + math.sin(angle) * 8,
        size.height * y + math.sin(angle * 0.74) * 12,
      );
      final glow = 0.5 + math.sin(angle * 0.8) * 0.5;
      canvas.drawCircle(
        center,
        radius * (4 + glow),
        Paint()
          ..color = TVOYColors.gold.withValues(alpha: 0.08 + glow * 0.08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = TVOYColors.gold.withValues(alpha: 0.48 + glow * 0.3),
      );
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
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: TVOYColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TVOYColors.gold.withValues(alpha: 0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.visibility_outlined, size: 16, color: TVOYColors.gold),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Prototype preview · sample content only',
              style: TextStyle(
                color: TVOYColors.mist,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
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
        'Lanterns are on their way',
        'Loading $screenName…',
        'Show sample',
      ),
      PreviewMode.empty => (
        Icons.nights_stay_outlined,
        'No lanterns yet',
        'The night is patient. This space will fill when something is ready.',
        'Show sample',
      ),
      PreviewMode.error => (
        Icons.cloud_off_outlined,
        'That lantern got lost',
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

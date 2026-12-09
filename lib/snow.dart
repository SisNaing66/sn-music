import 'dart:math';
import 'package:flutter/material.dart';
import 'store.dart';

class _Flake {
  _Flake(Random r)
      : x = r.nextDouble(),
        y = r.nextDouble(),
        radius = 1.1 + r.nextDouble() * r.nextDouble() * 3.2,
        // Whole numbers of cycles per loop make the loop seamless.
        fall = 4 + r.nextInt(9),
        sway = 2 + r.nextInt(6),
        phase = r.nextDouble() * 2 * pi,
        amount = 0.01 + r.nextDouble() * 0.03;
  final double x, y, radius, phase, amount;
  final int fall, sway;
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.flakes, this.progress) : super(repaint: progress);
  final List<_Flake> flakes;
  final Animation<double> progress;
  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    for (final f in flakes) {
      final x = (f.x + f.amount * sin(2 * pi * f.sway * t + f.phase)) * size.width;
      final y = ((f.y + f.fall * t) % 1) * (size.height + 20) - 10;
      _paint.color = Colors.white.withValues(alpha: 0.35 + f.radius / 4.3 * 0.5);
      canvas.drawCircle(Offset(x, y), f.radius, _paint);
    }
  }

  @override
  bool shouldRepaint(_SnowPainter old) => false;
}

/// Light snow that falls over the whole app. Touches pass through it.
class SnowFall extends StatefulWidget {
  const SnowFall({super.key});
  @override
  State<SnowFall> createState() => _SnowFallState();
}

class _SnowFallState extends State<SnowFall>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller =
      AnimationController(
          vsync: this,
          duration: const Duration(seconds: 60),
          // Keeps moving even when the phone has animations turned off.
          animationBehavior: AnimationBehavior.preserve);
  final flakes = List.generate(75, (i) => _Flake(Random(i * 7919 + 13)));

  void sync() {
    if (store.snow) {
      if (!controller.isAnimating) controller.repeat();
    } else {
      controller.stop();
    }
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    store.addListener(sync);
    if (store.snow) controller.repeat();
  }

  @override
  void dispose() {
    store.removeListener(sync);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!store.snow) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _SnowPainter(flakes, controller),
        ),
      ),
    );
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Particle {
  final double x, vx, vy, size, rotation, rotSpeed;
  final Color color;
  _Particle({
    required this.x,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.rotSpeed,
    required this.color,
  });
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_Particle> _particles = [];
  static const _colors = [
    Color(0xFF0C9944),
    Color(0xFFFF7A1A),
    Color(0xFFF5A623),
    Color(0xFF1E88E5),
    Color(0xFFE0293D),
    Color(0xFF7C4DFF),
  ];

  @override
  void initState() {
    super.initState();
    final rand = math.Random();
    for (int i = 0; i < 32; i++) {
      _particles.add(_Particle(
        x: rand.nextDouble(),
        vx: (rand.nextDouble() - 0.5) * 1.4,
        vy: -1.1 - rand.nextDouble() * 1.3,
        size: 5 + rand.nextDouble() * 5,
        rotation: rand.nextDouble() * math.pi * 2,
        rotSpeed: (rand.nextDouble() - 0.5) * 10,
        color: _colors[rand.nextInt(_colors.length)],
      ));
    }
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(_particles, _controller.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _ConfettiPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    const gravity = 2.1;
    for (final p in particles) {
      final dx = p.x * size.width + p.vx * t * size.width * 0.5;
      final dy = size.height * 0.18 + p.vy * t * size.height * 0.5 + gravity * t * t * size.height * 0.55;
      final opacity = (1 - t).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withOpacity(opacity);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotation + p.rotSpeed * t);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}

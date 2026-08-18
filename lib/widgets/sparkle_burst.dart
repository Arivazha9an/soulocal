import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A quick radial burst of tiny sparkles at a point — used for small,
/// satisfying feedback moments (adding an item, applying a coupon, ticking
/// a quantity up) without pulling in an external animation package.
class SparkleBurst {
  static void show(BuildContext context, Offset center, {Color color = const Color(0xFFFFC107)}) {
    final overlayState = Overlay.of(context);
    final tickerProvider = Navigator.of(context);
    late OverlayEntry entry;
    final rand = math.Random();

    final controller = AnimationController(
      vsync: tickerProvider,
      duration: const Duration(milliseconds: 480),
    );

    final particles = List.generate(7, (i) {
      final angle = (i / 7) * 2 * math.pi + rand.nextDouble() * 0.4;
      final dist = 22.0 + rand.nextDouble() * 14;
      return _Sparkle(angle: angle, distance: dist, size: 3.5 + rand.nextDouble() * 3);
    });

    entry = OverlayEntry(
      builder: (ctx) {
        return AnimatedBuilder(
          animation: controller,
          builder: (ctx, _) {
            final t = Curves.easeOut.transform(controller.value);
            return Stack(
              children: particles.map((p) {
                final dx = math.cos(p.angle) * p.distance * t;
                final dy = math.sin(p.angle) * p.distance * t;
                final opacity = (1 - controller.value).clamp(0.0, 1.0);
                return Positioned(
                  left: center.dx + dx - p.size / 2,
                  top: center.dy + dy - p.size / 2,
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.rotate(
                      angle: p.angle,
                      child: Icon(Icons.auto_awesome, size: p.size * 2.2, color: color),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );

    overlayState.insert(entry);
    controller.forward().whenComplete(() {
      entry.remove();
      controller.dispose();
    });
  }
}

class _Sparkle {
  final double angle;
  final double distance;
  final double size;
  _Sparkle({required this.angle, required this.distance, required this.size});
}

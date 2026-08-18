import 'package:flutter/material.dart';

/// Animates a small circular icon flying in an arc from [from] to [to],
/// mimicking the classic "add to cart" flourish seen in Zomato/Blinkit-style
/// apps. Purely an Overlay-based effect — no extra packages required.
class FlyToCart {
  static void animate(
    BuildContext context, {
    required Offset from,
    required Offset to,
    required IconData icon,
    required Color color,
    VoidCallback? onComplete,
  }) {
    final overlayState = Overlay.of(context);
    final tickerProvider = Navigator.of(context);
    late OverlayEntry entry;

    final controller = AnimationController(
      vsync: tickerProvider,
      duration: const Duration(milliseconds: 600),
    );
    final curved = CurvedAnimation(parent: controller, curve: Curves.easeInCubic);

    entry = OverlayEntry(
      builder: (ctx) {
        return AnimatedBuilder(
          animation: curved,
          builder: (ctx, _) {
            final t = curved.value;
            final control = Offset((from.dx + to.dx) / 2, from.dy - 140);
            final pos = _quadBezier(from, control, to, t);
            final scale = 1.0 - (t * 0.55);
            final opacity = (1 - t * 1.15).clamp(0.0, 1.0);
            return Positioned(
              left: pos.dx - 13,
              top: pos.dy - 13,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale.clamp(0.25, 1.0),
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: color.withOpacity(0.55), blurRadius: 10, spreadRadius: 1),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 14),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    overlayState.insert(entry);
    controller.forward().whenComplete(() {
      entry.remove();
      controller.dispose();
      onComplete?.call();
    });
  }

  static Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final x = (1 - t) * (1 - t) * p0.dx + 2 * (1 - t) * t * p1.dx + t * t * p2.dx;
    final y = (1 - t) * (1 - t) * p0.dy + 2 * (1 - t) * t * p1.dy + t * t * p2.dy;
    return Offset(x, y);
  }
}

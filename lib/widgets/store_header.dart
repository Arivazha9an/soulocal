import 'package:flutter/material.dart';
import '../widgets/store.dart';
import 'app_image.dart';

/// Full store header used as the SliverAppBar's flexibleSpace background.
/// Shows the store image (or a themed icon fallback), logo, name,
/// category, open/closed status, delivery time, minimum order, and
/// rating — all read from [store]. Also renders the Back / Favorite /
/// (optional) Share action row.
class StoreHeader extends StatelessWidget {
  final Store store;
  final bool isFavorite;
  final VoidCallback onBack;
  final VoidCallback onFavoriteToggle;
  final VoidCallback? onShare;

  const StoreHeader({
    super.key,
    required this.store,
    required this.onBack,
    required this.onFavoriteToggle,
    this.isFavorite = false,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Store image (or gradient + icon fallback)
        AppImage(
          source: store.imageUrl,
          fallbackBuilder: (_) => _gradientFallback(),
        ),
        // Darkening scrim so white text/actions stay legible
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.35),
                Colors.black.withOpacity(0.10),
                Colors.black.withOpacity(0.55),
              ],
            ),
          ),
        ),
        // Top action row: Back / Favorite / Share
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                _CircleButton(icon: Icons.arrow_back, onTap: onBack),
                const Spacer(),
                if (onShare != null) ...[
                  _CircleButton(icon: Icons.share_outlined, onTap: onShare!),
                  const SizedBox(width: 8),
                ],
                _CircleButton(
                  icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                  iconColor: isFavorite ? Colors.redAccent : Colors.white,
                  onTap: onFavoriteToggle,
                ),
              ],
            ),
          ),
        ),
        // Bottom info block: logo, name, category, status, delivery, min order, rating
        Positioned(
          left: 16,
          right: 16,
          bottom: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StoreLogo(store: store),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          store.category,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusPill(
                      isOpen: store.isOpen, statusNote: store.statusNote),
                  _InfoPill(
                      icon: Icons.timer_outlined, label: store.deliveryTime),
                  _InfoPill(
                      icon: Icons.shopping_bag_outlined,
                      label: '₹${store.minOrder.toStringAsFixed(0)} min'),
                  _InfoPill(
                      icon: Icons.star_rounded,
                      label: store.rating.toStringAsFixed(1),
                      iconColor: Colors.amber),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _gradientFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [store.iconColor, store.iconColor.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(child: Icon(store.icon, color: Colors.white24, size: 72)),
    );
  }
}

class _StoreLogo extends StatelessWidget {
  final Store store;
  const _StoreLogo({required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AppImage(
        source: store.logoUrl,
        fallbackBuilder: (_) => _iconFallback(),
      ),
    );
  }

  Widget _iconFallback() {
    return Container(
      color: store.iconColor.withOpacity(0.12),
      child: Icon(store.icon, color: store.iconColor, size: 28),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  const _CircleButton(
      {required this.icon, required this.onTap, this.iconColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.28), shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 19),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool isOpen;
  final String? statusNote;
  const _StatusPill({required this.isOpen, this.statusNote});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOpen
            ? Colors.white.withOpacity(0.22)
            : Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'Open Now' : (statusNote ?? 'Closed'),
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  const _InfoPill(
      {required this.icon,
      required this.label,
      this.iconColor = Colors.white70});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: iconColor),
        const SizedBox(width: 3),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

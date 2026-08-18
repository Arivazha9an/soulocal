import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

typedef ImageFallbackBuilder = Widget Function(BuildContext context);

class AppImage extends StatelessWidget {
  final String? source;
  final BoxFit fit;
  final ImageFallbackBuilder fallbackBuilder;
  final WidgetBuilder? placeholderBuilder;

  const AppImage({
    super.key,
    required this.source,
    required this.fallbackBuilder,
    this.fit = BoxFit.cover,
    this.placeholderBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final imageSource = source?.trim();
    if (imageSource == null || imageSource.isEmpty) {
      return fallbackBuilder(context);
    }

    if (imageSource.startsWith('assets/')) {
      return Image.asset(
        imageSource,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => fallbackBuilder(context),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageSource,
      fit: fit,
      placeholder: placeholderBuilder == null
          ? null
          : (context, url) => placeholderBuilder!(context),
      errorWidget: (context, url, error) => fallbackBuilder(context),
    );
  }
}

import 'package:flutter/material.dart';

/// Shows a destination photo from a bundled asset (works offline) or a
/// web URL, with a fallback icon if the image cannot be loaded.
class DestinationImage extends StatelessWidget {
  final String url;
  final double? height;
  const DestinationImage({super.key, required this.url, this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget fallback(BuildContext context, Object error, StackTrace? stack) =>
        Container(
          height: height,
          width: double.infinity,
          color: scheme.surfaceContainerHighest,
          child: Icon(Icons.image_not_supported_outlined,
              size: 40, color: scheme.outline),
        );

    if (url.startsWith('http')) {
      return Image.network(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : SizedBox(
          height: height,
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorBuilder: fallback,
      );
    }

    return Image.asset(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: fallback,
    );
  }
}
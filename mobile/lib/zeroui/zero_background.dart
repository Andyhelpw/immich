import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';

class ZeroBackgroundImage extends StatelessWidget {
  const ZeroBackgroundImage({super.key, required this.settings, required this.filePath});

  final ZeroUiSettings settings;
  final String filePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blur = settings.extras.bgBlur;
    final media = MediaQuery.maybeOf(context);
    final cacheWidth = media == null ? 1080 : (media.size.width * media.devicePixelRatio * 1.15).round();
    Widget image = Image.file(
      File(filePath),
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => ColoredBox(color: theme.colorScheme.surface),
    );
    if (blur > 0) {
      image = Transform.scale(
        scale: 1.12,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blur * 7.0, sigmaY: blur * 7.0, tileMode: TileMode.clamp),
          child: image,
        ),
      );
    }
    final dim = (settings.homeBackgroundDim / 100).clamp(0.0, 0.9).toDouble();
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          image,
          if (dim > 0) ColoredBox(color: theme.colorScheme.surface.withValues(alpha: dim)),
        ],
      ),
    );
  }
}

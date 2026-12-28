import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroUiAppShell extends StatelessWidget {
  const ZeroUiAppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final controller = ZeroUiScope.of(context);
    final settings = controller.settings;
    final extras = settings.extras;
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final baseScale = media.textScaler.scale(14) / 14;
    final scale = baseScale * extras.uiScale / 100;
    final physics = extras.elasticScroll
        ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : const ClampingScrollPhysics();
    final showAllBackground =
        settings.hasBackground && extras.bgScope == ZeroBackgroundScope.all;

    final dark = theme.brightness == Brightness.dark;
    final reduced = zeroIsReducedMotion(
      settings,
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations,
    );
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MediaQuery(
        data: media.copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: media.disableAnimations || reduced,
        ),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(physics: physics),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (showAllBackground)
                ZeroBackgroundImage(settings: settings, filePath: settings.homeBackground)
              else
                ColoredBox(color: theme.colorScheme.surface),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class ZeroBackgroundImage extends StatelessWidget {
  const ZeroBackgroundImage({super.key, required this.settings, required this.filePath});

  final ZeroUiSettings settings;
  final String filePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blur = settings.extras.bgBlur;
    Widget image = Image.file(
      File(filePath),
      fit: BoxFit.cover,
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
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        if (dim > 0) ColoredBox(color: theme.colorScheme.surface.withValues(alpha: dim)),
      ],
    );
  }
}

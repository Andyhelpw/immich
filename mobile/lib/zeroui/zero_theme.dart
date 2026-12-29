import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:immich_mobile/theme/theme_data.dart';
import 'package:immich_mobile/zeroui/zero_background.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_strings.dart';

const Color _zeroLightSurface = Color(0xFFF5F5F7);
const Color _zeroLightOnSurface = Color(0xFF111113);
const Color _zeroLightOnSurfaceVariant = Color(0xFF6E6E76);
const Color _zeroDarkSurface = Color(0xFF000000);
const Color _zeroDarkOnSurface = Color(0xFFF2F2F7);
const Color _zeroDarkOnSurfaceVariant = Color(0xFF9E9EA7);

Color _darken(Color color) => Color.lerp(color, Colors.black, 0.45)!;

DynamicSchemeVariant _variantOf(ZeroPaletteStyle style) {
  return switch (style) {
    ZeroPaletteStyle.tonalSpot => DynamicSchemeVariant.tonalSpot,
    ZeroPaletteStyle.neutral => DynamicSchemeVariant.neutral,
    ZeroPaletteStyle.vibrant => DynamicSchemeVariant.vibrant,
    ZeroPaletteStyle.expressive => DynamicSchemeVariant.expressive,
    ZeroPaletteStyle.rainbow => DynamicSchemeVariant.rainbow,
    ZeroPaletteStyle.fruitSalad => DynamicSchemeVariant.fruitSalad,
    ZeroPaletteStyle.monochrome => DynamicSchemeVariant.monochrome,
    ZeroPaletteStyle.fidelity => DynamicSchemeVariant.fidelity,
    ZeroPaletteStyle.content => DynamicSchemeVariant.content,
    ZeroPaletteStyle.cmf => DynamicSchemeVariant.expressive,
  };
}

ColorScheme zeroSchemeFromSeed({
  required Color seed,
  required Brightness brightness,
  required ZeroPaletteStyle style,
  required ZeroColorSpec colorSpec,
}) {
  final spec = colorSpec.resolve(style, systemSupports2025: false);
  final contrast = switch (spec) {
    2025 => 0.1,
    2026 => 0.2,
    _ => 0.0,
  };
  return ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: _variantOf(style),
    contrastLevel: contrast,
  );
}

ColorScheme zeroApplyMiuixSurfaces(ColorScheme base, {required bool pureBlack, bool tinted = false, Color? tintColor}) {
  final dark = base.brightness == Brightness.dark;
  Color tint(Color color, double alpha) => tinted && tintColor != null
      ? Color.alphaBlend(tintColor.withValues(alpha: alpha), color)
      : color;
  ColorScheme scheme;
  if (!dark) {
    scheme = base.copyWith(
      surface: tint(_zeroLightSurface, 0.06),
      surfaceDim: tint(const Color(0xFFE6E6EB), 0.06),
      surfaceBright: tint(Colors.white, 0.03),
      surfaceContainerLowest: tint(Colors.white, 0.02),
      surfaceContainerLow: tint(Colors.white, 0.03),
      surfaceContainer: tint(Colors.white, 0.04),
      surfaceContainerHigh: tint(const Color(0xFFEFEFF3), 0.05),
      surfaceContainerHighest: tint(const Color(0xFFE6E6EC), 0.06),
      onSurface: _zeroLightOnSurface,
      onSurfaceVariant: _zeroLightOnSurfaceVariant,
      outline: const Color(0xFFC7C7CE),
      outlineVariant: tint(const Color(0xFFE3E3E8), 0.05),
      surfaceTint: Colors.transparent,
    );
  } else {
    scheme = base.copyWith(
      surface: tint(_zeroDarkSurface, 0.16),
      surfaceDim: tint(_zeroDarkSurface, 0.16),
      surfaceBright: tint(const Color(0xFF2C2C2E), 0.12),
      surfaceContainerLowest: tint(const Color(0xFF0A0A0C), 0.14),
      surfaceContainerLow: tint(const Color(0xFF141416), 0.15),
      surfaceContainer: tint(const Color(0xFF1C1C1E), 0.15),
      surfaceContainerHigh: tint(const Color(0xFF242426), 0.14),
      surfaceContainerHighest: tint(const Color(0xFF2C2C2E), 0.13),
      onSurface: _zeroDarkOnSurface,
      onSurfaceVariant: _zeroDarkOnSurfaceVariant,
      outline: tint(const Color(0xFF3A3A3C), 0.1),
      outlineVariant: tint(const Color(0xFF2C2C2E), 0.1),
      surfaceTint: Colors.transparent,
    );
    if (pureBlack) {
      scheme = zeroApplyPureBlack(scheme);
    }
  }
  return scheme;
}

ColorScheme zeroApplyPureBlack(ColorScheme base) {
  if (base.brightness != Brightness.dark) {
    return base;
  }
  return base.copyWith(
    surface: Colors.black,
    surfaceDim: Colors.black,
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: Colors.black,
    surfaceContainer: Colors.black,
    surfaceBright: _darken(base.surfaceBright),
    surfaceContainerHigh: _darken(base.surfaceContainerHigh),
    surfaceContainerHighest: _darken(base.surfaceContainerHighest),
    surfaceTint: Colors.transparent,
  );
}

ColorScheme zeroGenerateScheme({
  required Brightness brightness,
  required ZeroUiSettings settings,
  required ColorScheme fallback,
  ColorScheme? wallpaperScheme,
  Color? backgroundSeed,
}) {
  ColorScheme scheme;
  if (!settings.monet) {
    scheme = fallback;
  } else {
    final key = settings.monetKeyColor;
    final Color seed = switch (key) {
      zeroKeyColorWallpaper => wallpaperScheme?.primary ?? fallback.primary,
      zeroKeyColorBackground => backgroundSeed ?? fallback.primary,
      _ => Color(key),
    };
    scheme = zeroSchemeFromSeed(
      seed: seed,
      brightness: brightness,
      style: settings.monetPaletteStyle,
      colorSpec: settings.colorSpec,
    );
  }
  if (!settings.monet && settings.uiStyle == ZeroUiStyle.miuix) {
    scheme = zeroApplyMiuixSurfaces(scheme, pureBlack: settings.pureBlack);
  } else if (settings.pureBlack && brightness == Brightness.dark) {
    scheme = zeroApplyPureBlack(scheme);
  }
  return scheme;
}

ImmichTheme applyZeroColorsToTheme({
  required ImmichTheme base,
  required ZeroUiSettings settings,
  ColorScheme? wallpaperLight,
  ColorScheme? wallpaperDark,
  Color? backgroundSeed,
}) {
  final light = zeroGenerateScheme(
    brightness: Brightness.light,
    settings: settings,
    fallback: base.light,
    wallpaperScheme: wallpaperLight,
    backgroundSeed: backgroundSeed,
  );
  final dark = zeroGenerateScheme(
    brightness: Brightness.dark,
    settings: settings,
    fallback: base.dark,
    wallpaperScheme: wallpaperDark,
    backgroundSeed: backgroundSeed,
  );
  return ImmichTheme(light: light, dark: dark);
}

OutlinedBorder zeroShapeBorder(double radius, bool smooth) {
  final borderRadius = BorderRadius.circular(radius);
  return smooth ? ContinuousRectangleBorder(borderRadius: borderRadius) : RoundedRectangleBorder(borderRadius: borderRadius);
}

bool zeroSystemReducedMotion(BuildContext context) {
  return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

bool zeroIsReducedMotion(ZeroUiSettings settings, bool systemReduced) {
  return switch (settings.reduceMotion) {
    ZeroMotionMode.system => systemReduced,
    ZeroMotionMode.reduced => true,
    ZeroMotionMode.full => false,
  };
}

Widget _zeroRouteBackground(PageRoute<dynamic> route, BuildContext context, Widget child) {
  if (!route.opaque) {
    return child;
  }
  final settings = ZeroUiScope.maybeOf(context)?.settings;
  if (settings == null || !settings.hasBackground) {
    return child;
  }
  if (settings.extras.bgScope == ZeroBackgroundScope.all) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ZeroBackgroundImage(settings: settings, filePath: settings.homeBackground),
        child,
      ],
    );
  }
  return ColoredBox(color: Theme.of(context).colorScheme.surface, child: child);
}

class _ZeroWrappedTransitionsBuilder extends PageTransitionsBuilder {
  const _ZeroWrappedTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      _zeroRouteBackground(route, context, child),
    );
  }
}

class ZeroPageTransitionsBuilder extends PageTransitionsBuilder {
  const ZeroPageTransitionsBuilder({required this.transition, required this.reduced});

  final ZeroPageTransition transition;
  final bool reduced;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final content = _zeroRouteBackground(route, context, child);
    if (reduced || route.isFirst) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: content,
      );
    }
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    final slide = SlideTransition(
      position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(curved),
      child: content,
    );
    if (transition == ZeroPageTransition.slide) {
      return slide;
    }
    return FadeTransition(opacity: curved, child: slide);
  }
}

ThemeData applyZeroThemeData({
  required ThemeData base,
  required ZeroUiSettings settings,
  required bool systemReducedMotion,
  required bool hasBackground,
}) {
  final scheme = base.colorScheme;
  final dark = scheme.brightness == Brightness.dark;
  final miuix = settings.uiStyle == ZeroUiStyle.miuix;
  final extras = settings.extras;
  final reduced = zeroIsReducedMotion(settings, systemReducedMotion);
  final smooth = extras.smoothCorners && miuix;
  final cardRadius = miuix ? 20.0 : 16.0;
  final card = miuix ? scheme.surfaceContainer : scheme.surfaceContainerLow;
  final page = scheme.surface;
  final border = zeroShapeBorder(cardRadius, smooth);

  final appBarTitleStyle = base.appBarTheme.titleTextStyle?.copyWith(
    color: scheme.onSurface,
    fontSize: miuix ? 24 : base.appBarTheme.titleTextStyle?.fontSize,
    fontWeight: miuix ? FontWeight.w700 : base.appBarTheme.titleTextStyle?.fontWeight,
    fontFamily: base.textTheme.titleLarge?.fontFamily,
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

  final pageTransitions = PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: _resolveTransitionBuilder(platform, settings, reduced),
    },
  );

  return base.copyWith(
    scaffoldBackgroundColor: hasBackground ? Colors.transparent : (miuix ? page : base.scaffoldBackgroundColor),
    canvasColor: page,
    cardColor: card,
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: border,
      clipBehavior: Clip.antiAlias,
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: hasBackground ? Colors.transparent : (miuix ? page : base.appBarTheme.backgroundColor),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: miuix ? false : base.appBarTheme.centerTitle,
      toolbarHeight: miuix ? (extras.topBar == ZeroTopBarStyle.large ? 60 : 52) : base.appBarTheme.toolbarHeight,
      foregroundColor: scheme.onSurface,
      systemOverlayStyle: overlayStyle,
      iconTheme: IconThemeData(color: scheme.onSurface),
      titleTextStyle: appBarTitleStyle,
      actionsIconTheme: IconThemeData(color: scheme.onSurface),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      alignment: extras.dialogPosition == ZeroDialogPosition.bottom ? Alignment.bottomCenter : Alignment.center,
      insetPadding: extras.dialogPosition == ZeroDialogPosition.bottom
          ? const EdgeInsets.fromLTRB(16, 24, 16, 16)
          : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: extras.dialogPosition == ZeroDialogPosition.bottom
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(miuix ? 28 : 20)),
            )
          : zeroShapeBorder(miuix ? 28 : 20, smooth),
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: scheme.surfaceContainer,
      modalBackgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: zeroShapeBorder(20, smooth),
      textStyle: base.textTheme.bodyMedium?.copyWith(fontSize: 15, color: scheme.onSurface),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      tileColor: miuix ? card : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      horizontalTitleGap: 12,
      visualDensity: extras.listDensity == ZeroListDensity.compact ? VisualDensity.compact : VisualDensity.standard,
      minVerticalPadding: extras.listDensity == ZeroListDensity.compact ? 2 : 10,
      iconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      titleTextStyle: base.textTheme.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w500, color: scheme.onSurface),
      subtitleTextStyle: base.textTheme.bodyMedium?.copyWith(fontSize: 13, color: scheme.onSurfaceVariant, height: 1.3),
      shape: zeroShapeBorder(miuix ? 18 : 12, smooth),
    ),
    dividerTheme: base.dividerTheme.copyWith(
      color: scheme.outlineVariant,
      thickness: 0.6,
      space: 0.6,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5))),
      side: BorderSide(color: scheme.outlineVariant, width: 1.2),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return Colors.transparent;
      }),
      checkColor: WidgetStatePropertyAll(scheme.onPrimary),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return scheme.outline;
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: const WidgetStatePropertyAll(BorderSide.none),
        textStyle: WidgetStatePropertyAll(base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500)),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primaryContainer;
          }
          return scheme.surfaceContainer;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimaryContainer;
          }
          return scheme.onSurfaceVariant;
        }),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      side: BorderSide.none,
      shape: const StadiumBorder(),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      trackHeight: 12,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.primary.withValues(alpha: 0.18),
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      trackShape: const RoundedRectSliderTrackShape(),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return dark ? const Color(0xFFC7C7CC) : Colors.white;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return dark ? const Color(0xFF39393D) : const Color(0xFFE5E5EA);
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: zeroShapeBorder(miuix ? 28 : 20, smooth),
      headerBackgroundColor: Colors.transparent,
      headerForegroundColor: scheme.onSurface,
      todayBorder: BorderSide(color: scheme.primary),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: card,
      elevation: 0,
      shape: zeroShapeBorder(miuix ? 28 : 20, smooth),
      hourMinuteShape: zeroShapeBorder(16, smooth),
      dayPeriodShape: zeroShapeBorder(16, smooth),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(card),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(3),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
        shape: WidgetStatePropertyAll(zeroShapeBorder(miuix ? 20 : 14, smooth)),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: MenuItemButton.styleFrom(
        foregroundColor: scheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: zeroShapeBorder(14, smooth),
        textStyle: base.textTheme.bodyMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      backgroundColor: hasBackground ? scheme.surfaceContainer.withValues(alpha: 0.86) : scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const StadiumBorder(),
      elevation: 0,
      height: 68,
      labelBehavior: extras.navLabels == ZeroNavLabelMode.iconOnly
          ? NavigationDestinationLabelBehavior.alwaysHide
          : extras.navLabels == ZeroNavLabelMode.selectedOnly
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant, size: 24);
      }),
    ),
    navigationRailTheme: base.navigationRailTheme.copyWith(
      backgroundColor: page,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const StadiumBorder(),
      selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      selectedLabelTextStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600, fontSize: 12),
      unselectedLabelTextStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
    ),
    pageTransitionsTheme: pageTransitions,
    textSelectionTheme: base.textSelectionTheme.copyWith(cursorColor: scheme.primary),
  );
}

PageTransitionsBuilder _resolveTransitionBuilder(
  TargetPlatform platform,
  ZeroUiSettings settings,
  bool reduced,
) {
  if (platform == TargetPlatform.android && settings.predictiveBack != ZeroPredictiveBack.off) {
    return _ZeroWrappedTransitionsBuilder(PredictiveBackPageTransitionsBuilder());
  }
  return ZeroPageTransitionsBuilder(
    transition: settings.extras.pageTransition,
    reduced: reduced,
  );
}

extension ZeroUiContext on BuildContext {
  ZeroUiController get zeroController => ZeroUiScope.of(this);
  ZeroUiSettings get zero => ZeroUiScope.of(this).settings;
  ZeroStrings get zeroT => ZeroStrings(zero.language);
  bool get zeroMiuix => zero.uiStyle == ZeroUiStyle.miuix;
  bool get zeroIsDark => Theme.of(this).brightness == Brightness.dark;
  bool get zeroReducedMotion => zeroIsReducedMotion(zero, zeroSystemReducedMotion(this));
  Color get zeroPageColor => Theme.of(this).colorScheme.surface;
  Color get zeroCardColor => Theme.of(this).colorScheme.surfaceContainer;
}

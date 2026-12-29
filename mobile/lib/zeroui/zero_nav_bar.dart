import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroNavBarItem {
  const ZeroNavBarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool enabled;
}

class ZeroBottomNavigationBar extends StatefulWidget {
  const ZeroBottomNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ZeroNavBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<ZeroBottomNavigationBar> createState() => _ZeroBottomNavigationBarState();
}

class _ZeroBottomNavigationBarState extends State<ZeroBottomNavigationBar> {
  double? _dragValue;
  int? _lastNotified;

  void _endDrag() {
    if (_dragValue == null) {
      return;
    }
    setState(() => _dragValue = null);
    _lastNotified = null;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.zero;
    final items = widget.items;
    final selectedIndex = widget.selectedIndex;
    final onSelected = widget.onSelected;
    if (!context.zeroMiuix) {
      return SafeArea(
        top: false,
        child: Material(
          color: Colors.transparent,
          child: NavigationBar(
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            onDestinationSelected: onSelected,
            destinations: [
              for (final item in items)
                NavigationDestination(
                  label: item.label,
                  enabled: item.enabled,
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                ),
            ],
          ),
        ),
      );
    }
    final colors = ZeroColors.of(context);
    final dark = context.zeroIsDark;
    final labelMode = settings.extras.navLabels;
    final showLabels = labelMode != ZeroNavLabelMode.iconOnly;
    final glassMode = zeroEffectiveGlassMode(settings);
    final glass = glassMode != ZeroGlassMode.off;
    final draggable = glassMode == ZeroGlassMode.liquid || glassMode == ZeroGlassMode.hyper;
    final hyper = glassMode == ZeroGlassMode.hyper;
    final intensity = settings.glassIntensity / 100;
    final blurSigma = switch (glassMode) {
      ZeroGlassMode.off => 0.0,
      ZeroGlassMode.frosted => 10.0 * intensity,
      ZeroGlassMode.liquid => 14.0 * intensity,
      ZeroGlassMode.hyper => 18.0 * intensity,
    };
    final liquid = draggable;
    final selectedColor = colors.content.withValues(alpha: dark ? 0.14 : 0.08);
    final buttons = [
      for (var i = 0; i < items.length; i++)
        Expanded(
          child: _ZeroNavButton(
            item: items[i],
            selected: i == selectedIndex,
            labelMode: labelMode,
            selectedColor: selectedColor,
            showSelectedBackground: !draggable,
            onTap: items[i].enabled ? () => onSelected(i) : null,
          ),
        ),
    ];
    Widget barChild = Row(children: buttons);
    if (draggable && items.isNotEmpty) {
      barChild = LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / items.length;
          final value = (_dragValue ?? selectedIndex.toDouble()).clamp(0.0, (items.length - 1).toDouble()).toDouble();
          void updateFromDx(double dx) {
            final raw = (dx / itemWidth) - 0.5;
            final clamped = raw.clamp(0.0, (items.length - 1).toDouble()).toDouble();
            final nearest = clamped.round();
            setState(() => _dragValue = clamped);
            if (nearest != _lastNotified && nearest >= 0 && nearest < items.length && items[nearest].enabled) {
              _lastNotified = nearest;
              zeroHaptic(context);
              onSelected(nearest);
            }
          }

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (details) {
              _lastNotified = selectedIndex;
              updateFromDx(details.localPosition.dx);
            },
            onHorizontalDragUpdate: (details) => updateFromDx(details.localPosition.dx),
            onHorizontalDragEnd: (_) => _endDrag(),
            onHorizontalDragCancel: _endDrag,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedPositioned(
                  duration: _dragValue != null || context.zeroReducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: value * itemWidth,
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.compose(
                        outer: ImageFilter.blur(sigmaX: 3 * intensity, sigmaY: 3 * intensity),
                        inner: ImageFilter.matrix(
                          Float64List.fromList([
                            1.06, 0, 0, 0,
                            0, 1.06, 0, 0,
                            0, 0, 1, 0,
                            0, 0, 0, 1,
                          ]),
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: glassMode == ZeroGlassMode.hyper
                              ? colors.accent.withValues(alpha: 0.16)
                              : Colors.white.withValues(alpha: dark ? 0.12 : 0.34),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.55),
                            width: 0.8,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.42),
                              Colors.white.withValues(alpha: 0.08),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(children: buttons),
              ],
            ),
          );
        },
      );
    }
    Widget content = Container(
      height: showLabels ? (hyper ? 72 : 66) : (hyper ? 64 : 58),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: glass
            ? colors.card.withValues(
                alpha: switch (glassMode) {
                  ZeroGlassMode.frosted => 0.58,
                  ZeroGlassMode.liquid => 0.46,
                  ZeroGlassMode.hyper => 0.4,
                  ZeroGlassMode.off => 1.0,
                },
              )
            : colors.card,
        borderRadius: BorderRadius.circular(32),
        border: glass
            ? Border.all(
                color: Colors.white.withValues(
                  alpha: glassMode == ZeroGlassMode.frosted ? 0.3 : (glassMode == ZeroGlassMode.hyper ? 0.5 : 0.44),
                ),
                width: 1.0,
              )
            : Border.all(color: colors.outline.withValues(alpha: 0.5), width: 0.6),
      ),
      foregroundDecoration: liquid && glass
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: glassMode == ZeroGlassMode.hyper ? 0.34 : 0.26),
                  glassMode == ZeroGlassMode.hyper ? colors.accent.withValues(alpha: 0.14) : Colors.transparent,
                  Colors.white.withValues(alpha: glassMode == ZeroGlassMode.hyper ? 0.12 : 0.1),
                ],
              ),
            )
          : null,
      child: barChild,
    );
    if (glass) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hyper ? 12 : 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: hyper ? double.infinity : 380),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: dark ? 0.35 : 0.1),
                        blurRadius: glass ? 30 : 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZeroNavButton extends StatelessWidget {
  const _ZeroNavButton({
    required this.item,
    required this.selected,
    required this.labelMode,
    required this.selectedColor,
    required this.onTap,
    this.showSelectedBackground = true,
  });

  final ZeroNavBarItem item;
  final bool selected;
  final ZeroNavLabelMode labelMode;
  final Color selectedColor;
  final VoidCallback? onTap;
  final bool showSelectedBackground;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final reduced = context.zeroReducedMotion;
    final showLabel = labelMode == ZeroNavLabelMode.iconAndText ||
        (labelMode == ZeroNavLabelMode.selectedOnly && selected);
    final tint = item.enabled
        ? (selected ? colors.content : colors.muted.withValues(alpha: 0.75))
        : colors.muted.withValues(alpha: 0.3);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: onTap == null
                ? null
                : () {
                    zeroHaptic(context);
                    onTap!();
                  },
            child: AnimatedContainer(
              duration: reduced ? Duration.zero : const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: showLabel ? 54 : 46,
              width: double.infinity,
              decoration: BoxDecoration(
                color: selected && showSelectedBackground ? selectedColor : Colors.transparent,
                borderRadius: BorderRadius.circular(26),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(selected ? item.selectedIcon : item.icon, size: showLabel ? 23 : 25, color: tint),
                  if (showLabel) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: tint),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ZeroNavigationRailView extends StatelessWidget {
  const ZeroNavigationRailView({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ZeroNavBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final settings = context.zero;
    if (!context.zeroMiuix) {
      final labelType = switch (settings.extras.navLabels) {
        ZeroNavLabelMode.iconAndText => NavigationRailLabelType.all,
        ZeroNavLabelMode.selectedOnly => NavigationRailLabelType.selected,
        ZeroNavLabelMode.iconOnly => NavigationRailLabelType.none,
      };
      return SafeArea(
        right: false,
        child: NavigationRail(
          selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
          onDestinationSelected: onSelected,
          labelType: labelType,
          groupAlignment: 0,
          destinations: [
            for (final item in items)
              NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: Text(item.label),
                disabled: !item.enabled,
              ),
          ],
        ),
      );
    }
    final colors = ZeroColors.of(context);
    final dark = context.zeroIsDark;
    final selectedColor = colors.content.withValues(alpha: dark ? 0.14 : 0.08);
    final labelMode = settings.extras.navLabels;
    final glassMode = zeroEffectiveGlassMode(settings);
    final glass = glassMode != ZeroGlassMode.off;
    final intensity = settings.glassIntensity / 100;
    Widget rail = Container(
      width: 72,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: glass
            ? colors.card.withValues(
                alpha: switch (glassMode) {
                  ZeroGlassMode.frosted => 0.58,
                  ZeroGlassMode.liquid => 0.46,
                  ZeroGlassMode.hyper => 0.4,
                  ZeroGlassMode.off => 1.0,
                },
              )
            : colors.card,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: glass
              ? Colors.white.withValues(
                  alpha: glassMode == ZeroGlassMode.frosted ? 0.3 : (glassMode == ZeroGlassMode.hyper ? 0.5 : 0.44),
                )
              : colors.outline.withValues(alpha: 0.5),
          width: glass ? 1.0 : 0.6,
        ),
      ),
      foregroundDecoration:
          glass &&
              (glassMode == ZeroGlassMode.liquid || glassMode == ZeroGlassMode.hyper)
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: glassMode == ZeroGlassMode.hyper ? 0.34 : 0.26),
                  glassMode == ZeroGlassMode.hyper
                      ? colors.accent.withValues(alpha: 0.12)
                      : Colors.transparent,
                  Colors.white.withValues(alpha: glassMode == ZeroGlassMode.hyper ? 0.12 : 0.1),
                ],
              ),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                label: items[i].label,
                child: Tooltip(
                  message: items[i].label,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: items[i].enabled
                          ? () {
                              zeroHaptic(context);
                              onSelected(i);
                            }
                          : null,
                      child: AnimatedContainer(
                        duration: context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 200),
                        width: 52,
                        height: labelMode == ZeroNavLabelMode.iconOnly ? 50 : 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == selectedIndex ? selectedColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              i == selectedIndex ? items[i].selectedIcon : items[i].icon,
                              size: 24,
                              color: i == selectedIndex
                                  ? colors.content
                                  : colors.muted.withValues(alpha: items[i].enabled ? 0.75 : 0.3),
                            ),
                            if (labelMode == ZeroNavLabelMode.iconAndText ||
                                (labelMode == ZeroNavLabelMode.selectedOnly && i == selectedIndex)) ...[
                              const SizedBox(height: 2),
                              Text(
                                items[i].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: i == selectedIndex ? colors.content : colors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (glass) {
      final sigma = intensity * (glassMode == ZeroGlassMode.hyper ? 18 : 12);
      rail = ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: rail,
        ),
      );
    }
    return SafeArea(
      right: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: rail,
        ),
      ),
    );
  }
}

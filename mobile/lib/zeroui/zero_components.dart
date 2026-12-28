import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:immich_mobile/zeroui/zero_app_shell.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroColors {
  const ZeroColors({
    required this.page,
    required this.card,
    required this.content,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.outline,
    required this.danger,
    required this.onDanger,
    required this.success,
  });

  final Color page;
  final Color card;
  final Color content;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color outline;
  final Color danger;
  final Color onDanger;
  final Color success;

  factory ZeroColors.of(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return ZeroColors(
      page: scheme.surface,
      card: scheme.surfaceContainer,
      content: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
      accent: scheme.primary,
      onAccent: scheme.onPrimary,
      accentContainer: scheme.primaryContainer,
      onAccentContainer: scheme.onPrimaryContainer,
      outline: scheme.outlineVariant,
      danger: scheme.error,
      onDanger: scheme.onError,
      success: dark ? const Color(0xFF5BD17F) : const Color(0xFF2FB457),
    );
  }
}

const List<Color> _hues = [
  Color(0xFF3482FF),
  Color(0xFF5B6CF0),
  Color(0xFF8A5CF5),
  Color(0xFFF2508C),
  Color(0xFFF5473B),
  Color(0xFFFF8A00),
  Color(0xFFF2A100),
  Color(0xFF2DBE60),
  Color(0xFF14B0BE),
  Color(0xFF8E9AAF),
];

class ZeroIconSpec {
  const ZeroIconSpec(this.filled, {required this.line, this.hueIndex = 9});

  final IconData filled;
  final IconData line;
  final int hueIndex;

  Color get hue => _hues[hueIndex % _hues.length];
}

void zeroHaptic(BuildContext context, {bool impact = false}) {
  if (!context.zero.extras.haptics) {
    return;
  }
  if (impact) {
    HapticFeedback.lightImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}

class ZeroPreferenceIcon extends StatelessWidget {
  const ZeroPreferenceIcon({super.key, required this.spec});

  final ZeroIconSpec spec;

  @override
  Widget build(BuildContext context) {
    final style = context.zero.iconStyle;
    final colors = ZeroColors.of(context);
    final iconData = style == ZeroIconStyle.line ? spec.line : spec.filled;
    if (style == ZeroIconStyle.colorful) {
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: spec.hue, borderRadius: BorderRadius.circular(9)),
          child: Icon(iconData, size: 19, color: Colors.white),
        ),
      );
    }
    final tinted = style == ZeroIconStyle.tinted;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Icon(
        iconData,
        size: 24,
        color: tinted ? colors.accent : (context.zeroMiuix ? colors.content : colors.muted),
      ),
    );
  }
}

class ZeroCard extends StatelessWidget {
  const ZeroCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.radius,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double? radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final settings = context.zero;
    final colors = ZeroColors.of(context);
    final smooth = settings.extras.smoothCorners;
    final resolvedRadius = radius ?? (context.zeroMiuix ? 20.0 : 16.0);
    final shape = zeroShapeBorder(resolvedRadius, smooth);
    final liquidBorderRadius = BorderRadius.circular(resolvedRadius);
    final liquidSide = BorderSide(color: Colors.white.withValues(alpha: 0.28), width: 0.8);
    final liquidShape = smooth
        ? ContinuousRectangleBorder(borderRadius: liquidBorderRadius, side: liquidSide)
        : RoundedRectangleBorder(borderRadius: liquidBorderRadius, side: liquidSide);
    final cardColor = color ?? colors.card;
    final glass = settings.hasBackground && settings.extras.bgCards != ZeroCardMaterial.solid && color == null;
    final liquid = settings.extras.bgCards == ZeroCardMaterial.liquid || settings.extras.bgCards == ZeroCardMaterial.hyper;
    final intensity = settings.glassIntensity / 100;
    final blurSigma = switch (settings.extras.bgCards) {
      ZeroCardMaterial.blur => 10.0 * intensity,
      ZeroCardMaterial.liquid => 18.0 * intensity,
      ZeroCardMaterial.hyper => 24.0 * intensity,
      ZeroCardMaterial.solid => 0.0,
    };
    final tintAlpha = settings.extras.bgCards == ZeroCardMaterial.blur ? 0.74 : 0.62;

    Widget content = Padding(padding: padding, child: child);
    if (glass) {
      content = Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: ColoredBox(color: cardColor.withValues(alpha: tintAlpha)),
            ),
          ),
          if (liquid)
            Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: liquidShape,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.16),
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.08),
                    ],
                  ),
                ),
              ),
            ),
          content,
        ],
      );
    }
    return Padding(
      padding: margin,
      child: Material(
        color: glass ? Colors.transparent : cardColor,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, customBorder: shape, child: content),
      ),
    );
  }
}

class ZeroSectionTitle extends StatelessWidget {
  const ZeroSectionTitle(this.label, {super.key, this.padding});

  final String label;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(26, 22, 26, 8),
      child: Text(
        label,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.muted),
      ),
    );
  }
}

class ZeroListRow extends StatelessWidget {
  const ZeroListRow({
    super.key,
    required this.title,
    this.summary,
    this.icon,
    this.leading,
    this.endActions,
    this.onTap,
    this.enabled = true,
    this.bottom,
    this.contentPadding,
  });

  final String title;
  final String? summary;
  final ZeroIconSpec? icon;
  final Widget? leading;
  final Widget? endActions;
  final VoidCallback? onTap;
  final bool enabled;
  final Widget? bottom;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final compact = context.zero.extras.listDensity == ZeroListDensity.compact;
    final titleColor = enabled ? colors.content : colors.muted.withValues(alpha: 0.6);
    final row = Padding(
      padding: contentPadding ?? EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 9 : 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ZeroPreferenceIcon(spec: icon!),
          if (leading != null) leading!,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: titleColor, height: 1.25),
                ),
                if (summary != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    summary!,
                    style: TextStyle(fontSize: 13, color: colors.muted.withValues(alpha: enabled ? 1 : 0.6), height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          if (endActions != null) Padding(padding: const EdgeInsets.only(left: 12), child: endActions!),
        ],
      ),
    );
    final tappable = onTap != null && enabled;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: tappable
            ? () {
                zeroHaptic(context);
                onTap!();
              }
            : null,
        child: bottom == null
            ? row
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [row, Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), child: bottom)],
              ),
      ),
    );
  }
}

class ZeroSwitch extends StatelessWidget {
  const ZeroSwitch({super.key, required this.value, required this.onChanged, this.enabled = true});

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = value ? colors.accent : (dark ? const Color(0xFF39393D) : const Color(0xFFE5E5EA));
    return Semantics(
      button: true,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                zeroHaptic(context);
                onChanged(!value);
              }
            : null,
        child: AnimatedContainer(
          duration: context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 180),
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(2),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: enabled ? track : track.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? Colors.white : (dark ? const Color(0xFFC7C7CC) : Colors.white),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 4, offset: const Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}

class ZeroSwitchRow extends StatelessWidget {
  const ZeroSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.summary,
    this.icon,
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final ZeroIconSpec? icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ZeroListRow(
      title: title,
      summary: summary,
      icon: icon,
      enabled: enabled,
      endActions: ZeroSwitch(value: value, onChanged: onChanged, enabled: enabled),
    );
  }
}

class ZeroArrowRow extends StatelessWidget {
  const ZeroArrowRow({
    super.key,
    required this.title,
    this.summary,
    this.icon,
    this.value,
    this.onTap,
    this.trailing,
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final ZeroIconSpec? icon;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    return ZeroListRow(
      title: title,
      summary: summary,
      icon: icon,
      onTap: onTap,
      enabled: enabled,
      endActions:
          trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(value!, style: TextStyle(fontSize: 14, color: colors.muted, fontWeight: FontWeight.w500)),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 22, color: colors.muted),
            ],
          ),
    );
  }
}

class ZeroOptionRow<T> extends StatelessWidget {
  const ZeroOptionRow({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.summary,
    this.icon,
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final ZeroIconSpec? icon;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ZeroArrowRow(
      title: title,
      summary: summary,
      icon: icon,
      enabled: enabled,
      value: labelOf(selected),
      onTap: () async {
        final result = await showZeroOptionPicker<T>(
          context,
          title: title,
          values: values,
          selected: selected,
          labelOf: labelOf,
        );
        if (result != null && result != selected) {
          onChanged(result);
        }
      },
    );
  }
}

class ZeroSliderRow extends StatefulWidget {
  const ZeroSliderRow({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.summary,
    this.icon,
    this.divisions,
    this.valueLabel,
    this.onChangeEnd,
  });

  final String title;
  final String? summary;
  final ZeroIconSpec? icon;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double value)? valueLabel;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  State<ZeroSliderRow> createState() => _ZeroSliderRowState();
}

class _ZeroSliderRowState extends State<ZeroSliderRow> {
  late double _draft = widget.value;

  @override
  void didUpdateWidget(covariant ZeroSliderRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _draft = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final label = widget.valueLabel?.call(_draft) ?? _draft.round().toString();
    return ZeroListRow(
      title: widget.title,
      summary: widget.summary,
      icon: widget.icon,
      endActions: Text(
        label,
        style: TextStyle(fontSize: 14, color: colors.muted, fontWeight: FontWeight.w600),
      ),
      bottom: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 12,
          activeTrackColor: colors.accent,
          inactiveTrackColor: colors.accent.withValues(alpha: 0.18),
          thumbColor: colors.accent,
          overlayColor: colors.accent.withValues(alpha: 0.12),
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          trackShape: const RoundedRectSliderTrackShape(),
          showValueIndicator: ShowValueIndicator.never,
        ),
        child: Slider(
          value: _draft.clamp(widget.min, widget.max).toDouble(),
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          onChanged: (value) {
            setState(() => _draft = value);
            widget.onChanged(value);
          },
          onChangeEnd: (value) {
            zeroHaptic(context);
            widget.onChangeEnd?.call(value);
          },
        ),
      ),
    );
  }
}

class ZeroSegmentedTabs extends StatelessWidget {
  const ZeroSegmentedTabs({super.key, required this.labels, required this.selectedIndex, required this.onSelected});

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = dark ? colors.card : Colors.white;
    final unselectedBg = dark ? const Color(0xFF1C1C1E) : const Color(0xFFEDEDF0);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: unselectedBg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  zeroHaptic(context);
                  onSelected(i);
                },
                child: AnimatedContainer(
                  duration: context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? selectedBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: i == selectedIndex ? FontWeight.w600 : FontWeight.w500,
                      color: i == selectedIndex ? colors.content : colors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ZeroButton extends StatelessWidget {
  const ZeroButton({super.key, required this.label, this.onTap, this.filled = true, this.destructive = false});

  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final background = destructive ? colors.danger : colors.accent;
    final foreground = destructive ? colors.onDanger : colors.onAccent;
    return Material(
      color: filled ? (onTap == null ? background.withValues(alpha: 0.4) : background) : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                zeroHaptic(context);
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: filled ? foreground : (destructive ? colors.danger : colors.accent),
            ),
          ),
        ),
      ),
    );
  }
}

bool zeroGlassActive(ZeroUiSettings settings) {
  return settings.glassMode != ZeroGlassMode.off ||
      (settings.hasBackground && settings.extras.bgCards != ZeroCardMaterial.solid);
}

class ZeroGlassSurface extends StatelessWidget {
  const ZeroGlassSurface({super.key, required this.child, this.borderRadius = const BorderRadius.all(Radius.circular(28))});

  final Widget child;
  final BorderRadius borderRadius;

  static bool activeOf(BuildContext context) {
    final controller = ZeroUiScope.maybeOf(context);
    return controller != null && zeroGlassActive(controller.settings);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ZeroUiScope.maybeOf(context);
    final colors = ZeroColors.of(context);
    if (controller == null || !zeroGlassActive(controller.settings)) {
      return Material(
        color: colors.card,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    }
    final settings = controller.settings;
    final glassMode = settings.glassMode == ZeroGlassMode.off
        ? switch (settings.extras.bgCards) {
            ZeroCardMaterial.solid => ZeroGlassMode.off,
            ZeroCardMaterial.blur => ZeroGlassMode.frosted,
            ZeroCardMaterial.liquid => ZeroGlassMode.liquid,
            ZeroCardMaterial.hyper => ZeroGlassMode.hyper,
          }
        : settings.glassMode;
    final intensity = settings.glassIntensity / 100;
    final sigma = switch (glassMode) {
      ZeroGlassMode.off => 0.0,
      ZeroGlassMode.frosted => 12.0 * intensity,
      ZeroGlassMode.liquid => 20.0 * intensity,
      ZeroGlassMode.hyper => 28.0 * intensity,
    };
    final liquid = glassMode == ZeroGlassMode.liquid || glassMode == ZeroGlassMode.hyper;
    final tint = glassMode == ZeroGlassMode.frosted ? 0.78 : 0.62;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          decoration: BoxDecoration(
            color: colors.card.withValues(alpha: tint),
            borderRadius: borderRadius,
            border: Border.all(
              color: Colors.white.withValues(alpha: liquid ? 0.36 : 0.18),
              width: 0.8,
            ),
          ),
          foregroundDecoration: liquid
              ? BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: glassMode == ZeroGlassMode.hyper ? 0.22 : 0.16),
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.08),
                    ],
                  ),
                )
              : null,
          child: Material(color: Colors.transparent, child: child),
        ),
      ),
    );
  }
}

Future<T?> showZeroPanel<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  Widget? trailing,
}) {
  final settings = context.zero;
  final colors = ZeroColors.of(context);
  final sheet = settings.extras.dialogPosition == ZeroDialogPosition.bottom;
  final smooth = settings.extras.smoothCorners;
  final shape = zeroShapeBorder(28, smooth);
  final duration = context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 220);
  final sheetRadius = const BorderRadius.vertical(top: Radius.circular(28));
  final dialogRadius = BorderRadius.circular(28);
  if (sheet) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      sheetAnimationStyle: AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: ZeroGlassSurface(
            borderRadius: sheetRadius,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: colors.muted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.content),
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65),
                      child: SingleChildScrollView(child: Builder(builder: builder)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black54,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: shape,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ZeroGlassSurface(
          borderRadius: dialogRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.content),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.65),
                    child: SingleChildScrollView(child: Builder(builder: builder)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Future<bool> showZeroConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final result = await showZeroPanel<bool>(
    context,
    title: title,
    builder: (panelContext) {
      final colors = ZeroColors.of(panelContext);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: TextStyle(fontSize: 14, height: 1.4, color: colors.muted)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ZeroButton(label: cancelLabel, filled: false, onTap: () => Navigator.of(panelContext).pop(false)),
              const SizedBox(width: 8),
              ZeroButton(
                label: confirmLabel,
                destructive: destructive,
                onTap: () => Navigator.of(panelContext).pop(true),
              ),
            ],
          ),
        ],
      );
    },
  );
  return result ?? false;
}

Future<T?> showZeroOptionPicker<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T selected,
  required String Function(T value) labelOf,
}) {
  return showZeroPanel<T>(
    context,
    title: title,
    builder: (panelContext) {
      final colors = ZeroColors.of(panelContext);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final value in values)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  zeroHaptic(panelContext);
                  Navigator.of(panelContext).pop(value);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          labelOf(value),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: value == selected ? FontWeight.w600 : FontWeight.w400,
                            color: colors.content,
                          ),
                        ),
                      ),
                      if (value == selected) Icon(Icons.check_rounded, size: 22, color: colors.accent),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class ZeroPageScaffold extends StatelessWidget {
  const ZeroPageScaffold({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final settings = context.zero;
    final colors = ZeroColors.of(context);
    final compact = settings.extras.topBar == ZeroTopBarStyle.compact;
    final blur = settings.extras.topBarBlur;
    final topInset = MediaQuery.paddingOf(context).top;
    final headerChrome = compact ? 58.0 : 104.0;
    final headerHeight = topInset + headerChrome;
    final showingImage = settings.hasBackground && settings.extras.bgScope == ZeroBackgroundScope.all;
    final background = showingImage;
    final headerTint = background ? colors.page.withValues(alpha: blur ? 0.62 : 0.88) : colors.page;
    Widget header = SizedBox(
      height: headerHeight,
      child: Padding(
        padding: EdgeInsets.only(top: topInset, left: 8, right: 12),
        child: compact
            ? Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.content),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.content),
                    ),
                  ),
                  ?trailing,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(Icons.arrow_back_rounded, color: colors.content),
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                      const Spacer(),
                      ?trailing,
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 2),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: colors.content, height: 1.1),
                    ),
                  ),
                ],
              ),
      ),
    );
    final Widget headerLayer = blur
        ? ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: headerTint)),
                  header,
                ],
              ),
            ),
          )
        : ColoredBox(color: headerTint, child: header);
    final scaffold = Scaffold(
      backgroundColor: showingImage ? Colors.transparent : colors.page,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(top: headerHeight + 6, bottom: topInset + 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: children,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: headerLayer,
          ),
        ],
      ),
    );
    if (!showingImage) {
      return scaffold;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ZeroBackgroundImage(settings: settings, filePath: settings.homeBackground),
        scaffold,
      ],
    );
  }
}

class ZeroSettingsTheme extends StatelessWidget {
  const ZeroSettingsTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final controller = ZeroUiScope.maybeOf(context);
    if (controller == null || controller.settings.uiStyle != ZeroUiStyle.miuix) {
      return child;
    }
    final settings = controller.settings;
    final colors = ZeroColors.of(context);
    final base = Theme.of(context);
    final compact = settings.extras.listDensity == ZeroListDensity.compact;
    final shape = zeroShapeBorder(18, settings.extras.smoothCorners);
    return Theme(
      data: base.copyWith(
        listTileTheme: base.listTileTheme.copyWith(
          tileColor: colors.card,
          shape: shape,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          horizontalTitleGap: 12,
          minVerticalPadding: compact ? 4 : 10,
          iconColor: colors.content,
          textColor: colors.content,
          titleTextStyle: base.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colors.content,
          ),
          subtitleTextStyle: base.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: colors.muted,
            height: 1.3,
          ),
          leadingAndTrailingTextStyle: base.textTheme.bodyMedium?.copyWith(color: colors.muted),
        ),
        dividerTheme: base.dividerTheme.copyWith(
          color: Colors.transparent,
          thickness: 0,
          space: 0,
        ),
      ),
      child: child,
    );
  }
}

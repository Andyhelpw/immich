import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/providers/infrastructure/settings.provider.dart';
import 'package:immich_mobile/zeroui/pages/zero_glass_intensity_page.dart';
import 'package:immich_mobile/zeroui/pages/zero_home_background_page.dart';
import 'package:immich_mobile/zeroui/pages/zero_home_cards_page.dart';
import 'package:immich_mobile/zeroui/pages/zero_nav_tabs_page.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_display.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

const _iconMonet = ZeroIconSpec(Icons.auto_awesome_rounded, line: Icons.auto_awesome_outlined, hueIndex: 0);
const _iconKeyColor = ZeroIconSpec(Icons.colorize_rounded, line: Icons.colorize_outlined, hueIndex: 3);
const _iconPalette = ZeroIconSpec(Icons.palette_rounded, line: Icons.palette_outlined, hueIndex: 2);
const _iconColorSpec = ZeroIconSpec(Icons.tune_rounded, line: Icons.tune_outlined, hueIndex: 1);
const _iconPureBlack = ZeroIconSpec(Icons.contrast_rounded, line: Icons.contrast_outlined, hueIndex: 9);
const _iconUiStyle = ZeroIconSpec(Icons.dashboard_customize_rounded, line: Icons.dashboard_customize_outlined, hueIndex: 4);
const _iconMaterial = ZeroIconSpec(Icons.layers_rounded, line: Icons.layers_outlined, hueIndex: 6);
const _iconGlass = ZeroIconSpec(Icons.blur_on_rounded, line: Icons.blur_on_outlined, hueIndex: 5);
const _iconIconStyle = ZeroIconSpec(Icons.emoji_emotions_rounded, line: Icons.emoji_emotions_outlined, hueIndex: 7);
const _iconUiScale = ZeroIconSpec(Icons.format_size_rounded, line: Icons.format_size_outlined, hueIndex: 0);
const _iconListDensity = ZeroIconSpec(Icons.format_list_bulleted_rounded, line: Icons.format_list_bulleted_outlined, hueIndex: 8);
const _iconSmoothCorners = ZeroIconSpec(Icons.crop_square_rounded, line: Icons.crop_square, hueIndex: 2);
const _iconTopBar = ZeroIconSpec(Icons.view_agenda_rounded, line: Icons.view_agenda_outlined, hueIndex: 1);
const _iconTopBarBlur = ZeroIconSpec(Icons.blur_linear_rounded, line: Icons.blur_linear_outlined, hueIndex: 6);
const _iconElasticScroll = ZeroIconSpec(Icons.swap_vert_rounded, line: Icons.swap_vert, hueIndex: 4);
const _iconDialog = ZeroIconSpec(Icons.web_asset_rounded, line: Icons.web_asset_outlined, hueIndex: 9);
const _iconHomeBg = ZeroIconSpec(Icons.image_rounded, line: Icons.image_outlined, hueIndex: 3);
const _iconHomeTitle = ZeroIconSpec(Icons.title_rounded, line: Icons.title_outlined, hueIndex: 0);
const _iconNavTabs = ZeroIconSpec(Icons.horizontal_rule_rounded, line: Icons.horizontal_rule, hueIndex: 4);
const _iconNavLabels = ZeroIconSpec(Icons.label_rounded, line: Icons.label_outlined, hueIndex: 7);
const _iconWideNav = ZeroIconSpec(Icons.tablet_rounded, line: Icons.tablet, hueIndex: 8);
const _iconHomeEdit = ZeroIconSpec(Icons.edit_rounded, line: Icons.edit, hueIndex: 5);
const _iconReduceMotion = ZeroIconSpec(Icons.access_time_rounded, line: Icons.access_time, hueIndex: 6);
const _iconPageTransition = ZeroIconSpec(Icons.swap_horiz_rounded, line: Icons.swap_horiz, hueIndex: 0);
const _iconPredictiveBack = ZeroIconSpec(Icons.arrow_back_rounded, line: Icons.arrow_back, hueIndex: 2);
const _iconHaptics = ZeroIconSpec(Icons.vibration_rounded, line: Icons.vibration_outlined, hueIndex: 7);
const _iconRefreshRate = ZeroIconSpec(Icons.speed_rounded, line: Icons.speed_outlined, hueIndex: 8);
const _iconShare = ZeroIconSpec(Icons.ios_share_rounded, line: Icons.ios_share_outlined, hueIndex: 1);
const _iconImport = ZeroIconSpec(Icons.file_download_rounded, line: Icons.file_download_outlined, hueIndex: 0);
const _iconReset = ZeroIconSpec(Icons.restart_alt_rounded, line: Icons.restart_alt_outlined, hueIndex: 4);

class ZeroThemePage extends ConsumerWidget {
  const ZeroThemePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final extras = settings.extras;
    final themeMode = ref.watch(appConfigProvider.select((config) => config.theme.mode));
    final reduced = context.zeroReducedMotion;
    final colors = ZeroColors.of(context);
    final miuix = settings.uiStyle == ZeroUiStyle.miuix;
    final effectivePalette = settings.monetKeyColor != 0 ? settings.monetPaletteStyle : ZeroPaletteStyle.tonalSpot;
    final specSummary = effectivePalette == ZeroPaletteStyle.cmf
        ? t('color_spec_fixed_2026')
        : (!effectivePalette.supportsSpec2025 ? t('color_spec_fixed_2021') : t('color_spec_sub'));
    final specEnabled = specSummary == t('color_spec_sub');
    final keyPresetIndex = zeroKeyColors.indexWhere((item) => item.argb == settings.monetKeyColor);
    final keySummary = switch (settings.monetKeyColor) {
      zeroKeyColorWallpaper => t('monet_key_color_wallpaper'),
      zeroKeyColorBackground => t('monet_key_color_background'),
      _ => keyPresetIndex >= 0 ? t(zeroKeyColors[keyPresetIndex].labelKey) : t('monet_key_color_custom'),
    };
    final isCustomKey = settings.monetKeyColor != zeroKeyColorWallpaper &&
        settings.monetKeyColor != zeroKeyColorBackground &&
        keyPresetIndex < 0;

    void push(Widget page) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    }

    final refreshLabels = <int, String>{
      kZeroRefreshRateSystem: t('refresh_rate_system'),
      kZeroRefreshRateMax: t('zero_refresh_max'),
      120: t.format('refresh_rate_hz', 120),
      90: t.format('refresh_rate_hz', 90),
      60: t.format('refresh_rate_hz', 60),
    };

    return ZeroPageScaffold(
      title: t('theme_settings'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: _ThemePreview(settings: settings),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ZeroSegmentedTabs(
            labels: [t('follow_system'), t('theme_light'), t('theme_dark')],
            selectedIndex: themeMode.index,
            onSelected: (index) {
              ref.read(settingsProvider).write(.themeMode, ThemeMode.values[index]);
            },
          ),
        ),
        const SizedBox(height: 4),
        ZeroSectionTitle(t('theme_section_color')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroSwitchRow(
                title: t('monet'),
                summary: t('monet_sub'),
                icon: _iconMonet,
                value: settings.monet,
                onChanged: (value) => controller.update((current) => current.copyWith(monet: value)),
              ),
              if (settings.monet) ...[
                ZeroListRow(
                  title: t('monet_key_color'),
                  summary: keySummary,
                  icon: _iconKeyColor,
                  onTap: null,
                  bottom: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _KeySwatch(
                            color: colors.accentContainer,
                            icon: Icons.wallpaper_rounded,
                            selected: settings.monetKeyColor == zeroKeyColorWallpaper,
                            onTap: () => controller.update((current) => current.copyWith(monetKeyColor: zeroKeyColorWallpaper)),
                          ),
                          _KeySwatch(
                            color: controller.backgroundSeed ?? colors.accent,
                            icon: Icons.image_rounded,
                            selected: settings.monetKeyColor == zeroKeyColorBackground,
                            onTap: () => controller.update((current) => current.copyWith(monetKeyColor: zeroKeyColorBackground)),
                          ),
                          for (final preset in zeroKeyColors)
                            _KeySwatch(
                              color: Color(preset.argb),
                              selected: settings.monetKeyColor == preset.argb,
                              onTap: () => controller.update((current) => current.copyWith(monetKeyColor: preset.argb)),
                            ),
                          _KeySwatch(
                            color: isCustomKey ? Color(settings.monetKeyColor) : colors.muted.withValues(alpha: 0.25),
                            icon: isCustomKey ? null : Icons.add_rounded,
                            selected: isCustomKey,
                            onTap: () async {
                              final picked = await _pickCustomColor(context, settings);
                              if (picked != null) {
                                controller.update((current) => current.copyWith(monetKeyColor: picked.toARGB32()));
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ZeroOptionRow<ZeroPaletteStyle>(
                  title: t('monet_palette_style'),
                  summary: null,
                  icon: _iconPalette,
                  values: ZeroPaletteStyle.values,
                  selected: settings.monetPaletteStyle,
                  labelOf: (value) => t(value.labelKey),
                  onChanged: (value) => controller.update((current) => current.copyWith(monetPaletteStyle: value)),
                ),
                ZeroOptionRow<ZeroColorSpec>(
                  title: t('color_spec'),
                  summary: specSummary,
                  icon: _iconColorSpec,
                  values: ZeroColorSpec.values,
                  selected: settings.colorSpec,
                  enabled: specEnabled,
                  labelOf: (value) => t(value.labelKey),
                  onChanged: (value) => controller.update((current) => current.copyWith(colorSpec: value)),
                ),
              ],
              if (themeMode != ThemeMode.light)
                ZeroSwitchRow(
                  title: t('pure_black'),
                  summary: t('pure_black_sub'),
                  icon: _iconPureBlack,
                  value: settings.pureBlack,
                  onChanged: (value) => controller.update((current) => current.copyWith(pureBlack: value)),
                ),
            ],
          ),
        ),
        ZeroSectionTitle(t('theme_section_interface')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroOptionRow<ZeroUiStyle>(
                title: t('ui_style'),
                summary: t('ui_style_sub'),
                icon: _iconUiStyle,
                values: ZeroUiStyle.values,
                selected: settings.uiStyle,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update((current) => current.copyWith(uiStyle: value)),
              ),
              ZeroOptionRow<ZeroIconStyle>(
                title: t('icon_style'),
                summary: t('icon_style_sub'),
                icon: _iconIconStyle,
                values: ZeroIconStyle.values,
                selected: settings.iconStyle,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update((current) => current.copyWith(iconStyle: value)),
              ),
              ZeroSliderRow(
                title: t('ui_scale'),
                summary: t('ui_scale_sub'),
                icon: _iconUiScale,
                value: extras.uiScale.toDouble(),
                min: kZeroUiScaleMin.toDouble(),
                max: kZeroUiScaleMax.toDouble(),
                divisions: kZeroUiScaleMax - kZeroUiScaleMin,
                valueLabel: (value) => '${value.round()}%',
                onChanged: (_) {},
                onChangeEnd: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(uiScale: value.round())),
                ),
              ),
              ZeroOptionRow<ZeroListDensity>(
                title: t('list_density'),
                summary: t('list_density_sub'),
                icon: _iconListDensity,
                values: ZeroListDensity.values,
                selected: extras.listDensity,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(listDensity: value)),
                ),
              ),
              if (miuix) ...[
                ZeroSwitchRow(
                  title: t('smooth_corners'),
                  summary: t('smooth_corners_sub'),
                  icon: _iconSmoothCorners,
                  value: extras.smoothCorners,
                  onChanged: (value) => controller.update(
                    (current) => current.copyWith(extras: current.extras.copyWith(smoothCorners: value)),
                  ),
                ),
                ZeroOptionRow<ZeroTopBarStyle>(
                  title: t('top_bar_style'),
                  summary: t('top_bar_style_sub'),
                  icon: _iconTopBar,
                  values: ZeroTopBarStyle.values,
                  selected: extras.topBar,
                  labelOf: (value) => t(value.labelKey),
                  onChanged: (value) => controller.update(
                    (current) => current.copyWith(extras: current.extras.copyWith(topBar: value)),
                  ),
                ),
                ZeroSwitchRow(
                  title: t('top_bar_blur'),
                  summary: t('top_bar_blur_sub'),
                  icon: _iconTopBarBlur,
                  value: extras.topBarBlur,
                  onChanged: (value) => controller.update(
                    (current) => current.copyWith(extras: current.extras.copyWith(topBarBlur: value)),
                  ),
                ),
              ],
              ZeroSwitchRow(
                title: t('elastic_scroll'),
                summary: t('elastic_scroll_sub'),
                icon: _iconElasticScroll,
                value: extras.elasticScroll,
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(elasticScroll: value)),
                ),
              ),
              if (miuix)
                ZeroOptionRow<ZeroDialogPosition>(
                  title: t('dialog_position'),
                  summary: t('dialog_position_sub'),
                  icon: _iconDialog,
                  values: ZeroDialogPosition.values,
                  selected: extras.dialogPosition,
                  labelOf: (value) => t(value.labelKey),
                  onChanged: (value) => controller.update(
                    (current) => current.copyWith(extras: current.extras.copyWith(dialogPosition: value)),
                  ),
                ),
            ],
          ),
        ),
        if (miuix) ...[
          ZeroSectionTitle(t('glass_section')),
          ZeroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ZeroOptionRow<ZeroGlassMode>(
                  title: t('advanced_material'),
                  summary: t('advanced_material_sub'),
                  icon: _iconMaterial,
                  values: ZeroGlassMode.values,
                  selected: settings.glassMode,
                  labelOf: (value) => t(value.labelKey),
                  onChanged: (value) => controller.update(
                    (current) => current.copyWith(
                      glassMode: value,
                      extras: current.extras.copyWith(bgCards: zeroCardMaterialForGlass(value)),
                    ),
                  ),
                ),
                if (zeroEffectiveGlassMode(settings) != ZeroGlassMode.off)
                  ZeroArrowRow(
                    title: t('glass_intensity'),
                    summary: t('glass_intensity_sub'),
                    icon: _iconGlass,
                    onTap: () => push(const ZeroGlassIntensityPage()),
                  ),
              ],
            ),
          ),
        ],
        ZeroSectionTitle(t('theme_section_home')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroArrowRow(
                title: t('home_bg_title'),
                summary: settings.homeBackground.isEmpty ? t('home_bg_entry_off') : t('home_bg_entry_on'),
                icon: _iconHomeBg,
                onTap: () => push(const ZeroHomeBackgroundPage()),
              ),
              ZeroOptionRow<ZeroHomeTitle>(
                title: t('home_title'),
                summary: t('home_title_sub'),
                icon: _iconHomeTitle,
                values: ZeroHomeTitle.values,
                selected: extras.homeTitle,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(homeTitle: value)),
                ),
              ),
              ZeroArrowRow(
                title: t('home_edit_title'),
                summary: t('home_edit_hint'),
                icon: _iconHomeEdit,
                onTap: () => push(const ZeroHomeCardsPage()),
              ),
              ZeroArrowRow(
                title: t('nav_tabs_title'),
                summary: t('nav_tabs_sub'),
                icon: _iconNavTabs,
                onTap: () => push(const ZeroNavTabsPage()),
              ),
              ZeroOptionRow<ZeroNavLabelMode>(
                title: t('nav_labels'),
                summary: t('nav_labels_sub'),
                icon: _iconNavLabels,
                values: ZeroNavLabelMode.values,
                selected: extras.navLabels,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(navLabels: value)),
                ),
              ),
              ZeroOptionRow<ZeroWideNav>(
                title: t('wide_nav'),
                summary: t('wide_nav_sub'),
                icon: _iconWideNav,
                values: ZeroWideNav.values,
                selected: extras.wideNav,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(wideNav: value)),
                ),
              ),
            ],
          ),
        ),
        ZeroSectionTitle(t('theme_section_motion')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroOptionRow<ZeroMotionMode>(
                title: t('reduce_motion'),
                summary: t('reduce_motion_sub'),
                icon: _iconReduceMotion,
                values: ZeroMotionMode.values,
                selected: settings.reduceMotion,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update((current) => current.copyWith(reduceMotion: value)),
              ),
              ZeroOptionRow<ZeroPageTransition>(
                title: t('page_transition'),
                summary: reduced ? t('page_transition_reduced') : t('page_transition_sub'),
                icon: _iconPageTransition,
                values: ZeroPageTransition.values,
                selected: extras.pageTransition,
                enabled: !reduced,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(pageTransition: value)),
                ),
              ),
              ZeroOptionRow<ZeroPredictiveBack>(
                title: t('predictive_back'),
                summary: t('predictive_back_sub'),
                icon: _iconPredictiveBack,
                values: ZeroPredictiveBack.values,
                selected: settings.predictiveBack,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update((current) => current.copyWith(predictiveBack: value)),
              ),
              ZeroSwitchRow(
                title: t('haptics'),
                summary: t('haptics_sub'),
                icon: _iconHaptics,
                value: extras.haptics,
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(haptics: value)),
                ),
              ),
              ZeroOptionRow<int>(
                title: t('refresh_rate'),
                summary: t('refresh_rate_sub'),
                icon: _iconRefreshRate,
                values: refreshLabels.keys.toList(),
                selected: refreshLabels.containsKey(extras.refreshRate) ? extras.refreshRate : kZeroRefreshRateMax,
                labelOf: (value) => refreshLabels[value] ?? t('zero_refresh_max'),
                onChanged: (value) {
                  controller.update(
                    (current) => current.copyWith(extras: current.extras.copyWith(refreshRate: value)),
                  );
                  zeroApplyRefreshRate(value);
                },
              ),
            ],
          ),
        ),
        ZeroSectionTitle(t('theme_section_manage')),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroArrowRow(
                title: t('share_appearance'),
                summary: t('share_appearance_sub'),
                icon: _iconShare,
                onTap: () => _shareAppearance(context, ref, themeMode),
              ),
              ZeroArrowRow(
                title: t('apply_appearance'),
                summary: t('apply_appearance_sub'),
                icon: _iconImport,
                onTap: () => _applyAppearance(context, ref, themeMode),
              ),
              ZeroArrowRow(
                title: t('reset_appearance'),
                summary: t('reset_appearance_sub'),
                icon: _iconReset,
                onTap: () async {
                  final confirmed = await showZeroConfirmDialog(
                    context,
                    title: t('reset_appearance'),
                    message: t('reset_appearance_confirm'),
                    confirmLabel: t('reset_appearance_action'),
                    cancelLabel: t('cancel'),
                    destructive: true,
                  );
                  if (!confirmed) {
                    return;
                  }
                  await ref.read(settingsProvider).write(.themeMode, ThemeMode.system);
                  controller.update((current) => current.withDefaultAppearance());
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _shareAppearance(BuildContext context, WidgetRef ref, ThemeMode themeMode) async {
  final t = context.zeroT;
  final code = ZeroAppearanceCode.export(context.zero, themeMode.name);
  var copied = false;
  await showZeroPanel<void>(
    context,
    title: t('share_appearance'),
    builder: (panelContext) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final colors = ZeroColors.of(ctx);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: colors.page, borderRadius: BorderRadius.circular(16)),
                child: SelectableText(
                  code,
                  style: TextStyle(fontSize: 13, height: 1.45, color: colors.content),
                ),
              ),
              const SizedBox(height: 10),
              Text(t('share_appearance_note'), style: TextStyle(fontSize: 12, height: 1.4, color: colors.muted)),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ZeroButton(
                  label: copied ? t('share_appearance_copied') : t('share_appearance_copy'),
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    setState(() => copied = true);
                  },
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> _applyAppearance(BuildContext context, WidgetRef ref, ThemeMode themeMode) async {
  final t = context.zeroT;
  final textController = TextEditingController();
  String? error;
  await showZeroPanel<void>(
    context,
    title: t('apply_appearance'),
    builder: (panelContext) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final colors = ZeroColors.of(ctx);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: textController,
                minLines: 2,
                maxLines: 4,
                style: TextStyle(fontSize: 14, color: colors.content),
                decoration: InputDecoration(
                  hintText: t('apply_appearance_hint'),
                  hintStyle: TextStyle(color: colors.muted),
                  filled: true,
                  fillColor: colors.page,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.accent),
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: TextStyle(fontSize: 12, color: colors.danger)),
              ],
              const SizedBox(height: 10),
              Text(t('apply_appearance_note'), style: TextStyle(fontSize: 12, height: 1.4, color: colors.muted)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ZeroButton(
                    label: t('cancel'),
                    filled: false,
                    onTap: () => Navigator.of(panelContext).pop(),
                  ),
                  const SizedBox(width: 8),
                  ZeroButton(
                    label: t('apply_appearance_action'),
                    onTap: () {
                      final applied = ZeroAppearanceCode.apply(context.zero, textController.text);
                      if (applied == null) {
                        setState(() => error = t('zero_invalid_code'));
                        return;
                      }
                      final mode = switch (applied.themeMode) {
                        'light' => ThemeMode.light,
                        'dark' => ThemeMode.dark,
                        'system' => ThemeMode.system,
                        _ => themeMode,
                      };
                      ref.read(settingsProvider).write(.themeMode, mode);
                      context.zeroController.replace(applied.settings);
                      Navigator.of(panelContext).pop();
                    },
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
  textController.dispose();
}

Future<Color?> _pickCustomColor(BuildContext context, ZeroUiSettings settings) async {
  final t = context.zeroT;
  final initial = settings.monetKeyColor != zeroKeyColorWallpaper &&
          settings.monetKeyColor != zeroKeyColorBackground
      ? Color(settings.monetKeyColor)
      : Color(defaultCustomKeyColor);
  var picked = HSVColor.fromColor(initial);
  final result = await showZeroPanel<Color>(
    context,
    title: t('monet_custom_color_title'),
    builder: (panelContext) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final colors = ZeroColors.of(ctx);
          Widget slider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
            return Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(label, style: TextStyle(fontSize: 13, color: colors.muted)),
                ),
                Expanded(
                  child: Slider(value: value, min: min, max: max, onChanged: onChanged),
                ),
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 72,
                decoration: BoxDecoration(
                  color: picked.toColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 12),
              slider('H', picked.hue, 0, 360, (value) => setState(() => picked = picked.withHue(value))),
              slider('S', picked.saturation, 0, 1, (value) => setState(() => picked = picked.withSaturation(value))),
              slider('V', picked.value, 0, 1, (value) => setState(() => picked = picked.withValue(value))),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ZeroButton(
                    label: t('cancel'),
                    filled: false,
                    onTap: () => Navigator.of(panelContext).pop(),
                  ),
                  const SizedBox(width: 8),
                  ZeroButton(
                    label: t('ok'),
                    onTap: () => Navigator.of(panelContext).pop(picked.toColor()),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
  return result;
}

class _KeySwatch extends StatelessWidget {
  const _KeySwatch({required this.color, this.icon, required this.selected, required this.onTap});

  final Color color;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final foreground = ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : Colors.black;
    return GestureDetector(
      onTap: () {
        zeroHaptic(context);
        onTap();
      },
      child: AnimatedContainer(
        duration: context.zeroReducedMotion ? Duration.zero : const Duration(milliseconds: 160),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? colors.accent : colors.outline.withValues(alpha: 0.7),
            width: selected ? 3 : 1,
          ),
        ),
        child: selected && icon == null
            ? Icon(Icons.check_rounded, size: 18, color: foreground)
            : icon != null
            ? Icon(icon, size: 18, color: selected ? foreground : colors.content.withValues(alpha: 0.75))
            : null,
      ),
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.settings});

  final ZeroUiSettings settings;

  @override
  Widget build(BuildContext context) {
    final colors = ZeroColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final card = scheme.surfaceContainer;
    final radius = settings.extras.smoothCorners ? 26.0 : 22.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 214),
        child: AspectRatio(
          aspectRatio: 0.6,
          child: Container(
            decoration: BoxDecoration(
              color: colors.page,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: colors.outline.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: context.zeroIsDark ? 0.4 : 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Immich',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.content),
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(color: colors.accent, shape: BoxShape.circle),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              height: 68,
                              decoration: BoxDecoration(
                                color: colors.accentContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Icon(Icons.check_circle_rounded, color: colors.accent, size: 34),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: card,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: card,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (var i = 0; i < 2; i++) ...[
                        Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 9),
                          child: Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(color: colors.content, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 7),
                              Container(
                                width: 58,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: colors.muted.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
                Center(
                  child: Container(
                    width: 120,
                    height: 30,
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outline.withValues(alpha: 0.5)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Container(
                          width: 32,
                          height: 20,
                          decoration: BoxDecoration(
                            color: colors.accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.grid_view_rounded, size: 12, color: colors.accent),
                        ),
                        Icon(Icons.search_rounded, size: 12, color: colors.muted),
                        Icon(Icons.settings_rounded, size: 12, color: colors.muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

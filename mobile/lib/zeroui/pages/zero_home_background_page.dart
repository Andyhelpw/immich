import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:immich_mobile/zeroui/zero_background.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroHomeBackgroundPage extends StatefulWidget {
  const ZeroHomeBackgroundPage({super.key});

  @override
  State<ZeroHomeBackgroundPage> createState() => _ZeroHomeBackgroundPageState();
}

class _ZeroHomeBackgroundPageState extends State<ZeroHomeBackgroundPage> {
  bool _busy = false;

  Future<void> _pickImage() async {
    if (_busy) {
      return;
    }
    final t = context.zeroT;
    setState(() => _busy = true);
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2560, imageQuality: 90);
      if (picked == null) {
        return;
      }
      final result = await context.zeroController.importBackground(picked.path);
      if (!mounted) {
        return;
      }
      if (result == null) {
        _toast(t('zero_pick_image_failed'));
      }
    } catch (_) {
      if (mounted) {
        _toast(t('zero_image_picker_unavailable'));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final colors = ZeroColors.of(context);
    final history = settings.homeBackgroundHistory;
    final dimLabels = [t('home_bg_dim_none'), t('home_bg_dim_light'), t('home_bg_dim_medium'), t('home_bg_dim_heavy')];
    final blurLabels = [t('home_bg_dim_none'), t('home_bg_blur_light'), t('home_bg_blur_medium'), t('home_bg_blur_strong')];

    return ZeroPageScaffold(
      title: t('home_bg_title'),
      trailing: _busy
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : null,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 170,
              child: settings.hasBackground
                  ? ZeroBackgroundImage(settings: settings, filePath: settings.homeBackground)
                  : ColoredBox(
                      color: colors.card,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wallpaper_rounded, size: 42, color: colors.muted),
                            const SizedBox(height: 8),
                            Text(
                              t('home_bg_entry_off'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ZeroArrowRow(
                title: t('home_bg_pick'),
                summary: t('home_bg_pick_sub'),
                icon: const ZeroIconSpec(Icons.add_photo_alternate_rounded, line: Icons.add_photo_alternate_outlined, hueIndex: 0),
                onTap: _pickImage,
              ),
              if (settings.hasBackground)
                ZeroArrowRow(
                  title: t('home_bg_remove'),
                  summary: t('home_bg_remove_sub'),
                  icon: const ZeroIconSpec(Icons.hide_image_rounded, line: Icons.hide_image_outlined, hueIndex: 4),
                  onTap: controller.removeBackground,
                ),
              ZeroOptionRow<ZeroCardMaterial>(
                title: t('home_bg_cards'),
                summary: t('home_bg_cards_sub'),
                icon: const ZeroIconSpec(Icons.layers_rounded, line: Icons.layers_outlined, hueIndex: 6),
                values: ZeroCardMaterial.values,
                selected: settings.extras.bgCards,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(
                    glassMode: zeroGlassModeForCardMaterial(value),
                    extras: current.extras.copyWith(bgCards: value),
                  ),
                ),
              ),
              ZeroOptionRow<ZeroBackgroundScope>(
                title: t('home_bg_scope'),
                summary: t('home_bg_scope_sub'),
                icon: const ZeroIconSpec(Icons.open_in_full_rounded, line: Icons.open_in_full_outlined, hueIndex: 2),
                values: ZeroBackgroundScope.values,
                selected: settings.extras.bgScope,
                labelOf: (value) => t(value.labelKey),
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(bgScope: value)),
                ),
              ),
              ZeroOptionRow<int>(
                title: t('home_bg_dim'),
                summary: t('home_bg_dim_sub'),
                icon: const ZeroIconSpec(Icons.contrast_rounded, line: Icons.contrast_outlined, hueIndex: 9),
                values: kZeroDimLevels,
                selected: kZeroDimLevels.reduce(
                  (a, b) => (a - settings.homeBackgroundDim).abs() <= (b - settings.homeBackgroundDim).abs() ? a : b,
                ),
                labelOf: (value) => dimLabels[kZeroDimLevels.indexOf(value)],
                onChanged: (value) => controller.update((current) => current.copyWith(homeBackgroundDim: value)),
              ),
              ZeroOptionRow<int>(
                title: t('home_bg_blur'),
                summary: t('home_bg_blur_sub'),
                icon: const ZeroIconSpec(Icons.blur_on_rounded, line: Icons.blur_on_outlined, hueIndex: 5),
                values: kZeroBackgroundBlurLevels,
                selected: settings.extras.bgBlur.clamp(0, 3).toInt(),
                labelOf: (value) => blurLabels[value],
                onChanged: (value) => controller.update(
                  (current) => current.copyWith(extras: current.extras.copyWith(bgBlur: value)),
                ),
              ),
            ],
          ),
        ),
        ZeroSectionTitle(t('home_bg_history')),
        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 4, 26, 16),
            child: Text(
              t('home_bg_history_empty'),
              style: TextStyle(fontSize: 13, height: 1.5, color: colors.muted),
            ),
          )
        else ...[
          ZeroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final path in history)
                  ZeroListRow(
                    title: path == settings.homeBackground ? t('home_bg_in_use') : t('home_bg_history'),
                    summary: t('home_bg_history_sub'),
                    leading: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 46,
                          height: 46,
                          child: Image.file(
                            File(path),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: colors.page,
                              child: Icon(Icons.broken_image_outlined, color: colors.muted),
                            ),
                          ),
                        ),
                      ),
                    ),
                    endActions: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (path == settings.homeBackground)
                          Icon(Icons.check_circle_rounded, size: 22, color: colors.accent),
                        IconButton(
                          tooltip: t('delete'),
                          icon: Icon(Icons.delete_outlined, color: colors.muted),
                          onPressed: () async {
                            final confirmed = await showZeroConfirmDialog(
                              context,
                              title: t('home_bg_delete_title'),
                              message: path == settings.homeBackground
                                  ? t('home_bg_delete_current_msg')
                                  : t('home_bg_delete_msg'),
                              confirmLabel: t('home_bg_delete_do'),
                              cancelLabel: t('cancel'),
                              destructive: true,
                            );
                            if (confirmed) {
                              await controller.deleteBackground(path);
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      if (path != settings.homeBackground) {
                        controller.selectBackground(path);
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

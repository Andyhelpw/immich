import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroGlassIntensityPage extends StatelessWidget {
  const ZeroGlassIntensityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.zeroT;
    final controller = context.zeroController;
    final settings = controller.settings;
    final colors = ZeroColors.of(context);
    final intensity = settings.glassIntensity / 100;
    final sigma = intensity * 12;
    return ZeroPageScaffold(
      title: t('glass_intensity'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colors.accent,
                          Color.lerp(colors.accent, colors.success, 0.55) ?? colors.success,
                          colors.accentContainer,
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                            child: Container(
                              width: 210,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.24),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                t('glass_preview_search'),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final icon in [Icons.grid_view_rounded, Icons.search_rounded, Icons.settings_rounded])
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: ClipOval(
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                                      ),
                                      child: Icon(icon, color: Colors.white, size: 22),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ZeroCard(
          padding: EdgeInsets.zero,
          child: ZeroSliderRow(
            title: t('glass_intensity'),
            summary: t('glass_intensity_sub'),
            icon: const ZeroIconSpec(Icons.blur_on_rounded, line: Icons.blur_on_outlined, hueIndex: 5),
            value: settings.glassIntensity.toDouble(),
            min: kZeroGlassIntensityMin.toDouble(),
            max: kZeroGlassIntensityMax.toDouble(),
            divisions: kZeroGlassIntensityMax - kZeroGlassIntensityMin,
            valueLabel: (value) => '${value.round()}%',
            onChanged: (_) {},
            onChangeEnd: (value) => controller.setGlassIntensity(value.round()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 10, 26, 16),
          child: Text(
            t('glass_intensity_desc'),
            style: TextStyle(fontSize: 13, height: 1.5, color: colors.muted),
          ),
        ),
      ],
    );
  }
}

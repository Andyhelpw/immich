import 'package:flutter/material.dart';

import 'package:immich_mobile/zeroui/zero_theme.dart';

class ZeroLoginBackdrop extends StatelessWidget {
  const ZeroLoginBackdrop({super.key});

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: ColoredBox(color: scheme.surface)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.surface,
                    scheme.primaryContainer.withValues(alpha: context.zeroIsDark ? 0.35 : 0.55),
                    scheme.surface,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -60,
            child: _blob(scheme.primary.withValues(alpha: 0.18), 220),
          ),
          Positioned(
            bottom: -60,
            left: -70,
            child: _blob(scheme.tertiary.withValues(alpha: 0.16), 260),
          ),
        ],
      ),
    );
  }
}

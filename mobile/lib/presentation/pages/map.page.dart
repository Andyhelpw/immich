import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/presentation/widgets/map/map.widget.dart';
import 'package:immich_mobile/presentation/widgets/map/map_settings_sheet.dart';
import 'package:immich_mobile/zeroui/zero_components.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

@RoutePage()
class MapPage extends StatelessWidget {
  final LatLng? initialLocation;

  const MapPage({super.key, this.initialLocation});

  Future<void> onSettingsPressed(BuildContext context) {
    return showModalBottomSheet(
      elevation: 0.0,
      showDragHandle: true,
      isScrollControlled: true,
      context: context,
      builder: (_) => const MapSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          MapView(initialLocation: initialLocation),
          Positioned(
            left: 16,
            top: 64,
            child: ZeroGlassSurface(
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  color: ZeroColors.of(context).content,
                  onPressed: () => ContextHelper(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 21),
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 64,
            child: ZeroGlassSurface(
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  color: ZeroColors.of(context).content,
                  onPressed: () => onSettingsPressed(context),
                  icon: const Icon(Icons.more_vert_rounded, size: 22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

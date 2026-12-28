import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/providers/app_settings.provider.dart';
import 'package:immich_mobile/services/app_settings.service.dart';
import 'package:immich_mobile/zeroui/zero_controller.dart';

final hapticFeedbackProvider = StateNotifierProvider<HapticNotifier, void>((ref) {
  return HapticNotifier(ref);
});

class HapticNotifier extends StateNotifier<void> {
  final Ref _ref;

  HapticNotifier(this._ref) : super(null);

  bool get _enabled =>
      _ref.read(appSettingsServiceProvider).getSetting(AppSettingsEnum.enableHapticFeedback) &&
      ZeroUiController.instance.settings.extras.haptics;

  void selectionClick() {
    if (_enabled) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void mediumImpact() {
    if (_enabled) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  void heavyImpact() {
    if (_enabled) {
      unawaited(HapticFeedback.heavyImpact());
    }
  }
}

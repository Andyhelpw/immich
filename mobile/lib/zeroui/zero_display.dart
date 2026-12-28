import 'dart:io';

import 'package:flutter_displaymode/flutter_displaymode.dart';

Future<void> zeroApplyRefreshRate(int preference) async {
  if (!Platform.isAndroid) {
    return;
  }
  try {
    if (preference == 0) {
      return;
    }
    final modes = await FlutterDisplayMode.supported;
    if (modes.isEmpty) {
      return;
    }
    if (preference < 0) {
      await FlutterDisplayMode.setHighRefreshRate();
      return;
    }
    final target = modes.reduce((a, b) {
      final aDiff = (a.refreshRate - preference).abs();
      final bDiff = (b.refreshRate - preference).abs();
      return aDiff <= bDiff ? a : b;
    });
    await FlutterDisplayMode.setPreferredMode(target);
  } catch (_) {}
}

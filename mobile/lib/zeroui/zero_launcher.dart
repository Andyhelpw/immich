import 'dart:io';

import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('app.alextran.immich/zero_launcher');

Future<bool> zeroLauncherVisible() async {
  if (!Platform.isAndroid) {
    return true;
  }
  try {
    return await _channel.invokeMethod<bool>('isVisible') ?? true;
  } catch (_) {
    return true;
  }
}

Future<void> zeroSetLauncherVisible(bool visible) async {
  if (!Platform.isAndroid) {
    return;
  }
  try {
    await _channel.invokeMethod<void>('setVisible', visible);
  } catch (_) {}
}

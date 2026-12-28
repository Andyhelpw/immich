import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:immich_mobile/zeroui/zero_settings.dart';
import 'package:immich_mobile/zeroui/zero_strings.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ZeroUiController extends ChangeNotifier {
  ZeroUiController._();

  static final ZeroUiController instance = ZeroUiController._();

  static const String _settingsFileName = 'zeroui_settings.json';
  static const String _backgroundsDirName = 'zeroui_backgrounds';
  static const String _crashLogFileName = 'zeroui_crash.log';
  static const int _maxBackgroundHistory = 6;

  ZeroUiSettings _settings = const ZeroUiSettings();
  Directory? _directory;
  bool _loaded = false;
  Future<void>? _loading;

  ZeroUiSettings get settings => _settings;
  bool get loaded => _loaded;

  Future<void> load() {
    return _loading ??= _load();
  }

  Future<void> _load() async {
    try {
      ZeroStrings.setSystemLanguage(PlatformDispatcher.instance.locale.languageCode);
    } catch (_) {}
    try {
      _directory = await getApplicationSupportDirectory();
      final file = File(p.join(_directory!.path, _settingsFileName));
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map) {
          _settings = ZeroUiSettings.fromJson(decoded.cast<String, Object?>());
        }
      }
      await _pruneBackgrounds();
    } catch (_) {
      _settings = const ZeroUiSettings();
    }
    _loaded = true;
    notifyListeners();
  }

  void update(ZeroUiSettings Function(ZeroUiSettings current) transform) {
    final next = transform(_settings);
    if (jsonEncode(next.toJson()) == jsonEncode(_settings.toJson())) {
      return;
    }
    _settings = next;
    notifyListeners();
    unawaited(_persist());
  }

  void replace(ZeroUiSettings next) {
    update((_) => next);
  }

  Future<void> _persist() async {
    try {
      final directory = _directory ??= await getApplicationSupportDirectory();
      final file = File(p.join(directory.path, _settingsFileName));
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(_settings.toJson()), flush: true);
      await temp.rename(file.path);
    } catch (_) {}
  }

  Future<Directory> _backgroundsDirectory() async {
    final directory = _directory ??= await getApplicationSupportDirectory();
    final backgrounds = Directory(p.join(directory.path, _backgroundsDirName));
    if (!await backgrounds.exists()) {
      await backgrounds.create(recursive: true);
    }
    return backgrounds;
  }

  Future<void> _pruneBackgrounds() async {
    final directory = _directory;
    if (directory == null) {
      return;
    }
    final backgrounds = Directory(p.join(directory.path, _backgroundsDirName));
    if (!await backgrounds.exists()) {
      return;
    }
    final keep = <String>{
      if (_settings.homeBackground.isNotEmpty) _settings.homeBackground,
      ..._settings.homeBackgroundHistory,
    };
    await for (final entity in backgrounds.list()) {
      if (entity is File && !keep.contains(entity.path)) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  Future<String?> importBackground(String sourcePath) async {
    try {
      final source = File(sourcePath);
      if (!await source.exists()) {
        return null;
      }
      final backgrounds = await _backgroundsDirectory();
      var extension = p.extension(sourcePath).toLowerCase();
      if (extension.isEmpty || extension.length > 6) {
        extension = '.jpg';
      }
      final destination = p.join(
        backgrounds.path,
        'bg_${DateTime.now().microsecondsSinceEpoch}$extension',
      );
      await source.copy(destination);
      final nextHistory = <String>[
        destination,
        ..._settings.homeBackgroundHistory.where((path) => path != destination),
      ];
      update(
        (current) => current.copyWith(
          homeBackground: destination,
          homeBackgroundHistory: nextHistory.take(_maxBackgroundHistory).toList(),
        ),
      );
      await _pruneBackgrounds();
      return destination;
    } catch (_) {
      return null;
    }
  }

  void removeBackground() {
    update((current) => current.copyWith(homeBackground: ''));
  }

  void selectBackground(String path) {
    update((current) => current.copyWith(homeBackground: path));
  }

  Future<void> deleteBackground(String path) async {
    update((current) {
      final history = current.homeBackgroundHistory.where((item) => item != path).toList();
      final currentBackground = current.homeBackground == path ? '' : current.homeBackground;
      return current.copyWith(homeBackground: currentBackground, homeBackgroundHistory: history);
    });
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<void> setGlassIntensity(int percent) {
    update(
      (current) => current.copyWith(
        glassIntensity: percent.clamp(kZeroGlassIntensityMin, kZeroGlassIntensityMax),
      ),
    );
  }

  Future<void> appendCrashLog(Object error, StackTrace stack) async {
    if (!_settings.crashLog) {
      return;
    }
    try {
      final directory = _directory ??= await getApplicationSupportDirectory();
      final file = File(p.join(directory.path, _crashLogFileName));
      await file.writeAsString(
        '${DateTime.now().toIso8601String()} $error\n$stack\n\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {}
  }

  Future<String> readCrashLog() async {
    try {
      final directory = _directory ??= await getApplicationSupportDirectory();
      final file = File(p.join(directory.path, _crashLogFileName));
      if (!await file.exists()) {
        return '';
      }
      return file.readAsString();
    } catch (_) {
      return '';
    }
  }

  Future<void> clearCrashLog() async {
    try {
      final directory = _directory ??= await getApplicationSupportDirectory();
      final file = File(p.join(directory.path, _crashLogFileName));
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}

class ZeroUiScope extends InheritedNotifier<ZeroUiController> {
  const ZeroUiScope({super.key, required ZeroUiController controller, required super.child})
    : super(notifier: controller);

  static ZeroUiController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ZeroUiScope>();
    if (scope?.notifier == null) {
      throw FlutterError('ZeroUiScope is missing above this widget');
    }
    return scope!.notifier!;
  }

  static ZeroUiController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ZeroUiScope>()?.notifier;
  }
}

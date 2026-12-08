import 'dart:async';
import 'package:flutter/services.dart';

/// Safe cross-platform orientation helper that prevents iOS 16+
/// `UISceneErrorDomain Code=101` errors ("None of the requested orientations
/// are supported by the view controller") when switching between disjoint
/// orientation masks (e.g. Portrait <-> Landscape).
class DeviceOrientationHelper {
  DeviceOrientationHelper._();

  static const List<DeviceOrientation> _allVideoOrientations = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const List<DeviceOrientation> _landscapeOrientations = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const List<DeviceOrientation> _portraitOrientations = [
    DeviceOrientation.portraitUp,
  ];

  /// Transitions safely into fullscreen landscape mode.
  static Future<void> enterLandscapeFullScreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Step 1: Unlock both portrait & landscape so UIKit refreshes its cached
    // supportedInterfaceOrientations before geometry update is requested.
    await SystemChrome.setPreferredOrientations(_allVideoOrientations);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    // Step 2: Request landscape (now a supported subset of the view controller).
    await SystemChrome.setPreferredOrientations(_landscapeOrientations);
  }

  /// Transitions safely out of fullscreen landscape back to portrait mode.
  static Future<void> exitLandscapeFullScreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // Step 1: Unlock both portrait & landscape so portrait is supported by VC.
    await SystemChrome.setPreferredOrientations(_allVideoOrientations);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    // Step 2: Rotate cleanly back to portrait.
    await SystemChrome.setPreferredOrientations(_portraitOrientations);
  }

  /// Safely restores default orientations on screen disposal.
  static void restoreOnDispose({required bool wasFullScreen}) {
    unawaited(_restoreAsync(wasFullScreen: wasFullScreen));
  }

  static Future<void> _restoreAsync({required bool wasFullScreen}) async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (wasFullScreen) {
      await SystemChrome.setPreferredOrientations(_allVideoOrientations);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await SystemChrome.setPreferredOrientations(_portraitOrientations);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    // Defer back to Info.plist / OS defaults so future screens aren't restricted.
    await SystemChrome.setPreferredOrientations(const []);
  }
}

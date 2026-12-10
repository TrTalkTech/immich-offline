import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:immich_mobile/fork/gallery_offline/models/launcher_icon_style.dart';
import 'package:immich_mobile/fork/gallery_offline/services/launcher_icon_store.dart';

/// Android activity-alias switch. No-op off Android.
class LauncherIconPlatform {
  static const MethodChannel _channel = MethodChannel('app.alextran.immich.offline/launcher_icon');

  static Future<void> apply(LauncherIconStyle style) async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setStyle', style.wire);
    } on MissingPluginException {
      debugPrint('launcher icon channel is not registered');
    }
  }
}

/// Reads the saved choice and enables the matching alias. Default is monochrome.
Future<void> applyStoredLauncherIcon() async {
  try {
    final style = await LauncherIconStore().load();
    await LauncherIconPlatform.apply(style);
  } catch (error, stack) {
    debugPrint('launcher icon apply failed: $error\n$stack');
  }
}

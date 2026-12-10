import 'dart:convert';
import 'dart:io';

import 'package:immich_mobile/fork/gallery_offline/models/launcher_icon_style.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// JSON file next to the gallery-offline policy. Not an Immich SettingsKey.
class LauncherIconStore {
  LauncherIconStore({Directory? root}) : _rootOverride = root;

  final Directory? _rootOverride;
  static const _rootFolderName = 'fork_gallery_offline';
  static const _fileName = 'launcher_icon.json';

  Future<Directory> _root() async {
    final override = _rootOverride;
    if (override != null) {
      if (!await override.exists()) {
        await override.create(recursive: true);
      }
      return override;
    }
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, _rootFolderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _file() async {
    final root = await _root();
    return File(p.join(root.path, _fileName));
  }

  Future<LauncherIconStyle> load() async {
    final file = await _file();
    if (!await file.exists()) {
      return LauncherIconStyle.fallback;
    }
    try {
      final raw = jsonDecode(await file.readAsString());
      if (raw is Map && raw['style'] is String) {
        return LauncherIconStyle.parse(raw['style'] as String);
      }
    } catch (_) {
      return LauncherIconStyle.fallback;
    }
    return LauncherIconStyle.fallback;
  }

  Future<void> save(LauncherIconStyle style) async {
    final file = await _file();
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert({'style': style.wire}));
  }
}

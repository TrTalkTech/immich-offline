import 'dart:async';

import 'package:flutter/material.dart';
import 'package:immich_mobile/fork/gallery_offline/models/launcher_icon_style.dart';
import 'package:immich_mobile/fork/gallery_offline/services/launcher_icon_platform.dart';
import 'package:immich_mobile/fork/gallery_offline/services/launcher_icon_store.dart';
import 'package:immich_ui/immich_ui.dart';

class LauncherIconSettingsPage extends StatefulWidget {
  const LauncherIconSettingsPage({super.key});

  @override
  State<LauncherIconSettingsPage> createState() => _LauncherIconSettingsPageState();
}

class _LauncherIconSettingsPageState extends State<LauncherIconSettingsPage> {
  final LauncherIconStore _store = LauncherIconStore();
  LauncherIconStyle? _style;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final style = await _store.load();
      if (!mounted) {
        return;
      }
      setState(() {
        _style = style;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error);
    }
  }

  Future<void> _select(LauncherIconStyle style) async {
    setState(() => _style = style);
    await _store.save(style);
    await LauncherIconPlatform.apply(style);
  }

  @override
  Widget build(BuildContext context) {
    final copy = LauncherIconCopy.forLanguage(Localizations.localeOf(context).languageCode);
    return Scaffold(
      appBar: AppBar(centerTitle: false, title: Text(copy.title)),
      body: _error != null
          ? Center(child: Text('${copy.loadError}\n$_error'))
          : _style == null
          ? const Center(child: CircularProgressIndicator())
          : SettingsSubPageScaffold(
              settings: [
                SettingGroupTitle(
                  title: copy.title,
                  subtitle: '${copy.subtitle}\n${copy.monoDetail}. ${copy.originalDetail}.',
                ),
                SettingsRadioListTile<LauncherIconStyle>(
                  groupBy: _style!,
                  groups: [
                    SettingsRadioGroup(title: copy.mono, value: LauncherIconStyle.mono),
                    SettingsRadioGroup(title: copy.original, value: LauncherIconStyle.original),
                  ],
                  onRadioChanged: (value) {
                    if (value == null || value == _style) {
                      return;
                    }
                    unawaited(_select(value));
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(copy.appliedHint, style: Theme.of(context).textTheme.bodySmall),
                ),
              ],
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/fork/gallery_offline/models/launcher_icon_style.dart';
import 'package:immich_mobile/fork/gallery_offline/ui/launcher_icon_settings_page.dart';

/// Settings entry for the monochrome / original launcher icon.
class ForkLauncherIconNavCard extends StatelessWidget {
  const ForkLauncherIconNavCard({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = LauncherIconCopy.forLanguage(Localizations.localeOf(context).languageCode);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: context.colorScheme.surfaceContainer,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
          leading: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              color: context.isDarkTheme ? Colors.black26 : Colors.white.withAlpha(100),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Icon(Icons.contrast, color: context.primaryColor),
          ),
          title: Text(copy.title, style: context.textTheme.titleMedium!.copyWith(color: context.primaryColor)),
          subtitle: Text(copy.subtitle, style: context.textTheme.bodyMedium),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LauncherIconSettingsPage()));
          },
        ),
      ),
    );
  }
}

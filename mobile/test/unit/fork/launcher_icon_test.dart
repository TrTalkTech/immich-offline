import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/fork/gallery_offline/models/launcher_icon_style.dart';
import 'package:immich_mobile/fork/gallery_offline/services/launcher_icon_store.dart';

void main() {
  group('LauncherIconStyle.parse', () {
    test('keeps the two wire values', () {
      expect(LauncherIconStyle.parse('mono'), LauncherIconStyle.mono);
      expect(LauncherIconStyle.parse('original'), LauncherIconStyle.original);
    });

    test('unknown and empty values fall back to monochrome', () {
      expect(LauncherIconStyle.parse(null), LauncherIconStyle.mono);
      expect(LauncherIconStyle.parse(''), LauncherIconStyle.mono);
      expect(LauncherIconStyle.parse('color'), LauncherIconStyle.mono);
    });
  });

  group('LauncherIconCopy', () {
    test('russian locale gets russian settings copy', () {
      final copy = LauncherIconCopy.forLanguage('ru');
      expect(copy.title, 'Значок приложения');
      expect(copy.mono, 'Чёрно-белый');
      expect(copy.original, 'Оригинал');
    });

    test('other locales stay in english', () {
      expect(LauncherIconCopy.forLanguage('en').title, 'App icon');
      expect(LauncherIconCopy.forLanguage('RU').monoDetail, contains('Белый фон'));
    });
  });

  group('LauncherIconStore', () {
    late Directory root;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('launcher_icon_test');
    });

    tearDown(() async {
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    });

    test('defaults to monochrome when the file is missing', () async {
      final style = await LauncherIconStore(root: root).load();
      expect(style, LauncherIconStyle.mono);
    });

    test('round-trips original and ignores a broken file', () async {
      final store = LauncherIconStore(root: root);
      await store.save(LauncherIconStyle.original);
      expect(await store.load(), LauncherIconStyle.original);

      final file = File('${root.path}/launcher_icon.json');
      await file.writeAsString('{');
      expect(await store.load(), LauncherIconStyle.mono);
    });
  });
}

/// Launcher icon choice stored outside Immich settings.
enum LauncherIconStyle {
  mono,
  original;

  static const LauncherIconStyle fallback = LauncherIconStyle.mono;

  String get wire => switch (this) {
    LauncherIconStyle.mono => 'mono',
    LauncherIconStyle.original => 'original',
  };

  static LauncherIconStyle parse(String? raw) {
    return switch (raw) {
      'original' => LauncherIconStyle.original,
      'mono' => LauncherIconStyle.mono,
      _ => LauncherIconStyle.fallback,
    };
  }
}

/// Settings copy. Russian when the app locale is Russian.
class LauncherIconCopy {
  const LauncherIconCopy({
    required this.title,
    required this.subtitle,
    required this.mono,
    required this.monoDetail,
    required this.original,
    required this.originalDetail,
    required this.appliedHint,
    required this.loadError,
  });

  final String title;
  final String subtitle;
  final String mono;
  final String monoDetail;
  final String original;
  final String originalDetail;
  final String appliedHint;
  final String loadError;

  static const LauncherIconCopy ru = LauncherIconCopy(
    title: 'Значок приложения',
    subtitle: 'Чёрно-белый или цветной значок на домашнем экране',
    mono: 'Чёрно-белый',
    monoDetail: 'Белый фон, чёрный значок',
    original: 'Оригинал',
    originalDetail: 'Цветной значок Immich',
    appliedHint: 'Значок на домашнем экране сменится сразу. Оба варианта остаются в приложении.',
    loadError: 'Не удалось прочитать настройку значка',
  );

  static const LauncherIconCopy en = LauncherIconCopy(
    title: 'App icon',
    subtitle: 'Monochrome or the original color icon on the home screen',
    mono: 'Monochrome',
    monoDetail: 'White background, black glyph',
    original: 'Original',
    originalDetail: 'Color Immich icon',
    appliedHint: 'The home screen icon changes immediately. Both icons stay in the app.',
    loadError: 'Could not read the icon setting',
  );

  factory LauncherIconCopy.forLanguage(String languageCode) {
    if (languageCode.toLowerCase().startsWith('ru')) {
      return ru;
    }
    return en;
  }
}

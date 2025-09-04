import 'app_localizations_ru.dart';

// Adds Russian translations for new image-search strings.
class AppLocalizationsRuPlus extends AppLocalizationsRu {
  AppLocalizationsRuPlus([super.locale]);

  @override
  String get tagline => 'Найдите файлы мгновенно.';

  @override
  String get addImage => 'Добавить изображение';
  @override
  String get pickFromFiles => 'Выбрать из файлов';
  @override
  String get takePhoto => 'Сделать фото';
  @override
  String get maintenance => 'Служебные';
  @override
  String get indexNew => 'Индексировать новые';
  @override
  String get rebuildAll => 'Пересобрать все';
  @override
  String get indexNewDesc => 'Добавить новые файлы в индекс';
  @override
  String get rebuildAllDesc => 'Пересоздать индекс всех файлов';
  @override
  String get searchUnavailableHint =>
      'Поиск станет доступен после выбора изображения и индексации файлов.';

  @override
  String get photo => 'Фото';

  @override
  String get clipBuild => 'Создать CLIP индекс';

  @override
  String get clipRebuild => 'Пересобрать CLIP индекс';
}

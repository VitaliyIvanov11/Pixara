// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Pixara';

  @override
  String get searchTitle => 'Поиск по PDF';

  @override
  String get searchHint => 'Например: чертёж детали 6061';

  @override
  String get searchHintStrong => 'Search part drawings…';

  @override
  String get searchAction => 'Найти';

  @override
  String get enterQueryPrompt => 'Введите запрос, чтобы искать в PDF';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get noSnippet => 'Фрагмент недоступен';

  @override
  String get pageAbbrev => 'стр.';

  @override
  String get pdfPlaceholderTitle => 'Заглушка просмотра PDF';

  @override
  String pdfPath(String path) {
    return 'Путь: $path';
  }

  @override
  String pdfOpenAtPage(int page) {
    return 'Открыть на странице: $page';
  }

  @override
  String get pdfPlaceholderDetails =>
      'Позже подключите пакет просмотра PDF (например, pdfx).';

  @override
  String get importTitle => 'Импорт PDF';

  @override
  String get pickPdfs => 'Выбрать PDF';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get targetFolder => 'Целевая папка';

  @override
  String get selectFolder => 'Выберите папку';

  @override
  String get createFolder => 'Создать новую папку';

  @override
  String get add => 'Добавить';

  @override
  String get importAction => 'Импортировать';

  @override
  String importedCount(int count) {
    return 'Импортировано: $count';
  }

  @override
  String get refresh => 'Обновить';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navImport => 'Импорт';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get quickMenuTooltip => 'Быстрое меню';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageLatvian => 'Латышский';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get importStepPick => 'Шаг 1 — Выберите PDF-файлы';

  @override
  String get pickMore => 'Добавить ещё';

  @override
  String get clearSelection => 'Очистить выбор';

  @override
  String get noFilesSelected => 'Файлы не выбраны';

  @override
  String get importStepChooseFolder => 'Шаг 2 — Выберите папку назначения';

  @override
  String get noFolderSelected => 'Выберите или создайте папку';

  @override
  String folderCreated(String name) {
    return 'Папка создана: $name';
  }

  @override
  String get importStepImport => 'Шаг 3 — Импорт';

  @override
  String get importSummaryPlaceholder => 'Выберите файлы и папку для импорта';

  @override
  String willImportCountToFolder(int count, String folder) {
    return 'Будет импортировано: $count в ‘$folder’';
  }

  @override
  String get openLibraryFolder => 'Открыть папку библиотеки';

  @override
  String get invalidFolderName => 'Некорректное имя папки';

  @override
  String get recent => 'Recent';

  @override
  String get folders => 'Folders';

  @override
  String get libraryTitle => 'Библиотека';

  @override
  String get emptyFoldersHint =>
      'Папок пока нет. Создайте на вкладке Импорт и добавьте PDF.';

  @override
  String get emptyPdfsHint => 'В папке нет PDF. Импортируйте файлы.';

  @override
  String get grid => 'Сетка';

  @override
  String get list => 'Список';

  @override
  String get rename => 'Переименовать';

  @override
  String get delete => 'Удалить';

  @override
  String get openInExplorer => 'Открыть в проводнике';

  @override
  String confirmDeleteFolder(String name) {
    return 'Удалить папку ‘$name’? Все файлы внутри будут удалены.';
  }

  @override
  String confirmDeleteFile(String name) {
    return 'Удалить файл ‘$name’?';
  }

  @override
  String get newName => 'Новое имя';

  @override
  String get cancel => 'Отмена';

  @override
  String get ok => 'ОК';

  @override
  String pageOf(int page, int total) {
    return 'Стр. $page из $total';
  }

  @override
  String get addImage => 'Add image';

  @override
  String get pickFromFiles => 'Pick from files';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get indexNew => 'Index new';

  @override
  String get rebuildAll => 'Rebuild all';

  @override
  String get indexNewDesc => 'Add new files to index';

  @override
  String get rebuildAllDesc => 'Rebuild index for all files';

  @override
  String get searchUnavailableHint =>
      'Search becomes available after choosing an image and indexing files.';

  @override
  String get tagline => 'Find your files instantly.';

  @override
  String get photo => 'Photo';

  @override
  String get clipBuild => 'Build CLIP index';

  @override
  String get clipRebuild => 'Rebuild CLIP index';

  @override
  String get searchInPdfs => 'Поиск в PDF документах';

  @override
  String get enterSearchQuery => 'Введите запрос для поиска...';

  @override
  String get searchByText => 'Поиск';

  @override
  String get searchByPhoto => 'По фото';

  @override
  String get tryDifferentQuery =>
      'Попробуйте изменить запрос или воспользуйтесь визуальным поиском';

  @override
  String get importPdfsFirst =>
      '💡 Сначала импортируйте PDF файлы во вкладке \"Импорт\"';

  @override
  String get findFilesInstantly => 'Найдите файлы мгновенно';

  @override
  String get modernSearch => 'Современный поиск';

  @override
  String get visualSearch => 'Визуальный поиск';

  @override
  String get smartLibrary => 'Умная библиотека';

  @override
  String get quickImport => 'Быстрый импорт';

  @override
  String get searchDescription =>
      'Поиск по PDF документам с продвинутым распознаванием текста';

  @override
  String get visualDescription =>
      'Находите документы по изображениям и визуальному сходству';

  @override
  String get libraryDescription =>
      'Организуйте и просматривайте коллекцию документов';

  @override
  String get importDescription =>
      'Добавляйте новые PDF файлы в библиотеку для поиска';

  @override
  String get similarPhotos => 'Похожие фото';

  @override
  String get selectPdf => 'Выбрать PDF';

  @override
  String get similarPhotosNotFound => 'Похожие фото не найдены';

  @override
  String get enhancedSearch => 'Улучшенный поиск';

  @override
  String get advancedSearch => 'Продвинутый поиск';

  @override
  String get pickFromGallery => 'Выбрать из галереи';

  @override
  String get comparingImages => 'Сравниваю изображения...';

  @override
  String get selectImageForSearch =>
      'Выберите изображение для визуального поиска';

  @override
  String get pressFindSimilar => 'Нажмите \'Найти похожие\' для поиска';

  @override
  String foundPages(int count) {
    return 'Найдено $count страниц (отсортировано по схожести)';
  }

  @override
  String get similarity => 'Схожесть';

  @override
  String get keyPointsAnalysis => 'Анализ ключевых точек и форм объектов';

  @override
  String get contoursAnalysis => 'Анализ контуров, цветов и текстур';

  @override
  String get pixelComparison => 'Сравнивает изображения попиксельно';

  @override
  String get findSimilar => 'Найти похожие';
}

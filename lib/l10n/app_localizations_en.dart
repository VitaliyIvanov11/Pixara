// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pixara';

  @override
  String get searchTitle => 'Search PDFs';

  @override
  String get searchHint => 'E.g., part drawing 6061';

  @override
  String get searchHintStrong => 'Search part drawings…';

  @override
  String get searchAction => 'Search';

  @override
  String get enterQueryPrompt => 'Type a query to search in PDFs';

  @override
  String get noResults => 'No results';

  @override
  String get noSnippet => 'No snippet available';

  @override
  String get pageAbbrev => 'p.';

  @override
  String get pdfPlaceholderTitle => 'PDF viewer placeholder';

  @override
  String pdfPath(String path) {
    return 'Path: $path';
  }

  @override
  String pdfOpenAtPage(int page) {
    return 'Open at page: $page';
  }

  @override
  String get pdfPlaceholderDetails =>
      'Integrate a PDF viewer package later (e.g., pdfx).';

  @override
  String get importTitle => 'Import PDFs';

  @override
  String get pickPdfs => 'Select PDFs';

  @override
  String selectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get targetFolder => 'Target folder';

  @override
  String get selectFolder => 'Select folder';

  @override
  String get createFolder => 'Create new folder';

  @override
  String get add => 'Add';

  @override
  String get importAction => 'Import';

  @override
  String importedCount(int count) {
    return 'Imported: $count';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get navSearch => 'Search';

  @override
  String get navImport => 'Import';

  @override
  String get navLibrary => 'Library';

  @override
  String get quickMenuTooltip => 'Quick menu';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageLatvian => 'Latvian';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get importStepPick => 'Step 1 — Select PDF files';

  @override
  String get pickMore => 'Pick more';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get noFilesSelected => 'No files selected';

  @override
  String get importStepChooseFolder => 'Step 2 — Choose destination folder';

  @override
  String get noFolderSelected => 'Select or create a folder';

  @override
  String folderCreated(String name) {
    return 'Folder created: $name';
  }

  @override
  String get importStepImport => 'Step 3 — Import files';

  @override
  String get importSummaryPlaceholder =>
      'Select files and choose a folder to proceed';

  @override
  String willImportCountToFolder(int count, String folder) {
    return 'Will import $count file(s) to ‘$folder’';
  }

  @override
  String get openLibraryFolder => 'Open library folder';

  @override
  String get invalidFolderName => 'Invalid folder name';

  @override
  String get recent => 'Recent';

  @override
  String get folders => 'Folders';

  @override
  String get libraryTitle => 'Library';

  @override
  String get emptyFoldersHint =>
      'No folders yet. Create one on the Import tab and add PDFs.';

  @override
  String get emptyPdfsHint => 'No PDFs in this folder. Import some files.';

  @override
  String get grid => 'Grid';

  @override
  String get list => 'List';

  @override
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get openInExplorer => 'Open in File Manager';

  @override
  String confirmDeleteFolder(String name) {
    return 'Delete folder ‘$name’? All files inside will be removed.';
  }

  @override
  String confirmDeleteFile(String name) {
    return 'Delete file ‘$name’?';
  }

  @override
  String get newName => 'New name';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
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
  String get searchInPdfs => 'Search in PDF documents';

  @override
  String get enterSearchQuery => 'Enter search query...';

  @override
  String get searchByText => 'Search';

  @override
  String get searchByPhoto => 'By Photo';

  @override
  String get tryDifferentQuery =>
      'Try changing your query or use visual search';

  @override
  String get importPdfsFirst =>
      '💡 First import PDF files in the \"Import\" tab';

  @override
  String get findFilesInstantly => 'Find your files instantly';

  @override
  String get modernSearch => 'Modern Search';

  @override
  String get visualSearch => 'Visual Search';

  @override
  String get smartLibrary => 'Smart Library';

  @override
  String get quickImport => 'Quick Import';

  @override
  String get searchDescription =>
      'Search through your PDF documents with advanced text recognition';

  @override
  String get visualDescription =>
      'Find documents using images and visual similarity';

  @override
  String get libraryDescription =>
      'Organize and browse your document collection';

  @override
  String get importDescription =>
      'Add new PDF files to your searchable library';

  @override
  String get similarPhotos => 'Similar Photos';

  @override
  String get selectPdf => 'Select PDF';

  @override
  String get similarPhotosNotFound => 'No similar photos found';

  @override
  String get enhancedSearch => 'Enhanced search';

  @override
  String get advancedSearch => 'Advanced search';

  @override
  String get pickFromGallery => 'Pick from gallery';

  @override
  String get comparingImages => 'Comparing images...';

  @override
  String get selectImageForSearch => 'Select an image for visual search';

  @override
  String get pressFindSimilar => 'Press \'Find similar\' to search';

  @override
  String foundPages(int count) {
    return 'Found $count pages (sorted by similarity)';
  }

  @override
  String get similarity => 'Similarity';

  @override
  String get keyPointsAnalysis => 'Key points and object shapes analysis';

  @override
  String get contoursAnalysis => 'Contours, colors and textures analysis';

  @override
  String get pixelComparison => 'Pixel-by-pixel image comparison';

  @override
  String get findSimilar => 'Find similar';
}

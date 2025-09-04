import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('lv')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pixara'**
  String get appTitle;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search PDFs'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'E.g., part drawing 6061'**
  String get searchHint;

  /// No description provided for @searchHintStrong.
  ///
  /// In en, this message translates to:
  /// **'Search part drawings…'**
  String get searchHintStrong;

  /// No description provided for @searchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchAction;

  /// No description provided for @enterQueryPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type a query to search in PDFs'**
  String get enterQueryPrompt;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noSnippet.
  ///
  /// In en, this message translates to:
  /// **'No snippet available'**
  String get noSnippet;

  /// No description provided for @pageAbbrev.
  ///
  /// In en, this message translates to:
  /// **'p.'**
  String get pageAbbrev;

  /// No description provided for @pdfPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF viewer placeholder'**
  String get pdfPlaceholderTitle;

  /// Shows the file path for the PDF
  ///
  /// In en, this message translates to:
  /// **'Path: {path}'**
  String pdfPath(String path);

  /// No description provided for @pdfOpenAtPage.
  ///
  /// In en, this message translates to:
  /// **'Open at page: {page}'**
  String pdfOpenAtPage(int page);

  /// No description provided for @pdfPlaceholderDetails.
  ///
  /// In en, this message translates to:
  /// **'Integrate a PDF viewer package later (e.g., pdfx).'**
  String get pdfPlaceholderDetails;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import PDFs'**
  String get importTitle;

  /// No description provided for @pickPdfs.
  ///
  /// In en, this message translates to:
  /// **'Select PDFs'**
  String get pickPdfs;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCount(int count);

  /// No description provided for @targetFolder.
  ///
  /// In en, this message translates to:
  /// **'Target folder'**
  String get targetFolder;

  /// No description provided for @selectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select folder'**
  String get selectFolder;

  /// No description provided for @createFolder.
  ///
  /// In en, this message translates to:
  /// **'Create new folder'**
  String get createFolder;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @importedCount.
  ///
  /// In en, this message translates to:
  /// **'Imported: {count}'**
  String importedCount(int count);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get navImport;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @quickMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick menu'**
  String get quickMenuTooltip;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageLatvian.
  ///
  /// In en, this message translates to:
  /// **'Latvian'**
  String get languageLatvian;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @importStepPick.
  ///
  /// In en, this message translates to:
  /// **'Step 1 — Select PDF files'**
  String get importStepPick;

  /// No description provided for @pickMore.
  ///
  /// In en, this message translates to:
  /// **'Pick more'**
  String get pickMore;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @noFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'No files selected'**
  String get noFilesSelected;

  /// No description provided for @importStepChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Step 2 — Choose destination folder'**
  String get importStepChooseFolder;

  /// No description provided for @noFolderSelected.
  ///
  /// In en, this message translates to:
  /// **'Select or create a folder'**
  String get noFolderSelected;

  /// No description provided for @folderCreated.
  ///
  /// In en, this message translates to:
  /// **'Folder created: {name}'**
  String folderCreated(String name);

  /// No description provided for @importStepImport.
  ///
  /// In en, this message translates to:
  /// **'Step 3 — Import files'**
  String get importStepImport;

  /// No description provided for @importSummaryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select files and choose a folder to proceed'**
  String get importSummaryPlaceholder;

  /// No description provided for @willImportCountToFolder.
  ///
  /// In en, this message translates to:
  /// **'Will import {count} file(s) to ‘{folder}’'**
  String willImportCountToFolder(int count, String folder);

  /// No description provided for @openLibraryFolder.
  ///
  /// In en, this message translates to:
  /// **'Open library folder'**
  String get openLibraryFolder;

  /// No description provided for @invalidFolderName.
  ///
  /// In en, this message translates to:
  /// **'Invalid folder name'**
  String get invalidFolderName;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @folders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get folders;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @emptyFoldersHint.
  ///
  /// In en, this message translates to:
  /// **'No folders yet. Create one on the Import tab and add PDFs.'**
  String get emptyFoldersHint;

  /// No description provided for @emptyPdfsHint.
  ///
  /// In en, this message translates to:
  /// **'No PDFs in this folder. Import some files.'**
  String get emptyPdfsHint;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @openInExplorer.
  ///
  /// In en, this message translates to:
  /// **'Open in File Manager'**
  String get openInExplorer;

  /// No description provided for @confirmDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder ‘{name}’? All files inside will be removed.'**
  String confirmDeleteFolder(String name);

  /// No description provided for @confirmDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete file ‘{name}’?'**
  String confirmDeleteFile(String name);

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pageOf(int page, int total);

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImage;

  /// No description provided for @pickFromFiles.
  ///
  /// In en, this message translates to:
  /// **'Pick from files'**
  String get pickFromFiles;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenance;

  /// No description provided for @indexNew.
  ///
  /// In en, this message translates to:
  /// **'Index new'**
  String get indexNew;

  /// No description provided for @rebuildAll.
  ///
  /// In en, this message translates to:
  /// **'Rebuild all'**
  String get rebuildAll;

  /// No description provided for @indexNewDesc.
  ///
  /// In en, this message translates to:
  /// **'Add new files to index'**
  String get indexNewDesc;

  /// No description provided for @rebuildAllDesc.
  ///
  /// In en, this message translates to:
  /// **'Rebuild index for all files'**
  String get rebuildAllDesc;

  /// No description provided for @searchUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Search becomes available after choosing an image and indexing files.'**
  String get searchUnavailableHint;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Find your files instantly.'**
  String get tagline;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @clipBuild.
  ///
  /// In en, this message translates to:
  /// **'Build CLIP index'**
  String get clipBuild;

  /// No description provided for @clipRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild CLIP index'**
  String get clipRebuild;

  /// No description provided for @searchInPdfs.
  ///
  /// In en, this message translates to:
  /// **'Search in PDF documents'**
  String get searchInPdfs;

  /// No description provided for @enterSearchQuery.
  ///
  /// In en, this message translates to:
  /// **'Enter search query...'**
  String get enterSearchQuery;

  /// No description provided for @searchByText.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchByText;

  /// No description provided for @searchByPhoto.
  ///
  /// In en, this message translates to:
  /// **'By Photo'**
  String get searchByPhoto;

  /// No description provided for @tryDifferentQuery.
  ///
  /// In en, this message translates to:
  /// **'Try changing your query or use visual search'**
  String get tryDifferentQuery;

  /// No description provided for @importPdfsFirst.
  ///
  /// In en, this message translates to:
  /// **'💡 First import PDF files in the \"Import\" tab'**
  String get importPdfsFirst;

  /// No description provided for @findFilesInstantly.
  ///
  /// In en, this message translates to:
  /// **'Find your files instantly'**
  String get findFilesInstantly;

  /// No description provided for @modernSearch.
  ///
  /// In en, this message translates to:
  /// **'Modern Search'**
  String get modernSearch;

  /// No description provided for @visualSearch.
  ///
  /// In en, this message translates to:
  /// **'Visual Search'**
  String get visualSearch;

  /// No description provided for @smartLibrary.
  ///
  /// In en, this message translates to:
  /// **'Smart Library'**
  String get smartLibrary;

  /// No description provided for @quickImport.
  ///
  /// In en, this message translates to:
  /// **'Quick Import'**
  String get quickImport;

  /// No description provided for @searchDescription.
  ///
  /// In en, this message translates to:
  /// **'Search through your PDF documents with advanced text recognition'**
  String get searchDescription;

  /// No description provided for @visualDescription.
  ///
  /// In en, this message translates to:
  /// **'Find documents using images and visual similarity'**
  String get visualDescription;

  /// No description provided for @libraryDescription.
  ///
  /// In en, this message translates to:
  /// **'Organize and browse your document collection'**
  String get libraryDescription;

  /// No description provided for @importDescription.
  ///
  /// In en, this message translates to:
  /// **'Add new PDF files to your searchable library'**
  String get importDescription;

  /// No description provided for @similarPhotos.
  ///
  /// In en, this message translates to:
  /// **'Similar Photos'**
  String get similarPhotos;

  /// No description provided for @selectPdf.
  ///
  /// In en, this message translates to:
  /// **'Select PDF'**
  String get selectPdf;

  /// No description provided for @similarPhotosNotFound.
  ///
  /// In en, this message translates to:
  /// **'No similar photos found'**
  String get similarPhotosNotFound;

  /// No description provided for @enhancedSearch.
  ///
  /// In en, this message translates to:
  /// **'Enhanced search'**
  String get enhancedSearch;

  /// No description provided for @advancedSearch.
  ///
  /// In en, this message translates to:
  /// **'Advanced search'**
  String get advancedSearch;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery'**
  String get pickFromGallery;

  /// No description provided for @comparingImages.
  ///
  /// In en, this message translates to:
  /// **'Comparing images...'**
  String get comparingImages;

  /// No description provided for @selectImageForSearch.
  ///
  /// In en, this message translates to:
  /// **'Select an image for visual search'**
  String get selectImageForSearch;

  /// No description provided for @pressFindSimilar.
  ///
  /// In en, this message translates to:
  /// **'Press \'Find similar\' to search'**
  String get pressFindSimilar;

  /// No description provided for @foundPages.
  ///
  /// In en, this message translates to:
  /// **'Found {count} pages (sorted by similarity)'**
  String foundPages(int count);

  /// No description provided for @similarity.
  ///
  /// In en, this message translates to:
  /// **'Similarity'**
  String get similarity;

  /// No description provided for @keyPointsAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Key points and object shapes analysis'**
  String get keyPointsAnalysis;

  /// No description provided for @contoursAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Contours, colors and textures analysis'**
  String get contoursAnalysis;

  /// No description provided for @pixelComparison.
  ///
  /// In en, this message translates to:
  /// **'Pixel-by-pixel image comparison'**
  String get pixelComparison;

  /// No description provided for @findSimilar.
  ///
  /// In en, this message translates to:
  /// **'Find similar'**
  String get findSimilar;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'lv', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'lv':
      return AppLocalizationsLv();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

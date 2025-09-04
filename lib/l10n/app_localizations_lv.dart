// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Latvian (`lv`).
class AppLocalizationsLv extends AppLocalizations {
  AppLocalizationsLv([String locale = 'lv']) : super(locale);

  @override
  String get appTitle => 'Pixara';

  @override
  String get searchTitle => 'Meklēt PDF';

  @override
  String get searchHint => 'Piemēram: detaļas zīmējums 6061';

  @override
  String get searchHintStrong => 'Search part drawings…';

  @override
  String get searchAction => 'Meklēt';

  @override
  String get enterQueryPrompt => 'Ievadiet vaicājumu, lai meklētu PDF';

  @override
  String get noResults => 'Nav rezultātu';

  @override
  String get noSnippet => 'Nav pieejams fragments';

  @override
  String get pageAbbrev => 'lpp.';

  @override
  String get pdfPlaceholderTitle => 'PDF skatītāja vietturis';

  @override
  String pdfPath(String path) {
    return 'Ceļš: $path';
  }

  @override
  String pdfOpenAtPage(int page) {
    return 'Atvērt lapā: $page';
  }

  @override
  String get pdfPlaceholderDetails =>
      'Vēlāk integrējiet PDF skatītāja pakotni (piemēram, pdfx).';

  @override
  String get importTitle => 'Importēt PDF';

  @override
  String get pickPdfs => 'Izvēlēties PDF';

  @override
  String selectedCount(int count) {
    return 'Izvēlēti: $count';
  }

  @override
  String get targetFolder => 'Mērķa mape';

  @override
  String get selectFolder => 'Izvēlēties mapi';

  @override
  String get createFolder => 'Izveidot jaunu mapi';

  @override
  String get add => 'Pievienot';

  @override
  String get importAction => 'Importēt';

  @override
  String importedCount(int count) {
    return 'Importēti: $count';
  }

  @override
  String get refresh => 'Atjaunot';

  @override
  String get navSearch => 'Meklēt';

  @override
  String get navImport => 'Importēt';

  @override
  String get navLibrary => 'Bibliotēka';

  @override
  String get quickMenuTooltip => 'Ātrā izvēlne';

  @override
  String get languageEnglish => 'Angļu';

  @override
  String get languageRussian => 'Krievu';

  @override
  String get languageLatvian => 'Latviešu';

  @override
  String get theme => 'Tēma';

  @override
  String get themeLight => 'Gaišā';

  @override
  String get themeDark => 'Tumšā';

  @override
  String get themeSystem => 'Sistēmas';

  @override
  String get importStepPick => '1. solis — Izvēlēties PDF failus';

  @override
  String get pickMore => 'Pievienot vēl';

  @override
  String get clearSelection => 'Notīrīt izvēli';

  @override
  String get noFilesSelected => 'Nav izvēlēti faili';

  @override
  String get importStepChooseFolder => '2. solis — Izvēlēties mērķa mapi';

  @override
  String get noFolderSelected => 'Izvēlēties vai izveidot mapi';

  @override
  String folderCreated(String name) {
    return 'Mape izveidota: $name';
  }

  @override
  String get importStepImport => '3. solis — Importēt';

  @override
  String get importSummaryPlaceholder =>
      'Izvēlieties failus un mapi, lai turpinātu';

  @override
  String willImportCountToFolder(int count, String folder) {
    return 'Tiks importēti $count faili mapē \'$folder\'';
  }

  @override
  String get openLibraryFolder => 'Atvērt bibliotēkas mapi';

  @override
  String get invalidFolderName => 'Nederīgs mapes nosaukums';

  @override
  String get recent => 'Recent';

  @override
  String get folders => 'Folders';

  @override
  String get libraryTitle => 'Bibliotēka';

  @override
  String get emptyFoldersHint =>
      'Vēl nav mapju. Izveidojiet vienu importēšanas cilnē un pievienojiet PDF.';

  @override
  String get emptyPdfsHint => 'Mapē nav PDF. Importējiet failus.';

  @override
  String get grid => 'Režģis';

  @override
  String get list => 'Saraksts';

  @override
  String get rename => 'Pārdēvēt';

  @override
  String get delete => 'Dzēst';

  @override
  String get openInExplorer => 'Atvērt failu pārvaldniekā';

  @override
  String confirmDeleteFolder(String name) {
    return 'Dzēst mapi \'$name\'? Visi faili tajā tiks noņemti.';
  }

  @override
  String confirmDeleteFile(String name) {
    return 'Dzēst failu \'$name\'?';
  }

  @override
  String get newName => 'Jaunais nosaukums';

  @override
  String get cancel => 'Atcelt';

  @override
  String get ok => 'Labi';

  @override
  String pageOf(int page, int total) {
    return 'Lapa $page no $total';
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
  String get searchInPdfs => 'Meklēt PDF dokumentos';

  @override
  String get enterSearchQuery => 'Ievadiet meklēšanas vaicājumu...';

  @override
  String get searchByText => 'Meklēt';

  @override
  String get searchByPhoto => 'Pēc foto';

  @override
  String get tryDifferentQuery =>
      'Mēģiniet mainīt vaicājumu vai izmantojiet vizuālo meklēšanu';

  @override
  String get importPdfsFirst =>
      '💡 Vispirms importējiet PDF failus cilnē \"Importēt\"';

  @override
  String get findFilesInstantly => 'Atrodiet failus uzreiz';

  @override
  String get modernSearch => 'Mūsdienīga meklēšana';

  @override
  String get visualSearch => 'Vizuālā meklēšana';

  @override
  String get smartLibrary => 'Viedā bibliotēka';

  @override
  String get quickImport => 'Ātrais imports';

  @override
  String get searchDescription =>
      'Meklējiet PDF dokumentos ar uzlabotu teksta atpazīšanu';

  @override
  String get visualDescription =>
      'Atrodiet dokumentus, izmantojot attēlus un vizuālo līdzību';

  @override
  String get libraryDescription =>
      'Organizējiet un pārlūkojiet dokumentu kolekciju';

  @override
  String get importDescription =>
      'Pievienojiet jaunus PDF failus meklējamajā bibliotēkā';

  @override
  String get similarPhotos => 'Līdzīgi foto';

  @override
  String get selectPdf => 'Izvēlēties PDF';

  @override
  String get similarPhotosNotFound => 'Nav atrasti līdzīgi foto';

  @override
  String get enhancedSearch => 'Uzlabota meklēšana';

  @override
  String get advancedSearch => 'Progresīva meklēšana';

  @override
  String get pickFromGallery => 'Izvēlēties no galerējas';

  @override
  String get comparingImages => 'Salīdzinu attēlus...';

  @override
  String get selectImageForSearch => 'Izvēlieties attēlu vizuālajai meklēšanai';

  @override
  String get pressFindSimilar => 'Nospiediet \'Atrast līdzīgus\', lai meklētu';

  @override
  String foundPages(int count) {
    return 'Atrastas $count lapas (kārtotas pēc līdzības)';
  }

  @override
  String get similarity => 'Līdzība';

  @override
  String get keyPointsAnalysis => 'Atslēgas punktu un objektu formu analīze';

  @override
  String get contoursAnalysis => 'Konturu, krāsu un tekstūru analīze';

  @override
  String get pixelComparison => 'Pikseļu līmenī attēlu salīdzināšana';

  @override
  String get findSimilar => 'Atrast līdzīgus';
}

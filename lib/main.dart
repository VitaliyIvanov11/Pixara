import 'package:flutter/material.dart';
import 'ui/search_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pixara/l10n/app_localizations.dart';
import 'data/library_dir.dart';
import 'ui/import_page.dart';
import 'ui/library_page.dart';
import 'ui/pdf_view_page.dart';
import 'ui/search_image_page.dart';
import 'dart:io' show Platform;
import 'package:file_selector/file_selector.dart';
import 'data/library_dir.dart' as libdir;
import 'package:shared_preferences/shared_preferences.dart';
import 'utils/app_notifications.dart';

const String kAppName = 'Pixara';
const String kAppVersion = '0.1.0';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LibraryDir.ensureReady();
  runApp(const PixaraApp());
}

class PixaraApp extends StatefulWidget {
  const PixaraApp({super.key});

  @override
  State<PixaraApp> createState() => _PixaraAppState();
}

class _PixaraAppState extends State<PixaraApp> {
  Locale? _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      themeMode: _themeMode,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3E6FE8),
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF3E6FE8),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: _Shell(
        onChangeLocale: _setLocale,
        onChangeTheme: (mode) => setState(() => _themeMode = mode),
        themeMode: _themeMode,
      ),
    );
  }
}

class _Shell extends StatefulWidget {
  final void Function(Locale locale)? onChangeLocale;
  final void Function(ThemeMode mode)? onChangeTheme;
  final ThemeMode? themeMode;
  const _Shell({this.onChangeLocale, this.onChangeTheme, this.themeMode});
  @override
  State<_Shell> createState() => _ShellState();
}

class _QuickMenuDrawer extends StatelessWidget {
  final void Function(Locale locale)? onChangeLocale;
  final void Function(ThemeMode mode)? onChangeTheme;
  final ThemeMode? themeMode;

  const _QuickMenuDrawer({
    this.onChangeLocale,
    this.onChangeTheme,
    this.themeMode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withOpacity(0.3),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cs.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.tune, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.quickMenuTooltip,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ListTile(
                    leading: Icon(Icons.palette, color: cs.primary),
                    title: Text(l10n.theme),
                    subtitle: Text(_getThemeName(themeMode ?? ThemeMode.system, l10n)),
                    onTap: () => _showThemeDialog(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.language, color: cs.primary),
                    title: const Text('Language'),
                    subtitle: Text(_getLanguageName(context)),
                    onTap: () => _showLanguageDialog(context),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.info, color: cs.primary),
                    title: const Text('About'),
                    subtitle: const Text('Version $kAppVersion'),
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeName(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.light:
        return l10n.themeLight;
      case ThemeMode.dark:
        return l10n.themeDark;
      case ThemeMode.system:
        return l10n.themeSystem;
    }
  }

  String _getLanguageName(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    switch (locale.languageCode) {
      case 'ru':
        return l10n.languageRussian;
      case 'lv':
        return l10n.languageLatvian;
      case 'en':
      default:
        return l10n.languageEnglish;
    }
  }

  void _showLanguageDialog(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context).languageEnglish),
              value: 'en',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                if (value != null) onChangeLocale?.call(Locale(value));
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context).languageRussian),
              value: 'ru',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                if (value != null) onChangeLocale?.call(Locale(value));
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context).languageLatvian),
              value: 'lv',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                if (value != null) onChangeLocale?.call(Locale(value));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).theme),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: Text(AppLocalizations.of(context).themeLight),
              value: ThemeMode.light,
              groupValue: themeMode,
              onChanged: (value) {
                if (value != null) onChangeTheme?.call(value);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(AppLocalizations.of(context).themeDark),
              value: ThemeMode.dark,
              groupValue: themeMode,
              onChanged: (value) {
                if (value != null) onChangeTheme?.call(value);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(AppLocalizations.of(context).themeSystem),
              value: ThemeMode.system,
              groupValue: themeMode,
              onChanged: (value) {
                if (value != null) onChangeTheme?.call(value);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: kAppName,
      applicationVersion: kAppVersion,
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.picture_as_pdf, size: 24),
      ),
      children: [
        Text(AppLocalizations.of(context).searchInPdfs),
      ],
    );
  }
}

class _ShellState extends State<_Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      const SearchPage(),
      const SearchImagePage(),
      const LibraryPage(),
      const ImportPage(),
    ];
    return Scaffold(
      body: NotificationListener<GoHomeNotification>(
        onNotification: (n) {
          setState(() => _index = 0);
          return true;
        },
        child: SafeArea(child: pages[_index]),
      ),
      endDrawer: _QuickMenuDrawer(
        onChangeLocale: widget.onChangeLocale,
        onChangeTheme: widget.onChangeTheme,
        themeMode: widget.themeMode,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home, size: 32),
            label: '',
          ),
          NavigationDestination(
            icon: const Icon(Icons.image_search, size: 32),
            label: '',
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder, size: 32),
            label: '',
          ),
          NavigationDestination(
            icon: const Icon(Icons.file_download, size: 32),
            label: '',
          ),
        ],
      ),
    );
  }
}
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pixara/l10n/app_localizations.dart';
import '../data/library_dir.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pixara/utils/app_notifications.dart';
import '../data/image_index.dart';

class _PdfSelectorDialog extends StatefulWidget {
  final List<XFile> files;
  
  const _PdfSelectorDialog({required this.files});
  
  @override
  State<_PdfSelectorDialog> createState() => _PdfSelectorDialogState();
}

class _PdfSelectorDialogState extends State<_PdfSelectorDialog> {
  final Set<XFile> _selected = {};
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Найдено ${widget.files.length} PDF файлов'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selected.addAll(widget.files);
                    });
                  },
                  child: const Text('Выбрать все'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selected.clear();
                    });
                  },
                  child: const Text('Очистить'),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: widget.files.length,
                itemBuilder: (context, index) {
                  final file = widget.files[index];
                  final name = file.path.split(Platform.pathSeparator).last;
                  final isSelected = _selected.contains(file);
                  
                  return CheckboxListTile(
                    title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      file.path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selected.add(file);
                        } else {
                          _selected.remove(file);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _selected.isEmpty 
            ? null 
            : () => Navigator.pop(context, _selected.toList()),
          child: Text('Добавить (${_selected.length})'),
        ),
      ],
    );
  }
}

class ImportPage extends StatefulWidget {
  const ImportPage({super.key});
  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  List<XFile> _files = [];
  String? _selectedFolderName;
  bool _busy = false;
  final _newFolderCtrl = TextEditingController();
  String? _folderError;

  Future<void> _pickFiles({bool append = false}) async {
    const typeGroup = XTypeGroup(label: 'pdf', extensions: ['pdf']);
    
    // Пробуем разные пути Google Drive
    String? initialDir;
    if (Platform.isWindows) {
      final username = Platform.environment['USERNAME'] ?? 'User';
      final possiblePaths = [
        'C:\\Users\\$username\\Google Drive',
        'C:\\Users\\$username\\GoogleDrive', 
        'G:\\My Drive',
        'G:\\Мой диск',
      ];
      
      for (final path in possiblePaths) {
        if (await Directory(path).exists()) {
          initialDir = path;
          break;
        }
      }
    }
    
    final files = await openFiles(
      acceptedTypeGroups: [typeGroup],
      initialDirectory: initialDir,
    );
    if (!mounted) return;
    
    // Проверяем доступность файлов и принудительно синхронизируем
    final availableFiles = <XFile>[];
    final cloudFiles = <XFile>[];
    
    for (final file in files) {
      try {
        final f = File(file.path);
        if (await f.exists()) {
          final stat = await f.stat();
          if (stat.size > 1024) { // Минимум 1KB для реального PDF
            availableFiles.add(file);
          } else {
            // Возможно облачный файл - пытаемся принудительно загрузить
            cloudFiles.add(file);
            print('Cloud file detected: ${file.path}');
          }
        } else {
          cloudFiles.add(file);
          print('File not synced: ${file.path}');
        }
      } catch (e) {
        print('Error checking file ${file.path}: $e');
        cloudFiles.add(file);
      }
    }
    
    // Пытаемся принудительно синхронизировать облачные файлы
    if (cloudFiles.isNotEmpty && Platform.isWindows) {
      await _forceSyncGoogleDriveFiles(cloudFiles);
      
      // Повторно проверяем после синхронизации
      await Future.delayed(const Duration(seconds: 2));
      for (final file in cloudFiles) {
        try {
          final f = File(file.path);
          if (await f.exists()) {
            final stat = await f.stat();
            if (stat.size > 1024) {
              availableFiles.add(file);
            }
          }
        } catch (e) {
          print('Still unavailable after sync: ${file.path}');
        }
      }
    }
    
    setState(() {
      _files = append ? [..._files, ...availableFiles] : availableFiles;
    });
    
    if (availableFiles.length < files.length) {
      final missing = files.length - availableFiles.length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$missing файлов не синхронизированы. Откройте их в Google Drive для загрузки.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Помощь',
            onPressed: _showSyncHelp,
          ),
        ),
      );
    }
  }
  
  Future<void> _forceSyncGoogleDriveFiles(List<XFile> files) async {
    try {
      // Пытаемся открыть файлы в проводнике для принудительной синхронизации
      for (final file in files.take(3)) { // Ограничиваем до 3 файлов
        try {
          await Process.run('explorer', ['/select,', file.path]);
          await Future.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          print('Failed to trigger sync for ${file.path}: $e');
        }
      }
    } catch (e) {
      print('Error forcing sync: $e');
    }
  }
  
  Future<void> _scanForPdfs() async {
    setState(() => _busy = true);
    
    try {
      final foundFiles = <XFile>[];
      final username = Platform.environment['USERNAME'] ?? 'User';
      
      // Сканируем популярные места для PDF файлов
      final searchPaths = [
        'C:\\Users\\$username\\Downloads',
        'C:\\Users\\$username\\Documents', 
        'C:\\Users\\$username\\Desktop',
        'C:\\Users\\$username\\Google Drive',
        'C:\\Users\\$username\\GoogleDrive',
        'G:\\My Drive',
        'G:\\Мой диск',
      ];
      
      for (final path in searchPaths) {
        try {
          final dir = Directory(path);
          if (await dir.exists()) {
            await for (final entity in dir.list(recursive: true, followLinks: false)) {
              if (entity is File && entity.path.toLowerCase().endsWith('.pdf')) {
                try {
                  final stat = await entity.stat();
                  if (stat.size > 1024) { // Минимум 1KB
                    foundFiles.add(XFile(entity.path));
                  }
                } catch (e) {
                  print('Error checking ${entity.path}: $e');
                }
              }
            }
          }
        } catch (e) {
          print('Error scanning $path: $e');
        }
      }
      
      if (foundFiles.isNotEmpty) {
        // Показываем диалог выбора файлов
        final selected = await showDialog<List<XFile>>(
          context: context,
          builder: (context) => _PdfSelectorDialog(files: foundFiles),
        );
        
        if (selected != null && selected.isNotEmpty) {
          setState(() {
            _files = [..._files, ...selected];
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Добавлено ${selected.length} файлов')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF файлы не найдены в стандартных папках')),
        );
      }
    } finally {
      setState(() => _busy = false);
    }
  }
  
  void _showSyncHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Синхронизация Google Drive'),
        content: const Text(
          'Для работы с файлами Google Drive:\n\n'
          '1. Откройте файл в Google Drive\n'
          '2. Нажмите правой кнопкой → "Сделать доступным офлайн"\n'
          '3. Дождитесь полной загрузки\n'
          '4. Повторите импорт'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshFolders() async {
    final folders = await LibraryDir.listFolders();
    if (!mounted) return;
    setState(() {
      if (folders.isEmpty) {
        _selectedFolderName = null;
      } else {
        final names = folders.map((d) => d.path.split(Platform.pathSeparator).last).toList();
        if (_selectedFolderName == null || !names.contains(_selectedFolderName)) {
          _selectedFolderName = names.first;
        }
      }
    });
  }

  Future<void> _createFolder() async {
    final name = _newFolderCtrl.text.trim();
    final err = LibraryDir.validateFolderName(name);
    setState(() => _folderError = err == null ? null : AppLocalizations.of(context).invalidFolderName);
    if (err != null) return;
    await LibraryDir.createFolder(name);
    _newFolderCtrl.clear();
    await _refreshFolders();
    setState(() => _selectedFolderName = name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).folderCreated(name))),
    );
  }

  Future<void> _import() async {
    if (_files.isEmpty || _selectedFolderName == null) return;
    setState(() => _busy = true);
    var imported = 0;
    try {
      final target = await LibraryDir.createFolder(_selectedFolderName!);
      for (final xf in _files) {
        try {
          final src = File(xf.path);
          final dst = File('${target.path}/${xf.name}');
          await src.copy(dst.path);
          imported++;
        } catch (_) {}
      }
      // After importing, (re)index new pages for image search
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Indexing new pages...')),
        );
        await ImageIndexer.build(rebuild: false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Indexed new pages')),
          );
        }
      } catch (_) {
        // ignore indexing errors, user can index manually from Search by image
      }
    } finally {
      if (!mounted) return;
      setState(() => _busy = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).importedCount(imported))),
    );
  }

  Future<void> _openGoogleDriveFolder() async {
    try {
      final username = Platform.environment['USERNAME'] ?? 'User';
      final possiblePaths = [
        'C:\\Users\\$username\\Google Drive',
        'C:\\Users\\$username\\GoogleDrive',
        'G:\\My Drive',
        'G:\\Мой диск',
      ];
      
      String? foundPath;
      for (final path in possiblePaths) {
        if (await Directory(path).exists()) {
          foundPath = path;
          break;
        }
      }
      
      if (foundPath != null) {
        await Process.run('explorer', [foundPath]);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Открыта папка Google Drive. Сделайте файлы "доступными офлайн" для импорта.'),
            duration: Duration(seconds: 6),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Drive не найден. Установите Google Drive для рабочего стола.'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка открытия Google Drive: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _refreshFolders();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canImport = _files.isNotEmpty && _selectedFolderName != null && !_busy;
    final summaryText = (_files.isEmpty || _selectedFolderName == null)
        ? l10n.importSummaryPlaceholder
        : l10n.willImportCountToFolder(_files.length, _selectedFolderName!);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => const GoHomeNotification().dispatch(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.all(2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 20,
                    height: 20,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.file_download, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.importTitle),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).quickMenuTooltip,
            onPressed: () => Scaffold.maybeOf(context)?.openEndDrawer(),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background image layer
          Positioned.fill(
            child: IgnorePointer(
              child: Builder(
                builder: (context) {
                  final isDark = Theme.of(context).brightness == Brightness.dark;
                  final double opacity = isDark ? 0.06 : 0.08;
                  return Opacity(
                    opacity: opacity,
                    child: Image.asset(
                      'assets/images/bg_other.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  );
                },
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  children: [
                _SectionCard(
                  title: l10n.importStepPick,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: _busy ? null : () => _pickFiles(append: false),
                            icon: const Icon(Icons.file_open),
                            label: Text(l10n.pickPdfs),
                          ),
                          OutlinedButton(
                            onPressed: _busy ? null : () => _pickFiles(append: true),
                            child: Text(l10n.pickMore),
                          ),
                          if (Platform.isWindows)
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _openGoogleDriveFolder,
                              icon: const Icon(Icons.cloud),
                              label: const Text('Google Drive'),
                            ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _scanForPdfs,
                            icon: const Icon(Icons.search),
                            label: const Text('Найти PDF'),
                          ),
                          Text(l10n.selectedCount(_files.length)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _files.isEmpty
                            ? Text(
                                l10n.noFilesSelected,
                                key: const ValueKey('empty'),
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            : Column(
                                key: const ValueKey('list'),
                                children: [
                                  for (final f in _files)
                                    _PickedFileTile(
                                      file: f,
                                      onRemove: _busy
                                          ? null
                                          : () => setState(() => _files.remove(f)),
                                    ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: _busy ? null : () => setState(() => _files.clear()),
                                      child: Text(l10n.clearSelection),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Divider(height: 1),
                ),

                _SectionCard(
                  title: l10n.importStepChooseFolder,
                  child: Column(
                    children: [
                      FutureBuilder(
                        future: LibraryDir.listFolders(),
                        builder: (context, snap) {
                          final folders = snap.data ?? const <Directory>[];
                          final names = folders
                              .map((d) => d.path.split(Platform.pathSeparator).last)
                              .toList();
                          return Row(
                            children: [
                              Expanded(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: names.contains(_selectedFolderName)
                                      ? _selectedFolderName
                                      : (names.isNotEmpty ? names.first : null),
                                  hint: Text(l10n.selectFolder),
                                  items: names
                                      .map((n) => DropdownMenuItem(
                                            value: n,
                                            child: Text(n),
                                          ))
                                      .toList(),
                                  onChanged: _busy
                                      ? null
                                      : (v) => setState(() => _selectedFolderName = v),
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.refresh,
                                onPressed: _busy ? null : _refreshFolders,
                                icon: const Icon(Icons.refresh),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final maxW = constraints.maxWidth;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: maxW > 480 ? 420 : maxW - 16,
                                  minWidth: maxW > 320 ? 220 : 160,
                                ),
                                child: TextField(
                                  controller: _newFolderCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.createFolder,
                                    errorText: _folderError,
                                  ),
                                  onChanged: (v) {
                                    final err = LibraryDir.validateFolderName(v);
                                    setState(() => _folderError = err == null ? null : l10n.invalidFolderName);
                                  },
                                  onSubmitted: (_) => _createFolder(),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _busy ? null : _createFolder,
                                icon: const Icon(Icons.add),
                                label: Text(l10n.add),
                              ),
                              if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : () => LibraryDir.openRootInFileManager(),
                                  icon: const Icon(Icons.folder_open),
                                  label: Text(l10n.openLibraryFolder),
                                ),
                            ],
                          );
                        },
                      ),
                      if (_selectedFolderName == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.noFolderSelected,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Theme.of(context).colorScheme.error),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Divider(height: 1),
                ),

                _SectionCard(
                  title: l10n.importStepImport,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summaryText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (context) {
                            final cs = Theme.of(context).colorScheme;
                            final ButtonStyle importStyle = FilledButton.styleFrom(
                              minimumSize: const Size(140, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ).copyWith(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.disabled)) {
                                  return cs.primary.withOpacity(0.50);
                                }
                                return cs.primary;
                              }),
                              foregroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.disabled)) {
                                  return cs.onPrimary.withOpacity(0.90);
                                }
                                return cs.onPrimary;
                              }),
                              elevation: const WidgetStatePropertyAll(1),
                            );
                            final btn = FilledButton.icon(
                              onPressed: canImport ? _import : null,
                              icon: _busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.download),
                              label: Text(l10n.importAction),
                              style: importStyle,
                            );
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              transitionBuilder: (child, anim) => FadeTransition(
                                opacity: anim,
                                child: ScaleTransition(scale: Tween(begin: 0.99, end: 1.0).animate(anim), child: child),
                              ),
                              child: KeyedSubtree(
                                key: ValueKey('${canImport}_$_busy'),
                                child: btn,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _PickedFileTile extends StatelessWidget {
  final XFile file;
  final VoidCallback? onRemove;
  const _PickedFileTile({required this.file, this.onRemove});

  Future<String> _sizeLabel() async {
    try {
      final len = await File(file.path).length();
      const kb = 1024;
      const mb = kb * 1024;
      if (len >= mb) return '${(len / mb).toStringAsFixed(1)} MB';
      if (len >= kb) return '${(len / kb).toStringAsFixed(1)} KB';
      return '$len B';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      leading: SizedBox(
        width: 48,
        height: 64,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: _PdfMiniThumb(path: file.path),
        ),
      ),
      title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: FutureBuilder<String>(
        future: _sizeLabel(),
        builder: (context, snap) => Text(snap.data ?? ''),
      ),
      trailing: IconButton(
        tooltip: AppLocalizations.of(context).delete,
        icon: const Icon(Icons.close),
        onPressed: onRemove,
      ),
    );
  }
}

class _PdfMiniThumb extends StatefulWidget {
  final String path;
  const _PdfMiniThumb({required this.path});
  @override
  State<_PdfMiniThumb> createState() => _PdfMiniThumbState();
}

class _PdfMiniThumbState extends State<_PdfMiniThumb> {
  PdfController? _controller;

  @override
  void initState() {
    super.initState();
    try {
      _controller = PdfController(
        document: PdfDocument.openFile(widget.path),
        initialPage: 1,
      );
    } catch (_) {
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null) {
      return const ColoredBox(color: Color(0x11000000));
    }
    return PdfView(
      controller: c,
    );
  }
}

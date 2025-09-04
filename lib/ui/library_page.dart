import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pixara/l10n/app_localizations.dart';
import 'package:pixara/utils/app_notifications.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../data/library_dir.dart';
import 'pdf_view_page.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String? _selectedFolder;
  final bool _busy = false;
  bool _asGrid = true;
  final _recentKey = 'library_recent_files';
  List<String> _recentFiles = [];

  Future<List<String>> _getFolderNames() async {
    final dirs = await LibraryDir.listFolders();
    return dirs
        .map((d) => d.path.split(Platform.pathSeparator).last)
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _recentFiles = prefs.getStringList(_recentKey) ?? []);
  }

  Future<void> _addRecent(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_recentKey) ?? [];
    list.remove(path);
    list.insert(0, path);
    if (list.length > 10) list.removeRange(10, list.length);
    await prefs.setStringList(_recentKey, list);
    setState(() => _recentFiles = list);
  }

  void _openPdf(File f) {
    _addRecent(f.path);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfViewPage(path: f.path, title: f.path.split(Platform.pathSeparator).last),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    errorBuilder: (_, __, ___) => const Icon(Icons.folder, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.libraryTitle),
            ],
          ),
        ),
        actions: [
          if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
            IconButton(
              tooltip: l10n.openLibraryFolder,
              onPressed: _busy ? null : () => LibraryDir.openRootInFileManager(),
              icon: const Icon(Icons.folder_open),
            ),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: _asGrid ? l10n.list : l10n.grid,
            onPressed: () => setState(() => _asGrid = !_asGrid),
            icon: Icon(_asGrid ? Icons.view_list : Icons.grid_view),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).quickMenuTooltip,
            onPressed: () => Scaffold.maybeOf(context)?.openEndDrawer(),
            icon: const Icon(Icons.tune),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              final folder = _selectedFolder;
              if (folder == null) return;
              if (value == 'open') {
                await _openInFileManager(folder);
              } else if (value == 'rename') {
                final newName = await _promptRename(context, l10n, folder);
                if (newName != null && newName.trim().isNotEmpty) {
                  await LibraryDir.renameFolder(folder, newName.trim());
                  setState(() => _selectedFolder = newName.trim());
                }
              } else if (value == 'delete') {
                final ok = await _confirm(
                  context,
                  l10n,
                  l10n.confirmDeleteFolder(folder),
                );
                if (ok) {
                  final dir = await LibraryDir.folderByName(folder);
                  if (await dir.exists()) {
                    await dir.delete(recursive: true);
                  }
                  setState(() => _selectedFolder = null);
                }
              } else if (value == 'set_root') {
                final path = await getDirectoryPath(confirmButtonText: 'Choose');
                if (path != null) {
                  await LibraryDir.setCustomRootPath(path);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Library folder set')));
                  }
                  setState(() {});
                }
              } else if (value == 'reset_root') {
                await LibraryDir.clearCustomRootPath();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Library folder reset to default')));
                }
                setState(() {});
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'open', child: Text(l10n.openInExplorer)),
              PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) ...[
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'set_root', child: Text('Set library folder…')),
                const PopupMenuItem(value: 'reset_root', child: Text('Reset library folder')),
              ],
            ],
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
          FutureBuilder<List<String>>(
            future: _getFolderNames(),
            builder: (context, snap) {
              final folders = snap.data ?? const <String>[];
              if (snap.connectionState == ConnectionState.waiting && folders.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_recentFiles.isNotEmpty)
                    SizedBox(
                      height: 110,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Text('Recent', style: Theme.of(context).textTheme.titleSmall),
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (_, i) {
                                final p = _recentFiles[i];
                                final name = p.split(Platform.pathSeparator).last;
                                return InkWell(
                                  onTap: () {
                                    final file = File(p);
                                    if (file.existsSync()) {
                                      _openPdf(file);
                                    } else {
                                      // Remove from recent if file doesn't exist
                                      setState(() {
                                        _recentFiles.remove(p);
                                      });
                                      SharedPreferences.getInstance().then((prefs) {
                                        prefs.setStringList(_recentKey, _recentFiles);
                                      });
                                    }
                                  },
                                  child: SizedBox(
                                    width: 140,
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(6),
                                                child: File(p).existsSync() 
                                                  ? _PdfTileThumb(path: p)
                                                  : Container(
                                                      color: Colors.grey[300],
                                                      child: const Center(
                                                        child: Icon(Icons.error_outline, color: Colors.grey),
                                                      ),
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              name, 
                                              maxLines: 1, 
                                              overflow: TextOverflow.ellipsis,
                                              style: File(p).existsSync() 
                                                ? null 
                                                : TextStyle(color: Colors.grey[600]),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemCount: _recentFiles.length,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        if (_selectedFolder != null)
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => setState(() => _selectedFolder = null),
                            icon: const Icon(Icons.arrow_back),
                          ),
                        Text(_selectedFolder == null ? 'Folders' : (_selectedFolder ?? ''),
                            style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(anim), child: child),
                      ),
                      child: _selectedFolder == null
                          ? _FoldersOverview(
                              key: const ValueKey('overview'),
                              folders: folders,
                              onOpenFolder: (f) => setState(() => _selectedFolder = f),
                            )
                          : const SizedBox.shrink(key: ValueKey('overview-empty')),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(anim), child: child),
                      ),
                      child: _selectedFolder == null
                          ? _RootFiles(key: const ValueKey('root'), asGrid: _asGrid, onOpen: _openPdf)
                          : (_asGrid
                              ? _FolderGrid(key: ValueKey('grid_$_selectedFolder'), folder: _selectedFolder!, onOpen: _openPdf)
                              : _FolderList(key: ValueKey('list_$_selectedFolder'), folder: _selectedFolder!, onOpen: _openPdf)),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openInFileManager(String folderName) async {
    final dir = await LibraryDir.folderByName(folderName);
    if (!await dir.exists()) return;
    final path = dir.path;
    try {
      if (Platform.isWindows) {
        await Process.run('explorer', [path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [path]);
      }
    } catch (_) {}
  }

  Future<String?> _promptRename(BuildContext context, AppLocalizations l10n, String current) async {
    final ctrl = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rename),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: l10n.newName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text), child: Text(l10n.ok)),
        ],
      ),
    );
  }

  Future<bool> _confirm(BuildContext context, AppLocalizations l10n, String message) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.ok)),
        ],
      ),
    );
    return res ?? false;
  }
}

class _FolderList extends StatelessWidget {
  final String folder;
  final void Function(File file) onOpen;
  const _FolderList({super.key, required this.folder, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<File>>(
      future: LibraryDir.listPdfsIn(folder),
      builder: (context, snap) {
        final files = snap.data ?? const <File>[];
        if (snap.connectionState == ConnectionState.waiting && files.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (files.isEmpty) {
          return _EmptyState(message: l10n.emptyPdfsHint);
        }
        return ListView.separated(
          itemCount: files.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final f = files[i];
            final name = f.path.split(Platform.pathSeparator).last;
            return ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(folder),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'rename') {
                    final l10n = AppLocalizations.of(context);
                    final newName = await _promptRename(context, l10n, name);
                    if (newName != null && newName.trim().isNotEmpty) {
                      final target = File('${f.parent.path}/$newName');
                      if (!await target.exists()) {
                        await f.rename(target.path);
                      }
                    }
                  } else if (value == 'delete') {
                    final l10n = AppLocalizations.of(context);
                    final ok = await _confirm(context, l10n, l10n.confirmDeleteFile(name));
                    if (ok) {
                      await LibraryDir.deleteFilePath(f.path);
                      (context as Element).markNeedsBuild();
                    }
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'rename', child: Text(AppLocalizations.of(context).rename)),
                  PopupMenuItem(value: 'delete', child: Text(AppLocalizations.of(context).delete)),
                ],
              ),
              onTap: () => onOpen(f),
            );
          },
        );
      },
    );
  }

  Future<String?> _promptRename(BuildContext context, AppLocalizations l10n, String current) async {
    final ctrl = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rename),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: l10n.newName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text), child: Text(l10n.ok)),
        ],
      ),
    );
  }

  Future<bool> _confirm(BuildContext context, AppLocalizations l10n, String message) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.ok)),
        ],
      ),
    );
    return res ?? false;
  }
}

class _FolderGrid extends StatelessWidget {
  final String folder;
  final void Function(File file) onOpen;
  const _FolderGrid({super.key, required this.folder, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<File>>(
      future: LibraryDir.listPdfsIn(folder),
      builder: (context, snap) {
        final files = snap.data ?? const <File>[];
        if (snap.connectionState == ConnectionState.waiting && files.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (files.isEmpty) {
          return _EmptyState(message: AppLocalizations.of(context).emptyPdfsHint);
        }
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 3/4,
          ),
          itemCount: files.length,
          itemBuilder: (_, i) {
            final f = files[i];
            final name = f.path.split(Platform.pathSeparator).last;
            return InkWell(
              onTap: () => onOpen(f),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _PdfTileThumb(path: f.path),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RootFiles extends StatelessWidget {
  final bool asGrid;
  final void Function(File file) onOpen;
  const _RootFiles({super.key, required this.asGrid, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    if (asGrid) {
      return FutureBuilder<List<File>>(
        future: LibraryDir.listPdfsInRoot(),
        builder: (context, snap) {
          final files = snap.data ?? const <File>[];
          if (snap.connectionState == ConnectionState.waiting && files.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (files.isEmpty) {
            return _EmptyState(message: AppLocalizations.of(context).emptyPdfsHint);
          }
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 3 / 4,
            ),
            itemCount: files.length,
            itemBuilder: (_, i) {
              final f = files[i];
              final name = f.path.split(Platform.pathSeparator).last;
              return InkWell(
                onTap: () => onOpen(f),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _PdfTileThumb(path: f.path),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    }
    // List mode
    return FutureBuilder<List<File>>(
      future: LibraryDir.listPdfsInRoot(),
      builder: (context, snap) {
        final files = snap.data ?? const <File>[];
        if (snap.connectionState == ConnectionState.waiting && files.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (files.isEmpty) {
          return _EmptyState(message: AppLocalizations.of(context).emptyPdfsHint);
        }
        return ListView.separated(
          itemCount: files.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final f = files[i];
            final name = f.path.split(Platform.pathSeparator).last;
            return ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onOpen(f),
            );
          },
        );
      },
    );
  }
}

class _FoldersOverview extends StatelessWidget {
  final List<String> folders;
  final void Function(String folder) onOpenFolder;
  const _FoldersOverview({super.key, required this.folders, required this.onOpenFolder});

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty) return const SizedBox.shrink();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 4 / 3,
      ),
      itemCount: folders.length,
      itemBuilder: (_, i) {
        final name = folders[i];
        return InkWell(
          onTap: () => onOpenFolder(name),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder, size: 34),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PdfTileThumb extends StatefulWidget {
  final String path;
  const _PdfTileThumb({required this.path});
  @override
  State<_PdfTileThumb> createState() => _PdfTileThumbState();
}

class _PdfTileThumbState extends State<_PdfTileThumb> {
  PdfController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfController(
      document: PdfDocument.openFile(widget.path),
      initialPage: 1,
    );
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
      return const ColoredBox(color: Colors.black12);
    }
    return PdfView(
      controller: c,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 72, color: cs.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import '../data/visual_search.dart';
import '../data/enhanced_visual_search.dart';
import '../data/advanced_visual_search.dart';
import 'pdf_view_page.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pixara/l10n/app_localizations.dart';

class SearchImagePage extends StatefulWidget {
  const SearchImagePage({super.key});
  @override
  State<SearchImagePage> createState() => _SearchImagePageState();
}

class _SearchImagePageState extends State<SearchImagePage> {
  Uint8List? _pickedBytes;
  String? _pickedName;
  bool _busy = false;
  List<VisualSearchResult> _results = [];
  bool _useEnhanced = false;
  bool _useAdvanced = false;

  Future<void> _chooseSource() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)!.pickFromGallery),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppLocalizations.of(context)!.takePhoto),
              onTap: () {
                Navigator.pop(ctx);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: Text(AppLocalizations.of(context)!.pickFromFiles),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromFiles();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromFiles() async {
    const typeGroup = XTypeGroup(label: 'images', extensions: ['png', 'jpg', 'jpeg']);
    final f = await openFile(acceptedTypeGroups: [typeGroup]);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    setState(() {
      _pickedBytes = bytes;
      _pickedName = f.name;
      _results = [];
    });
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedBytes = bytes;
        _pickedName = image.name;
        _results = [];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка доступа к галерее: $e')),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedBytes = bytes;
        _pickedName = 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg';
        _results = [];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка доступа к камере: $e')),
      );
    }
  }

  Future<void> _search() async {
    if (_pickedBytes == null) return;
    setState(() => _busy = true);
    try {
      final results = _useAdvanced
        ? await AdvancedVisualSearch.findSimilarAdvanced(_pickedBytes!)
        : _useEnhanced 
          ? await EnhancedVisualSearch.findSimilarEnhanced(_pickedBytes!)
          : await VisualSearch.findSimilar(_pickedBytes!);
      setState(() => _results = results);
    } catch (e) {
      print('Search error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка поиска: $e')),
      );
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.visualSearch),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune),
            onSelected: (value) {
              if (value == 'enhanced') {
                setState(() {
                  _useEnhanced = !_useEnhanced;
                  if (_useEnhanced) _useAdvanced = false;
                });
              } else if (value == 'advanced') {
                setState(() {
                  _useAdvanced = !_useAdvanced;
                  if (_useAdvanced) _useEnhanced = false;
                });
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'enhanced',
                child: Row(
                  children: [
                    Icon(_useEnhanced ? Icons.check_box : Icons.check_box_outline_blank),
                    const SizedBox(width: 8),
                    Text(AppLocalizations.of(context)!.enhancedSearch),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'advanced',
                child: Row(
                  children: [
                    Icon(_useAdvanced ? Icons.check_box : Icons.check_box_outline_blank),
                    const SizedBox(width: 8),
                    Text(AppLocalizations.of(context)!.advancedSearch),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
                  Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Theme.of(context).colorScheme.secondary, Theme.of(context).colorScheme.secondary.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.image_search, size: 32, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context)!.visualDescription,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _useAdvanced
                      ? AppLocalizations.of(context)!.keyPointsAnalysis
                      : _useEnhanced 
                        ? AppLocalizations.of(context)!.contoursAnalysis
                        : AppLocalizations.of(context)!.pixelComparison,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _chooseSource,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: Text(AppLocalizations.of(context)!.addImage),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                if (_pickedBytes != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.3)),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(_pickedBytes!, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pickedName ?? '',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: FilledButton.icon(
                                  onPressed: (_pickedBytes != null && !_busy) ? _search : null,
                                  icon: const Icon(Icons.search),
                                  label: Text(AppLocalizations.of(context)!.findSimilar),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.secondary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          if (_busy) 
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context)!.comparingImages),
                ],
              ),
            ),
          
          Expanded(
            child: _busy
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, size: 64, color: Theme.of(context).colorScheme.outline),
                            const SizedBox(height: 16),
                            Text(
                              _pickedBytes == null
                                  ? 'Select an image for visual search'
                                  : 'Press "Find similar" to search',
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Found ${_results.length} pages (sorted by similarity)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _results.length,
                              itemBuilder: (_, i) {
                                final r = _results[i];
                                final name = r.pdfPath.split(Platform.pathSeparator).last;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Theme.of(context).colorScheme.surface,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PdfViewPage(
                                            path: r.pdfPath,
                                            title: name,
                                            initialPage: r.page,
                                          ),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12),
                                                child: Image.memory(r.thumbnail, fit: BoxFit.cover),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Page ${r.page}',
                                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: r.similarity > 70 
                                                          ? Colors.green.withOpacity(0.1)
                                                          : r.similarity > 40 
                                                              ? Colors.orange.withOpacity(0.1)
                                                              : Colors.red.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(
                                                        color: r.similarity > 70 
                                                            ? Colors.green.withOpacity(0.3)
                                                            : r.similarity > 40 
                                                                ? Colors.orange.withOpacity(0.3)
                                                                : Colors.red.withOpacity(0.3),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '${AppLocalizations.of(context)!.similarity}: ${r.similarity.toStringAsFixed(1)}%',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w500,
                                                        color: r.similarity > 70 
                                                            ? Colors.green.shade700
                                                            : r.similarity > 40 
                                                                ? Colors.orange.shade700
                                                                : Colors.red.shade700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_forward_ios,
                                              size: 16,
                                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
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
    );
  }
}
import 'dart:convert';
import 'dart:io';

import 'package:pdfx/pdfx.dart';
import 'package:path/path.dart' as p;

import 'image_hash.dart';
import 'library_dir.dart';

class ImageIndexEntry {
  final String file; // absolute path
  final int page;
  final String hash; // 64-bit hex
  ImageIndexEntry({required this.file, required this.page, required this.hash});
  Map<String, dynamic> toJson() => {"file": file, "page": page, "hash": hash};
  static ImageIndexEntry fromJson(Map<String, dynamic> j) => ImageIndexEntry(
        file: j['file'] as String,
        page: j['page'] as int,
        hash: j['hash'] as String,
      );
}

class ImageIndexStore {
  final List<ImageIndexEntry> entries;
  ImageIndexStore(this.entries);

  static Future<File> _indexFile() async {
    final root = await LibraryDir.ensureReady();
    final dir = Directory(p.join(root.path, '.pixara'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return File(p.join(dir.path, 'image_index.json'));
  }

  static Future<ImageIndexStore> load() async {
    try {
      final f = await _indexFile();
      print('ImageIndexStore: Looking for index at ${f.path}');
      if (!await f.exists()) {
        print('ImageIndexStore: Index file does not exist');
        return ImageIndexStore([]);
      }
      final content = await f.readAsString();
      print('ImageIndexStore: Index file size: ${content.length} chars');
      final j = jsonDecode(content) as List;
      final entries = j
          .map((e) => ImageIndexEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      print('ImageIndexStore: Loaded ${entries.length} entries');
      return ImageIndexStore(entries);
    } catch (e) {
      print('ImageIndexStore: Error loading index: $e');
      return ImageIndexStore([]);
    }
  }

  Future<void> save() async {
    final f = await _indexFile();
    final j = jsonEncode(entries.map((e) => e.toJson()).toList());
    await f.writeAsString(j);
  }
}

class ImageIndexer {
  /// Builds or updates the index. Renders each page at [targetWidth] px width.
  /// If [rebuild] is true, reindexes all pages (ignores existing entries).
  /// Reports progress via [onProgress](processed, total).
  static Future<ImageIndexStore> build({
    int targetWidth = 256,
    bool rebuild = false,
    void Function(int processed, int total)? onProgress,
  }) async {
    final store = await ImageIndexStore.load();
    final current = rebuild
        ? <String, ImageIndexEntry>{}
        : <String, ImageIndexEntry>{
            for (final e in store.entries) '${e.file}#${e.page}': e,
          };
    final newEntries = <ImageIndexEntry>[];

    // Root PDFs
    final rootPdfs = await LibraryDir.listPdfsInRoot();
    // Subfolder PDFs
    final folders = await LibraryDir.listFolders();
    final allPdfs = <File>[...rootPdfs, for (final d in folders)
          ...await LibraryDir.listPdfsIn(p.basename(d.path))];

    // compute total pages roughly
    var total = 0;
    for (final f in allPdfs) {
      try {
        final doc = await PdfDocument.openFile(f.path);
        total += doc.pagesCount;
        await doc.close();
      } catch (_) {}
    }
    var processed = 0;
    onProgress?.call(0, total);

    for (final f in allPdfs) {
      processed += await _indexPdf(
          f, targetWidth, current, newEntries, onProgress, processed, total);
    }

    final merged = [...current.values, ...newEntries];
    final out = ImageIndexStore(merged);
    await out.save();
    return out;
  }

  static Future<int> _indexPdf(
    File file,
    int targetWidth,
    Map<String, ImageIndexEntry> current,
    List<ImageIndexEntry> add,
    void Function(int, int)? onProgress,
    int processed,
    int total,
  ) async {
    try {
      final doc = await PdfDocument.openFile(file.path);
      final pages = doc.pagesCount;
      var localProcessed = 0;
      for (var i = 1; i <= pages; i++) {
        final key = '${file.path}#$i';
        if (current.containsKey(key)) continue;
        final page = await doc.getPage(i);
        try {
          final aspect = page.width / page.height;
          final targetHeight =
              (targetWidth / (aspect == 0 ? 1 : aspect)).toDouble();
          final r = await page.render(
              width: targetWidth.toDouble(), height: targetHeight);
          if (r == null) continue;
          final rgba = r.bytes; // Uint8List RGBA
          final w = r.width ?? targetWidth;
          final h = r.height ?? targetHeight.toInt();
          final hash = aHashFromRgba(rgba, w, h);
          add.add(ImageIndexEntry(file: file.path, page: i, hash: hash));
        } finally {
          await page.close();
          localProcessed++;
          onProgress?.call(processed + localProcessed, total);
        }
      }
      await doc.close();
      return localProcessed;
    } catch (_) {
      // ignore bad pdfs
      return 0;
    }
  }
}

class ImageIndexSearchResult {
  final String file;
  final int page;
  final int distance;
  ImageIndexSearchResult(this.file, this.page, this.distance);
}

class ImageSearcher {
  static Future<List<ImageIndexSearchResult>> queryByHash(String hash,
      {int limit = 20}) async {
    print('ImageSearcher: Loading index...');
    final store = await ImageIndexStore.load();
    print('ImageSearcher: Loaded ${store.entries.length} entries');
    final res = <ImageIndexSearchResult>[];
    for (final e in store.entries) {
      final d = hammingDistance(hash, e.hash);
      res.add(ImageIndexSearchResult(e.file, e.page, d));
    }
    res.sort((a, b) => a.distance.compareTo(b.distance));
    final results = res.take(limit).toList();
    print('ImageSearcher: Returning ${results.length} results');
    return results;
  }
}

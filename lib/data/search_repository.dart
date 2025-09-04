import 'dart:io';

import 'package:path/path.dart' as p;

import 'library_dir.dart';

class SearchHit {
  final String title;
  final String filePath;
  final int page;
  final String snippet;

  const SearchHit({
    required this.title,
    required this.filePath,
    required this.page,
    required this.snippet,
  });
}

class SearchRepository {
  /// Simple filename-based search across the Pixara library (root + subfolders).
  /// This does not search inside PDF text. It matches the query against filenames.
  static Future<List<SearchHit>> search(String query, {int limit = 200}) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    final hits = <SearchHit>[];

    // PDFs in root
    final rootPdfs = await LibraryDir.listPdfsInRoot();
    _collectMatches(rootPdfs, q, hits);

    // PDFs in subfolders
    final folders = await LibraryDir.listFolders();
    for (final dir in folders) {
      final pdfs = await LibraryDir.listPdfsIn(p.basename(dir.path));
      _collectMatches(pdfs, q, hits);
      if (hits.length >= limit) break;
    }

    // Cap to limit and sort by simple relevance (shorter filename first)
    hits.sort((a, b) => a.title.length.compareTo(b.title.length));
    if (hits.length > limit) return hits.sublist(0, limit);
    return hits;
  }

  static void _collectMatches(List<File> files, String q, List<SearchHit> out) {
    for (final f in files) {
      final name = p.basename(f.path);
      final title = p.basenameWithoutExtension(f.path);
      if (name.toLowerCase().contains(q)) {
        out.add(SearchHit(
          title: title,
          filePath: f.path,
          page: 1,
          snippet: name,
        ));
      }
    }
  }
}

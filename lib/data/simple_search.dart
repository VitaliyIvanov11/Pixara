import 'package:path/path.dart' as p;
import 'library_dir.dart';

class SimpleSearchResult {
  final String file;
  final int page;
  final String snippet;
  
  SimpleSearchResult(this.file, this.page, this.snippet);
}

class SimpleSearch {
  static Future<List<SimpleSearchResult>> searchByName(String query) async {
    final results = <SimpleSearchResult>[];
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return results;
    
    // Поиск в корневой папке
    final rootPdfs = await LibraryDir.listPdfsInRoot();
    for (final pdf in rootPdfs) {
      final name = p.basenameWithoutExtension(pdf.path).toLowerCase();
      if (name.contains(q)) {
        results.add(SimpleSearchResult(pdf.path, 1, name));
      }
    }
    
    // Поиск в подпапках
    final folders = await LibraryDir.listFolders();
    for (final folder in folders) {
      final folderName = p.basename(folder.path);
      final pdfs = await LibraryDir.listPdfsIn(folderName);
      for (final pdf in pdfs) {
        final name = p.basenameWithoutExtension(pdf.path).toLowerCase();
        if (name.contains(q)) {
          results.add(SimpleSearchResult(pdf.path, 1, name));
        }
      }
    }
    
    return results.take(50).toList();
  }
}
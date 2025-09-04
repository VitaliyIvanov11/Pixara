import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'image_hash.dart';
import 'image_index.dart';
import 'library_dir.dart';

class VectorSearchResult {
  final String file;
  final int page;
  final double score; // higher is better (cosine). For aHash fallback we invert distance.
  const VectorSearchResult({required this.file, required this.page, required this.score});
}

class VectorSearchService {
  static Future<bool> _hasSidecar() async {
    // Look for python script in tools folder or pixara_indexer on PATH
    final local = File('tools/pixara_indexer.py');
    if (await local.exists()) return true;
    // Try executables on PATH (pixara_indexer)
    try {
      final which = Platform.isWindows ? 'where' : 'which';
      final res = await Process.run(which, ['pixara_indexer']);
      if (res.exitCode == 0) return true;
    } catch (_) {}
    return false;
  }

  static Future<List<VectorSearchResult>> queryByImageBytes(Uint8List bytes, {int top = 50}) async {
    print('VectorSearchService: Starting search with ${bytes.length} bytes');
    try {
      final decoded = await _decodeUiImage(bytes);
      print('VectorSearchService: Decoded image ${decoded.width}x${decoded.height}');
      final byteData = await decoded.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) {
        print('VectorSearchService: Failed to get byte data');
        return [];
      }
      final hash = aHashFromRgba(byteData.buffer.asUint8List(), decoded.width, decoded.height);
      print('VectorSearchService: Generated hash: $hash');
      final res = await ImageSearcher.queryByHash(hash, limit: top);
      print('VectorSearchService: Found ${res.length} results');
      return res.map((r) {
        const maxBits = 64.0;
        final sim = 1.0 - (r.distance / maxBits);
        return VectorSearchResult(file: r.file, page: r.page, score: sim);
      }).toList();
    } catch (e) {
      print('VectorSearchService error: $e');
      return [];
    }
  }

  /// Builds the CLIP visual index via the Python sidecar. Returns true on success.
  static Future<bool> buildIndex({bool rebuild = false}) async {
    if (!await _hasSidecar()) return false;
    try {
      final root = await LibraryDir.ensureReady();
      ProcessResult res = ProcessResult(0, 1, '', '');
      final env = Map<String, String>.from(Platform.environment);
      final currentDir = Directory.current.path;
      env['PYTHONPATH'] = '$currentDir.pixara-venvLibsite-packages';
      final pyArgs = ['tools/pixara_indexer.py', 'index', '--root', root.path, if (rebuild) '--rebuild'];
      final candidates = <List<String>>[
        ['py', ...pyArgs],
        ['python', ...pyArgs],
        ['python3', ...pyArgs],
      ];
      for (final cmd in candidates) {
        try {
          res = await Process.run(cmd.first, cmd.sublist(1), environment: env);
          if (res.exitCode == 0) break;
        } catch (_) {}
      }
      return res.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  static Future<ui.Image> _decodeUiImage(Uint8List bytes) async {
    final c = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, (ui.Image img) => c.complete(img));
    return c.future;
  }
}

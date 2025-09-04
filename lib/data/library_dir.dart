import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class LibraryDir {
  // Use a public-friendly folder name. On Android we'll try Documents/Pixara.
  static const String _folderName = 'Pixara';
  static const String _customRootKey = 'library_custom_root';

  /// Returns app's Documents directory joined with Pixara library folder.
  static Future<Directory> root() async {
    // 1) Prefer user-selected custom root if set and exists
    final custom = await _getCustomRootPath();
    if (custom != null && custom.isNotEmpty) {
      final d = Directory(custom);
      if (await d.exists()) return d;
    }
    if (kIsWeb) {
      final base = await getApplicationDocumentsDirectory();
      return Directory(p.join(base.path, _folderName));
    }
    if (Platform.isAndroid) {
      try {
        final docsDirs = await getExternalStorageDirectories(
            type: StorageDirectory.documents);
        if (docsDirs != null && docsDirs.isNotEmpty) {
          final publicDocs = docsDirs.first;
          return Directory(p.join(publicDocs.path, _folderName));
        }
      } catch (_) {}
      // Fallback to app documents if public not available
      final base = await getApplicationDocumentsDirectory();
      return Directory(p.join(base.path, _folderName));
    }
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final env = Platform.environment;
      final home = Platform.isWindows
          ? (env['USERPROFILE'] ?? env['HOMEPATH'] ?? '')
          : (env['HOME'] ?? '');
      if (home.isNotEmpty) {
        final candidates = <Directory>[];
        if (Platform.isWindows) {
          final oneDriveBase = env['OneDrive'] ?? p.join(home, 'OneDrive');
          candidates
              .add(Directory(p.join(oneDriveBase, 'Documents', _folderName)));
          candidates
              .add(Directory(p.join(oneDriveBase, 'Документы', _folderName)));
          candidates.add(Directory(p.join(home, 'Documents', _folderName)));
          candidates.add(Directory(p.join(home, 'Документы', _folderName)));
        } else {
          candidates.add(Directory(p.join(home, 'Documents', _folderName)));
        }

        for (final d in candidates) {
          if (await d.exists()) return d;
        }
        // If none exist, pick the first viable parent to create under
        for (final parent in [
          if (Platform.isWindows)
            p.join(env['OneDrive'] ?? p.join(home, 'OneDrive'), 'Documents')
          else
            null,
          if (Platform.isWindows)
            p.join(env['OneDrive'] ?? p.join(home, 'OneDrive'), 'Документы')
          else
            null,
          p.join(home, 'Documents'),
          p.join(home, 'Документы'),
        ].whereType<String>()) {
          if (Directory(parent).existsSync()) {
            return Directory(p.join(parent, _folderName));
          }
        }
      }
    }
    // Fallback: app documents directory
    final base = await getApplicationDocumentsDirectory();
    return Directory(p.join(base.path, _folderName));
  }

  /// Ensures the library root exists.
  static Future<Directory> ensureReady() async {
    final dir = await root();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  // ===== Custom root management =====
  static Future<String?> _getCustomRootPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_customRootKey);
  }

  static Future<void> setCustomRootPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customRootKey, path);
  }

  static Future<void> clearCustomRootPath() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_customRootKey);
  }

  /// Lists immediate subfolders in library root.
  static Future<List<Directory>> listFolders() async {
    final dir = await ensureReady();
    final items = await dir.list(followLinks: false).toList();
    return items.whereType<Directory>().toList();
  }

  /// Creates a subfolder with the given [name]. Returns created directory.
  static Future<Directory> createFolder(String name) async {
    final dir = await ensureReady();
    final sub = Directory('${dir.path}/$name');
    if (!await sub.exists()) {
      await sub.create(recursive: true);
    }
    return sub;
  }

  /// Deletes a subfolder by [name]. Returns true if it existed and was deleted.
  static Future<bool> deleteFolder(String name) async {
    final dir = await ensureReady();
    final sub = Directory('${dir.path}/$name');
    if (await sub.exists()) {
      await sub.delete(recursive: true);
      return true;
    }
    return false;
  }

  /// Lists PDF files inside a given subfolder.
  static Future<List<File>> listPdfsIn(String folderName) async {
    final sub = Directory('${(await ensureReady()).path}/$folderName');
    if (!await sub.exists()) return const [];
    final items = await sub.list(recursive: false, followLinks: false).toList();
    return items
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.pdf'))
        .toList();
  }

  /// Lists PDF files directly under the library root (no recursion).
  static Future<List<File>> listPdfsInRoot() async {
    final dir = await ensureReady();
    print('LibraryDir: Scanning root directory: ${dir.path}');
    final items = await dir.list(recursive: false, followLinks: false).toList();
    final pdfs = items
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.pdf'))
        .toList();
    print('LibraryDir: Found ${pdfs.length} PDF files in root');
    for (final pdf in pdfs) {
      print('  - ${pdf.path}');
    }
    return pdfs;
  }

  /// Opens given [dir] in system file manager (desktop platforms).
  static Future<void> openInFileManager(Directory dir) async {
    if (!await dir.exists()) return;
    try {
      if (Platform.isWindows) {
        await Process.run('explorer', [dir.path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [dir.path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [dir.path]);
      }
    } catch (_) {}
  }

  static Future<void> openRootInFileManager() async {
    final r = await ensureReady();
    await openInFileManager(r);
  }

  /// Validates folder name for current platform. Returns null if valid, or error message.
  static String? validateFolderName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty';
    final illegal = RegExp(r'[\\/:*?"<>|]');
    if (illegal.hasMatch(trimmed)) return 'Contains invalid characters';
    if (Platform.isWindows) {
      if (trimmed.endsWith('.') || trimmed.endsWith(' ')) {
        return 'Cannot end with dot or space';
      }
      const reserved = {
        'CON',
        'PRN',
        'AUX',
        'NUL',
        'COM1',
        'COM2',
        'COM3',
        'COM4',
        'COM5',
        'COM6',
        'COM7',
        'COM8',
        'COM9',
        'LPT1',
        'LPT2',
        'LPT3',
        'LPT4',
        'LPT5',
        'LPT6',
        'LPT7',
        'LPT8',
        'LPT9'
      };
      if (reserved.contains(trimmed.toUpperCase())) return 'Reserved name';
    }
    return null;
  }

  /// Returns a Directory for a subfolder by name (no existence check).
  static Future<Directory> folderByName(String name) async {
    final rootDir = await ensureReady();
    return Directory('${rootDir.path}/$name');
  }

  /// Renames a subfolder from [oldName] to [newName]. Returns true if success.
  static Future<bool> renameFolder(String oldName, String newName) async {
    if (oldName == newName) return true;
    final dir = await folderByName(oldName);
    if (!await dir.exists()) return false;
    final target = await folderByName(newName);
    if (await target.exists()) return false;
    await dir.rename(target.path);
    return true;
  }

  /// Deletes a file at [path]. Returns true if deleted.
  static Future<bool> deleteFilePath(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
      return true;
    }
    return false;
  }
}

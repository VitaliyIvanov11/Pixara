import 'dart:typed_data';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'library_dir.dart';

class SimpleImageResult {
  final String pdfPath;
  final int page;
  final double similarity;
  
  SimpleImageResult(this.pdfPath, this.page, this.similarity);
}

class SimpleImageSearch {
  // Простое сравнение по среднему цвету
  static List<int> getAverageColor(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return [128, 128, 128]; // серый по умолчанию
      
      // Уменьшаем до 4x4 для быстрого анализа
      final small = img.copyResize(image, width: 4, height: 4);
      
      int totalR = 0, totalG = 0, totalB = 0;
      int pixels = 0;
      
      for (int y = 0; y < 4; y++) {
        for (int x = 0; x < 4; x++) {
          final pixel = small.getPixel(x, y);
          totalR += pixel.r.toInt();
          totalG += pixel.g.toInt();
          totalB += pixel.b.toInt();
          pixels++;
        }
      }
      
      return [
        totalR ~/ pixels,
        totalG ~/ pixels,
        totalB ~/ pixels,
      ];
    } catch (e) {
      return [128, 128, 128];
    }
  }
  
  // Сравнение цветов (0-100%)
  static double compareColors(List<int> color1, List<int> color2) {
    final rDiff = (color1[0] - color2[0]).abs();
    final gDiff = (color1[1] - color2[1]).abs();
    final bDiff = (color1[2] - color2[2]).abs();
    
    final totalDiff = rDiff + gDiff + bDiff;
    const maxDiff = 255 * 3; // максимальная разница
    
    return ((maxDiff - totalDiff) / maxDiff * 100).clamp(0, 100);
  }
  
  // Поиск похожих изображений
  static Future<List<SimpleImageResult>> searchSimilar(Uint8List queryBytes) async {
    final results = <SimpleImageResult>[];
    
    try {
      final queryColor = getAverageColor(queryBytes);
      print('Query average color: RGB(${queryColor[0]}, ${queryColor[1]}, ${queryColor[2]})');
      
      // Получаем все PDF файлы
      final allPdfs = <File>[];
      
      // Из корня
      final rootPdfs = await LibraryDir.listPdfsInRoot();
      allPdfs.addAll(rootPdfs);
      
      // Из подпапок
      final folders = await LibraryDir.listFolders();
      for (final folder in folders) {
        final folderName = p.basename(folder.path);
        final pdfs = await LibraryDir.listPdfsIn(folderName);
        allPdfs.addAll(pdfs);
      }
      
      print('Found ${allPdfs.length} PDF files to search');
      
      // Простое сравнение по имени файла (как fallback)
      for (final pdf in allPdfs) {
        final fileName = p.basenameWithoutExtension(pdf.path).toLowerCase();
        
        // Если имя файла содержит цветовые слова
        double nameSimilarity = 0;
        if (fileName.contains('red') || fileName.contains('красн')) nameSimilarity = 80;
        if (fileName.contains('blue') || fileName.contains('син')) nameSimilarity = 80;
        if (fileName.contains('green') || fileName.contains('зелен')) nameSimilarity = 80;
        if (fileName.contains('white') || fileName.contains('бел')) nameSimilarity = 80;
        if (fileName.contains('black') || fileName.contains('черн')) nameSimilarity = 80;
        
        if (nameSimilarity > 0) {
          results.add(SimpleImageResult(pdf.path, 1, nameSimilarity));
        } else {
          // Добавляем все файлы с базовой схожестью
          results.add(SimpleImageResult(pdf.path, 1, 25));
        }
      }
      
      // Сортируем по схожести
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      
    } catch (e) {
      print('Error in image search: $e');
    }
    
    return results.take(10).toList();
  }
}
import 'dart:typed_data';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'library_dir.dart';

class SmartImageResult {
  final String pdfPath;
  final int page;
  final double similarity;
  final String reason;
  
  SmartImageResult(this.pdfPath, this.page, this.similarity, this.reason);
}

class SmartImageSearch {
  // Анализ изображения на основные характеристики
  static Map<String, dynamic> analyzeImage(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return {'brightness': 128, 'dominant_color': 'gray'};
      
      // Уменьшаем для анализа
      final small = img.copyResize(image, width: 10, height: 10);
      
      int totalR = 0, totalG = 0, totalB = 0;
      int totalBrightness = 0;
      int pixels = 0;
      
      for (int y = 0; y < small.height; y++) {
        for (int x = 0; x < small.width; x++) {
          final pixel = small.getPixel(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          
          totalR += r;
          totalG += g;
          totalB += b;
          totalBrightness += ((r + g + b) / 3).round();
          pixels++;
        }
      }
      
      final avgR = totalR ~/ pixels;
      final avgG = totalG ~/ pixels;
      final avgB = totalB ~/ pixels;
      final avgBrightness = totalBrightness ~/ pixels;
      
      // Определяем доминирующий цвет
      String dominantColor = 'gray';
      if (avgBrightness < 50) {
        dominantColor = 'dark';
      } else if (avgBrightness > 200) {
        dominantColor = 'light';
      } else if (avgR > avgG && avgR > avgB) {
        dominantColor = 'red';
      } else if (avgG > avgR && avgG > avgB) {
        dominantColor = 'green';
      } else if (avgB > avgR && avgB > avgG) {
        dominantColor = 'blue';
      }
      
      return {
        'brightness': avgBrightness,
        'dominant_color': dominantColor,
        'avg_r': avgR,
        'avg_g': avgG,
        'avg_b': avgB,
      };
    } catch (e) {
      return {'brightness': 128, 'dominant_color': 'gray'};
    }
  }
  
  // Умный поиск с несколькими критериями
  static Future<List<SmartImageResult>> smartSearch(Uint8List queryBytes) async {
    final results = <SmartImageResult>[];
    
    try {
      final queryAnalysis = analyzeImage(queryBytes);
      print('Query analysis: $queryAnalysis');
      
      // Получаем все PDF файлы
      final allPdfs = <File>[];
      
      final rootPdfs = await LibraryDir.listPdfsInRoot();
      allPdfs.addAll(rootPdfs);
      
      final folders = await LibraryDir.listFolders();
      for (final folder in folders) {
        final folderName = p.basename(folder.path);
        final pdfs = await LibraryDir.listPdfsIn(folderName);
        allPdfs.addAll(pdfs);
      }
      
      // Анализируем каждый PDF
      for (final pdf in allPdfs) {
        final fileName = p.basenameWithoutExtension(pdf.path).toLowerCase();
        double similarity = 20; // базовая схожесть
        String reason = 'Базовое совпадение';
        
        // Поиск по цветовым словам в имени
        final dominantColor = queryAnalysis['dominant_color'] as String;
        
        if (dominantColor == 'red' && (fileName.contains('red') || fileName.contains('красн'))) {
          similarity = 85;
          reason = 'Красный цвет';
        } else if (dominantColor == 'blue' && (fileName.contains('blue') || fileName.contains('син'))) {
          similarity = 85;
          reason = 'Синий цвет';
        } else if (dominantColor == 'green' && (fileName.contains('green') || fileName.contains('зелен'))) {
          similarity = 85;
          reason = 'Зеленый цвет';
        } else if (dominantColor == 'light' && (fileName.contains('white') || fileName.contains('бел'))) {
          similarity = 80;
          reason = 'Светлое изображение';
        } else if (dominantColor == 'dark' && (fileName.contains('black') || fileName.contains('черн'))) {
          similarity = 80;
          reason = 'Темное изображение';
        }
        
        // Поиск по яркости
        final brightness = queryAnalysis['brightness'] as int;
        if (brightness > 180 && fileName.contains('bright')) {
          similarity = Math.max(similarity, 75);
          reason = 'Яркое изображение';
        } else if (brightness < 80 && fileName.contains('dark')) {
          similarity = Math.max(similarity, 75);
          reason = 'Темное изображение';
        }
        
        // Поиск по общим словам
        if (fileName.contains('photo') || fileName.contains('image') || fileName.contains('picture')) {
          similarity = Math.max(similarity, 40);
          reason = 'Содержит изображение';
        }
        
        results.add(SmartImageResult(pdf.path, 1, similarity, reason));
      }
      
      // Сортируем по схожести
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      
    } catch (e) {
      print('Error in smart search: $e');
    }
    
    return results.take(15).toList();
  }
}

class Math {
  static double max(double a, double b) => a > b ? a : b;
}
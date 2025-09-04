import 'dart:typed_data';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'library_dir.dart';

class ShapeImageResult {
  final String pdfPath;
  final int page;
  final double similarity;
  final String reason;
  
  ShapeImageResult(this.pdfPath, this.page, this.similarity, this.reason);
}

class ShapeImageSearch {
  // Анализ формы и характеристик изображения
  static Map<String, dynamic> analyzeImageShape(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return {'shape': 'square', 'brightness': 128, 'dominant_color': 'gray'};
      
      // Анализ формы по соотношению сторон
      final aspectRatio = image.width / image.height;
      String shape = 'square';
      if (aspectRatio > 1.5) {
        shape = 'wide';
      } else if (aspectRatio < 0.7) {
        shape = 'tall';
      } else if (aspectRatio > 0.9 && aspectRatio < 1.1) {
        shape = 'square';
      } else {
        shape = 'rectangle';
      }
      
      // Уменьшаем для анализа цвета
      final small = img.copyResize(image, width: 8, height: 8);
      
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
        'shape': shape,
        'aspect_ratio': aspectRatio,
        'brightness': avgBrightness,
        'dominant_color': dominantColor,
        'width': image.width,
        'height': image.height,
      };
    } catch (e) {
      return {'shape': 'square', 'brightness': 128, 'dominant_color': 'gray'};
    }
  }
  
  // Поиск по форме и характеристикам
  static Future<List<ShapeImageResult>> searchByShape(Uint8List queryBytes) async {
    final results = <ShapeImageResult>[];
    
    try {
      final queryAnalysis = analyzeImageShape(queryBytes);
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
        double similarity = 25; // базовая схожесть
        String reason = 'Базовое совпадение';
        
        final shape = queryAnalysis['shape'] as String;
        final dominantColor = queryAnalysis['dominant_color'] as String;
        final brightness = queryAnalysis['brightness'] as int;
        
        // Поиск по форме
        if (shape == 'wide' && (fileName.contains('wide') || fileName.contains('horizontal') || fileName.contains('landscape'))) {
          similarity = 90;
          reason = 'Широкая форма';
        } else if (shape == 'tall' && (fileName.contains('tall') || fileName.contains('vertical') || fileName.contains('portrait'))) {
          similarity = 90;
          reason = 'Высокая форма';
        } else if (shape == 'square' && (fileName.contains('square') || fileName.contains('квадрат'))) {
          similarity = 85;
          reason = 'Квадратная форма';
        } else if (shape == 'rectangle' && (fileName.contains('rect') || fileName.contains('прямоуг'))) {
          similarity = 80;
          reason = 'Прямоугольная форма';
        }
        
        // Поиск по цвету
        if (dominantColor == 'red' && (fileName.contains('red') || fileName.contains('красн'))) {
          similarity = _max(similarity, 85);
          reason = 'Красный цвет';
        } else if (dominantColor == 'blue' && (fileName.contains('blue') || fileName.contains('син'))) {
          similarity = _max(similarity, 85);
          reason = 'Синий цвет';
        } else if (dominantColor == 'green' && (fileName.contains('green') || fileName.contains('зелен'))) {
          similarity = _max(similarity, 85);
          reason = 'Зеленый цвет';
        }
        
        // Поиск по яркости
        if (brightness > 180 && (fileName.contains('bright') || fileName.contains('light') || fileName.contains('светл'))) {
          similarity = _max(similarity, 75);
          reason = 'Светлое изображение';
        } else if (brightness < 80 && (fileName.contains('dark') || fileName.contains('черн') || fileName.contains('темн'))) {
          similarity = _max(similarity, 75);
          reason = 'Темное изображение';
        }
        
        // Поиск по объектам
        if (fileName.contains('circle') || fileName.contains('круг')) {
          similarity = _max(similarity, 70);
          reason = 'Круглый объект';
        } else if (fileName.contains('triangle') || fileName.contains('треуг')) {
          similarity = _max(similarity, 70);
          reason = 'Треугольный объект';
        }
        
        // Поиск по размеру
        if (fileName.contains('big') || fileName.contains('large') || fileName.contains('больш')) {
          similarity = _max(similarity, 60);
          reason = 'Большой размер';
        } else if (fileName.contains('small') || fileName.contains('мал')) {
          similarity = _max(similarity, 60);
          reason = 'Маленький размер';
        }
        
        results.add(ShapeImageResult(pdf.path, 1, similarity, reason));
      }
      
      // Сортируем по схожести
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      
    } catch (e) {
      print('Error in shape search: $e');
    }
    
    return results.take(15).toList();
  }
  
  static double _max(double a, double b) => a > b ? a : b;
}